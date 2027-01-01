import 'dart:async';
import 'dart:io';

import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/theme/theme_extensions.dart';
import 'package:andillo/core/media/ffmpeg_locator.dart';
import 'package:andillo/core/media/media_probe.dart';
import 'package:andillo/core/subtitles/dual_subtitles.dart';
import 'package:andillo/core/subtitles/models.dart';
import 'package:andillo/core/subtitles/subtitle_timeline.dart';
import 'package:andillo/features/jlpt/domain/jlpt_models.dart';
import 'package:andillo/features/library/data/asr_subtitle_service.dart';
import 'package:andillo/features/library/data/library_repository.dart';
import 'package:andillo/features/library/domain/library_models.dart';
import 'package:andillo/features/player/script_playback.dart';
import 'package:andillo/features/quiz/data/quiz_service.dart';
import 'package:andillo/features/quiz/domain/quiz_models.dart';
import 'package:andillo/features/quiz/presentation/quiz_questions_preview.dart';
import 'package:andillo/features/quiz/presentation/quiz_screen.dart';
import 'package:andillo/features/settings/data/preferences_repository.dart';
import 'package:andillo/shared/background/banner_backdrop.dart';
import 'package:andillo/shared/widgets/asr_generation_dialog.dart';
import 'package:andillo/shared/widgets/home_button.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

class QuizHubScreen extends ConsumerStatefulWidget {
  const QuizHubScreen({
    required this.showId,
    required this.episodeId,
    this.previewPlayback,
    this.audioProbe,
    super.key,
  });

  final String showId;
  final String episodeId;

  /// Test seam for the mini subtitle preview player.
  final ScriptPlayback? previewPlayback;

  /// Test seam for probing the episode's audio streams.
  final Future<List<MediaStreamInfo>> Function(String path)? audioProbe;

  @override
  ConsumerState<QuizHubScreen> createState() => _QuizHubScreenState();
}

class _QuizHubScreenState extends ConsumerState<QuizHubScreen> {
  static const _questionCounts = [5, 10, 15, 20, 30, 50, 100];

  Show? _show;
  Episode? _episode;
  var _loadingInfo = true;

  final Set<JlptLevel> _levels = {JlptLevel.n5, JlptLevel.n4};
  int _questionCount = 10;
  final Set<QuizQuestionType> _types = {...allQuizQuestionTypes};
  final _offsetController = TextEditingController(text: '0');
  int _subtitleOffsetMs = 0;
  var _offsetEdited = false;

  var _generating = false;
  QuizProgress? _progress;
  QuizConfig? _lastConfig;
  String? _generateError;

  List<QuizHistoryEntry> _history = const [];
  var _historyLoading = true;
  var _historyError = false;

  ScriptPlayback? _previewPlayback;
  final _previewSubscriptions = <StreamSubscription<dynamic>>[];
  SubtitleTimeline? _previewTimeline;
  SubtitleTimeline? _previewTranslationTimeline;
  var _previewOpened = false;
  var _previewPlaying = false;
  var _previewHasVideo = true;
  Duration _previewPosition = Duration.zero;
  Duration _previewDuration = Duration.zero;
  String? _previewError;

  List<SubtitleTrack> _tracks = const [];
  String? _selectedSubtitleTrackId;
  List<MediaStreamInfo> _audioStreams = const [];
  var _audioTrackIndex = 0;
  var _audioTrackEdited = false;

  bool get _allTypesSelected =>
      _types.length == allQuizQuestionTypes.length &&
      _types.containsAll(allQuizQuestionTypes);

  bool get _canGenerate =>
      !_generating && _levels.isNotEmpty && _types.isNotEmpty;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(_loadInfo());
        unawaited(_loadHistory());
      }
    });
  }

  @override
  void dispose() {
    _offsetController.dispose();
    for (final subscription in _previewSubscriptions) {
      unawaited(subscription.cancel());
    }
    final playback = _previewPlayback;
    if (playback != null) {
      unawaited(playback.dispose());
    }
    super.dispose();
  }

  void _setSubtitleOffset(int value, {bool fromInput = false}) {
    final clamped = value.clamp(-10000, 10000);
    setState(() {
      _subtitleOffsetMs = clamped;
      _offsetEdited = true;
    });
    if (!fromInput && _offsetController.text != '$clamped') {
      _offsetController.text = '$clamped';
      _offsetController.selection = TextSelection.collapsed(
        offset: _offsetController.text.length,
      );
    }
  }

  void _adjustSubtitleOffset(int delta) {
    if (_generating) {
      return;
    }
    _setSubtitleOffset(_subtitleOffsetMs + delta);
  }

  Future<
    ({
      List<SubtitleTrack> tracks,
      String? selectedId,
      SubtitleTimeline? timeline,
      SubtitleTimeline? translation,
    })
  >
  _fetchTrackData(String episodeId, String? preferredTrackId) async {
    final library = ref.read(libraryRepositoryProvider);
    final tracks = await library.getTracks(episodeId);
    SubtitleTrack? selected;
    if (preferredTrackId != null) {
      selected = tracks
          .where((track) => track.id == preferredTrackId)
          .firstOrNull;
    }
    selected ??= tracks.where((track) => track.isPrimary).firstOrNull;
    selected ??= tracks.firstOrNull;
    final lines = selected == null
        ? const <SubtitleLine>[]
        : await library.ensureLines(selected);
    final others = [
      for (final track in tracks)
        if (track.id != selected?.id) track,
    ];
    final translationTrack = others
        .where((track) => !_isJapaneseLanguage(track.language))
        .firstOrNull;
    final translationLines = translationTrack == null
        ? const <SubtitleLine>[]
        : await library.ensureLines(translationTrack);
    return (
      tracks: tracks,
      selectedId: selected?.id,
      timeline: lines.isEmpty ? null : SubtitleTimeline(lines),
      translation: translationLines.isEmpty
          ? null
          : SubtitleTimeline(translationLines),
    );
  }

  Future<void> _loadInfo() async {
    try {
      final library = ref.read(libraryRepositoryProvider);
      final show = await library.getShow(widget.showId);
      final episode = await library.getEpisode(widget.episodeId);
      final trackData = episode == null
          ? null
          : await _fetchTrackData(episode.id, _selectedSubtitleTrackId);
      if (!mounted) {
        return;
      }
      setState(() {
        _show = show;
        _episode = episode;
        _tracks = trackData?.tracks ?? const [];
        _selectedSubtitleTrackId = trackData?.selectedId;
        _previewTimeline = trackData?.timeline;
        _previewTranslationTimeline = trackData?.translation;
        _loadingInfo = false;
      });
      if (episode == null) {
        return;
      }
      if (File(episode.videoPath).existsSync()) {
        await _loadAudioTracks(episode.videoPath);
      }
      if (trackData?.timeline != null && File(episode.videoPath).existsSync()) {
        unawaited(_initPreview(episode.videoPath));
      }
    } on Object {
      if (mounted) {
        setState(() => _loadingInfo = false);
      }
    }
  }

  Future<void> _reloadTracks({String? preferredTrackId}) async {
    final episode = _episode;
    if (episode == null) {
      return;
    }
    final data = await _fetchTrackData(
      episode.id,
      preferredTrackId ?? _selectedSubtitleTrackId,
    );
    if (!mounted) {
      return;
    }
    setState(() {
      _tracks = data.tracks;
      _selectedSubtitleTrackId = data.selectedId;
      _previewTimeline = data.timeline;
      _previewTranslationTimeline = data.translation;
    });
    if (data.timeline != null &&
        File(episode.videoPath).existsSync() &&
        _previewPlayback == null) {
      unawaited(_initPreview(episode.videoPath));
    }
  }

  Future<void> _loadAudioTracks(String path) async {
    List<MediaStreamInfo> streams;
    try {
      if (widget.audioProbe != null) {
        streams = await widget.audioProbe!(path);
      } else {
        final info = await MediaProbe(FfmpegLocator()).probe(path);
        streams = info.audioStreams;
      }
    } on Object {
      streams = const [];
    }
    if (!mounted) {
      return;
    }
    var defaultIndex = streams.indexWhere(
      (stream) => _isJapaneseLanguage(stream.language),
    );
    if (defaultIndex < 0) {
      defaultIndex = streams.indexWhere((stream) => stream.isDefault);
    }
    if (defaultIndex < 0) {
      defaultIndex = 0;
    }
    setState(() {
      _audioStreams = streams;
      if (!_audioTrackEdited) {
        _audioTrackIndex = defaultIndex;
      } else if (_audioTrackIndex >= streams.length) {
        _audioTrackIndex = 0;
      }
    });
    await _applyPreviewAudioTrack();
  }

  Future<void> _applyPreviewAudioTrack() async {
    final playback = _previewPlayback;
    if (playback == null || playback is! AudioTrackSelectablePlayback) {
      return;
    }
    try {
      await (playback as AudioTrackSelectablePlayback).selectAudioTrack(
        _audioTrackIndex,
      );
    } on Object catch (error) {
      if (mounted) {
        setState(() => _previewError = '$error');
      }
    }
  }

  Future<void> _selectAudioTrack(int index) async {
    if (_generating || index == _audioTrackIndex) {
      return;
    }
    setState(() {
      _audioTrackIndex = index;
      _audioTrackEdited = true;
    });
    await _applyPreviewAudioTrack();
  }

  Future<void> _selectSubtitleTrack(String? id) async {
    if (id == null || _generating || id == _selectedSubtitleTrackId) {
      return;
    }
    await _reloadTracks(preferredTrackId: id);
  }

  Future<void> _pickSubtitleFile() async {
    if (_generating) {
      return;
    }
    const typeGroup = XTypeGroup(
      label: 'Subtitles',
      extensions: ['ass', 'ssa', 'srt', 'vtt'],
    );
    final file = await openFile(acceptedTypeGroups: [typeGroup]);
    if (file == null || !mounted) {
      return;
    }
    final episode = _episode;
    if (episode == null) {
      return;
    }
    final lower = file.path.toLowerCase();
    final format = lower.endsWith('.srt')
        ? SubtitleFormat.srt
        : lower.endsWith('.vtt')
        ? SubtitleFormat.vtt
        : SubtitleFormat.ass;
    final library = ref.read(libraryRepositoryProvider);
    final existing = await library.getTracks(episode.id);
    final hasPrimary = existing.any((track) => track.isPrimary);
    final track = SubtitleTrack(
      id: const Uuid().v4(),
      episodeId: episode.id,
      format: format,
      path: file.path,
      isPrimary: !hasPrimary,
      createdAt: DateTime.now(),
      metadata: const {'origin': 'imported'},
    );
    await library.upsertTrack(track);
    await library.ensureLines(track);
    if (!mounted) {
      return;
    }
    await _reloadTracks(preferredTrackId: track.id);
    if (mounted) {
      _snack(AppLocalizations.of(context).quizSubtitleAdded);
    }
  }

  Future<void> _generateSubtitlesFromAsr() async {
    final episode = _episode;
    if (episode == null || _generating) {
      return;
    }
    final l10n = AppLocalizations.of(context);
    final prefs = await ref.read(preferencesRepositoryProvider).load();
    final service = ref.read(asrSubtitleServiceProvider);
    final availability = await service.availability(
      executable: prefs.asrWhisperExecutable,
      modelPath: prefs.asrWhisperModelPath,
    );
    if (!mounted) {
      return;
    }
    if (!availability.available) {
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(l10n.asrNotInstalledTitle),
          content: SizedBox(
            width: 520,
            child: Text(l10n.asrNotInstalledBody(availability.label)),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(l10n.commonClose),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                unawaited(context.push('/settings?section=subtitles'));
              },
              child: Text(l10n.asrOpenSettings),
            ),
          ],
        ),
      );
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.asrConfirmTitle),
        content: SizedBox(
          width: 520,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(availability.label),
              const SizedBox(height: 8),
              Text(l10n.asrConfirmBody),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.asrGenerate),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) {
      return;
    }
    final outcome = await showDialog<AsrOutcome<SubtitleTrack>>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AsrGenerationDialog<SubtitleTrack>(
        l10n: l10n,
        run: (cancellation, onProgress) => service.generateForEpisode(
          episodeId: episode.id,
          audioTrack: _audioTrackIndex,
          executable: prefs.asrWhisperExecutable,
          modelPath: prefs.asrWhisperModelPath,
          cancellation: cancellation,
          onProgress: onProgress,
        ),
      ),
    );
    if (!mounted || outcome == null) {
      return;
    }
    if (outcome.value != null) {
      final segments = outcome.value!.metadata['segments'];
      _snack(l10n.asrDone(segments is int ? segments : 0));
      await _reloadTracks(preferredTrackId: outcome.value!.id);
    } else if (outcome.cancelled) {
      _snack(l10n.asrCancelled);
    } else if (outcome.error != null) {
      _snack(l10n.asrFailed('${outcome.error}'));
    }
  }

  void _snack(String message) {
    ScaffoldMessenger.maybeOf(context)
        ?.showSnackBar(SnackBar(content: Text(message)));
  }

  void _bindPreview(ScriptPlayback playback) {
    _previewPlaying = playback.playing;
    _previewHasVideo = playback.hasVideo;
    _previewSubscriptions.addAll([
      playback.positionStream.listen((position) {
        if (mounted) {
          setState(() => _previewPosition = position);
        }
      }),
      playback.durationStream.listen((duration) {
        if (mounted) {
          setState(() => _previewDuration = duration);
        }
      }),
      playback.playingStream.listen((playing) {
        if (mounted) {
          setState(() => _previewPlaying = playing);
        }
      }),
      playback.hasVideoStream.listen((hasVideo) {
        if (mounted) {
          setState(() => _previewHasVideo = hasVideo);
        }
      }),
      playback.errorStream.listen((error) {
        if (mounted) {
          setState(() => _previewError = error);
        }
      }),
    ]);
  }

  Future<void> _initPreview(String path) async {
    if (_previewPlayback != null) {
      return;
    }
    final playback = widget.previewPlayback ?? MediaKitScriptPlayback();
    _previewPlayback = playback;
    _bindPreview(playback);
    try {
      await playback.open(path, start: Duration.zero);
      await _applyPreviewAudioTrack();
      if (!mounted) {
        return;
      }
      setState(() {
        _previewOpened = true;
      });
    } on Object catch (error) {
      if (mounted) {
        setState(() => _previewError = '$error');
      }
    }
  }

  Future<void> _togglePreview() async {
    final playback = _previewPlayback;
    if (playback == null) {
      return;
    }
    try {
      if (!_previewOpened) {
        final path = _episode?.videoPath;
        if (path == null || !File(path).existsSync()) {
          return;
        }
        await playback.open(path, start: _previewPosition);
        _previewOpened = true;
      }
      await playback.playOrPause();
    } on Object catch (error) {
      if (mounted) {
        setState(() => _previewError = '$error');
      }
    }
  }

  Future<void> _seekPreview(Duration position) async {
    final playback = _previewPlayback;
    if (playback == null) {
      return;
    }
    try {
      await playback.seek(position);
    } on Object catch (error) {
      if (mounted) {
        setState(() => _previewError = '$error');
      }
    }
  }

  void _stepPreviewLine(int direction) {
    final timeline = _previewTimeline;
    if (timeline == null) {
      return;
    }
    final currentMs = _previewPosition.inMilliseconds + _subtitleOffsetMs;
    int? targetMs;
    if (direction > 0) {
      for (final line in timeline.lines) {
        if (line.startMs > currentMs + 40) {
          targetMs = line.startMs;
          break;
        }
      }
    } else {
      for (final line in timeline.lines.reversed) {
        if (line.startMs < currentMs - 60) {
          targetMs = line.startMs;
          break;
        }
      }
    }
    if (targetMs == null) {
      return;
    }
    final seekMs = targetMs - _subtitleOffsetMs;
    unawaited(_seekPreview(Duration(milliseconds: seekMs < 0 ? 0 : seekMs)));
  }

  DualSubtitleLine _activePreviewSubtitle() {
    final timeline = _previewTimeline;
    if (timeline == null) {
      return const DualSubtitleLine();
    }
    return DualSubtitleTimeline(
      primary: timeline,
      translation: _previewTranslationTimeline,
      primaryOffsetMs: _subtitleOffsetMs,
      translationOffsetMs: _subtitleOffsetMs,
    ).activeAt(_previewPosition.inMilliseconds);
  }

  Future<void> _loadHistory() async {
    if (mounted) {
      setState(() {
        _historyLoading = true;
        _historyError = false;
      });
    }
    try {
      final service = await ref.read(quizServiceProvider.future);
      final entries = await service.history(widget.episodeId);
      if (!mounted) {
        return;
      }
      setState(() {
        _history = entries;
        _historyLoading = false;
        if (!_offsetEdited && entries.isNotEmpty) {
          _subtitleOffsetMs = entries.first.quiz.config.subtitleOffsetMs;
          _offsetController.text = '$_subtitleOffsetMs';
        }
      });
    } on Object {
      if (!mounted) {
        return;
      }
      setState(() {
        _historyError = true;
        _historyLoading = false;
      });
    }
  }

  Future<void> _generate([QuizConfig? override]) async {
    final config =
        override ??
        QuizConfig(
          levels: {..._levels},
          questionCount: _questionCount,
          types: {..._types},
          subtitleOffsetMs: _subtitleOffsetMs,
          audioTrackIndex: _audioTrackIndex,
          subtitleTrackId: _selectedSubtitleTrackId,
        );
    if (config.levels.isEmpty || config.types.isEmpty || _generating) {
      return;
    }
    _lastConfig = config;
    setState(() {
      _generating = true;
      _progress = const QuizProgress(stage: QuizGenerationStage.preparing);
      _generateError = null;
    });
    try {
      final service = await ref.read(quizServiceProvider.future);
      final quiz = await service.generateQuiz(
        config,
        episodeId: widget.episodeId,
        onProgress: (progress) {
          if (mounted) {
            setState(() => _progress = progress);
          }
        },
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _generating = false;
        _progress = null;
      });
      await _loadHistory();
      if (!mounted) {
        return;
      }
      await _openQuiz(quiz);
    } on Object catch (error) {
      if (!mounted) {
        return;
      }
      final l10n = AppLocalizations.of(context);
      setState(() {
        _generating = false;
        _progress = null;
        _generateError = _generationErrorMessage(l10n, error);
      });
    }
  }

  Future<void> _openQuiz(Quiz quiz) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (context) => QuizScreen(quiz: quiz)),
    );
    if (mounted) {
      await _loadHistory();
    }
  }

  Future<void> _showResults(QuizHistoryEntry entry) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        final l10n = AppLocalizations.of(dialogContext);
        final attempts = entry.attempts;
        return AlertDialog(
          title: Text(l10n.quizAttemptsTitle),
          content: SizedBox(
            width: 440,
            child: attempts.isEmpty
                ? Text(l10n.quizAttemptsEmpty)
                : SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (var index = 0; index < attempts.length; index++)
                          _AttemptRow(
                            attempt: attempts[index],
                            l10n: l10n,
                            dateLabel: _formatDateTime(
                              dialogContext,
                              attempts[index].completedAt,
                            ),
                          ),
                      ],
                    ),
                  ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(l10n.commonClose),
            ),
          ],
        );
      },
    );
  }

  Future<void> _showPreview(QuizHistoryEntry entry) async {
    final latest = entry.latestAttempt;
    final answers = latest == null
        ? null
        : [
            for (final question in entry.quiz.questions)
              latest.answers
                  .where((answer) => answer.questionId == question.id)
                  .firstOrNull,
          ];
    await showDialog<void>(
      context: context,
      builder: (_) =>
          QuizQuestionsPreviewDialog(quiz: entry.quiz, answers: answers),
    );
  }

  Future<void> _confirmDelete(QuizHistoryEntry entry) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.quizHistoryDelete),
        content: Text(l10n.quizHistoryDeleteConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            key: const ValueKey('quiz-history-delete-confirm'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.commonDelete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) {
      return;
    }
    try {
      final service = await ref.read(quizServiceProvider.future);
      await service.deleteQuiz(entry.quiz);
      if (mounted) {
        await _loadHistory();
      }
    } on Object catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(content: Text(l10n.quizHistoryDeleteError('$error'))),
      );
    }
  }

  String? _episodeLabel(AppLocalizations l10n) {
    final episode = _episode;
    if (episode == null) {
      return null;
    }
    final number = episode.number;
    final base = number == null
        ? l10n.libraryEpisodes
        : l10n.playerEpisodeLabel(
            number == number.roundToDouble()
                ? '${number.toInt()}'
                : number.toStringAsFixed(1),
          );
    final title = episode.title?.trim();
    return title == null || title.isEmpty ? base : '$base · $title';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BannerScaffold(
      appBar: AppBar(
        title: Text(l10n.quizTitle),
        actions: const [HomeButton()],
      ),
      body: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1040),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildHeader(context, l10n),
                  const SizedBox(height: 16),
                  _buildConfigCard(context, l10n),
                  if (_generating && _progress != null) ...[
                    const SizedBox(height: 14),
                    _buildProgressCard(context, l10n),
                  ],
                  if (_generateError != null) ...[
                    const SizedBox(height: 14),
                    _buildErrorCard(context, l10n),
                  ],
                  const SizedBox(height: 24),
                  _buildHistory(context, l10n),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, AppLocalizations l10n) {
    final colors = context.andillo;
    final theme = Theme.of(context);
    final episodeLabel = _episodeLabel(l10n);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.quiz_outlined, size: 28, color: colors.primary),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                (_show?.title ?? l10n.quizTitle).trim().isEmpty
                    ? l10n.quizTitle
                    : (_show?.title ?? l10n.quizTitle),
                style: theme.textTheme.headlineSmall,
              ),
            ),
            if (_loadingInfo)
              const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
          ],
        ),
        if (episodeLabel != null) ...[
          const SizedBox(height: 2),
          Text(
            episodeLabel,
            style: theme.textTheme.titleSmall?.copyWith(
              color: colors.primarySoft,
            ),
          ),
        ],
        const SizedBox(height: 6),
        Text(
          l10n.quizSubtitle,
          style: theme.textTheme.bodySmall?.copyWith(color: colors.textMuted),
        ),
      ],
    );
  }

  Widget _buildConfigCard(BuildContext context, AppLocalizations l10n) {
    final colors = context.andillo;
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.surface.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(AndilloRadii.xl),
        border: Border.all(color: colors.primary.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.quizNewTitle, style: theme.textTheme.titleMedium),
          const SizedBox(height: 6),
          Text(
            l10n.quizNewDescription,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.textMuted,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 16),
          Text(l10n.quizLevelsLabel, style: theme.textTheme.titleSmall),
          const SizedBox(height: 2),
          Text(
            l10n.quizLevelsHint,
            style: theme.textTheme.labelSmall?.copyWith(
              color: colors.textMuted,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final level in JlptLevel.values)
                FilterChip(
                  key: ValueKey('quiz-level-${level.name}'),
                  label: Text(level.label),
                  selected: _levels.contains(level),
                  onSelected: _generating
                      ? null
                      : (selected) {
                          setState(() {
                            if (selected) {
                              _levels.add(level);
                            } else {
                              _levels.remove(level);
                            }
                          });
                        },
                ),
            ],
          ),
          if (_levels.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                l10n.quizLevelsRequired,
                style: theme.textTheme.bodySmall?.copyWith(color: colors.coral),
              ),
            ),
          const SizedBox(height: 16),
          Text(l10n.quizCountLabel, style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SegmentedButton<int>(
              key: const ValueKey('quiz-count-selector'),
              showSelectedIcon: false,
              segments: [
                for (final count in _questionCounts)
                  ButtonSegment<int>(value: count, label: Text('$count')),
              ],
              selected: {_questionCount},
              onSelectionChanged: _generating
                  ? null
                  : (selection) {
                      if (selection.isNotEmpty) {
                        setState(() => _questionCount = selection.first);
                      }
                    },
            ),
          ),
          const SizedBox(height: 16),
          Text(l10n.quizTypesLabel, style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilterChip(
                key: const ValueKey('quiz-type-all'),
                label: Text(l10n.quizTypesSelectAll),
                selected: _allTypesSelected,
                onSelected: _generating
                    ? null
                    : (_) {
                        setState(() {
                          if (_allTypesSelected) {
                            _types.clear();
                          } else {
                            _types.addAll(allQuizQuestionTypes);
                          }
                        });
                      },
              ),
              for (final type in QuizQuestionType.values)
                FilterChip(
                  key: ValueKey('quiz-type-${type.name}'),
                  label: Text(quizQuestionTypeLabel(l10n, type)),
                  selected: _types.contains(type),
                  onSelected: _generating
                      ? null
                      : (selected) {
                          setState(() {
                            if (selected) {
                              _types.add(type);
                            } else {
                              _types.remove(type);
                            }
                          });
                        },
                ),
            ],
          ),
          if (_types.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                l10n.quizTypesRequired,
                style: theme.textTheme.bodySmall?.copyWith(color: colors.coral),
              ),
            ),
          const SizedBox(height: 16),
          Text(l10n.quizAudioTrackLabel, style: theme.textTheme.titleSmall),
          const SizedBox(height: 2),
          Text(
            l10n.quizAudioTrackHint,
            style: theme.textTheme.labelSmall?.copyWith(
              color: colors.textMuted,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 8),
          InputDecorator(
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              isDense: true,
              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<int>(
                key: const ValueKey('quiz-audio-track'),
                isExpanded: true,
                value: _audioStreams.isEmpty
                    ? 0
                    : _audioTrackIndex.clamp(0, _audioStreams.length - 1),
                items: _audioStreams.isEmpty
                    ? [
                        DropdownMenuItem(
                          value: 0,
                          child: Text(l10n.quizAudioDefaultTrack),
                        ),
                      ]
                    : [
                        for (
                          var index = 0;
                          index < _audioStreams.length;
                          index++
                        )
                          DropdownMenuItem(
                            value: index,
                            child: Text(
                              _audioTrackLabel(
                                l10n,
                                _audioStreams[index],
                                index,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                onChanged: _generating || _audioStreams.length <= 1
                    ? null
                    : (value) {
                        if (value != null) {
                          unawaited(_selectAudioTrack(value));
                        }
                      },
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(l10n.quizSubtitleTrackLabel, style: theme.textTheme.titleSmall),
          const SizedBox(height: 2),
          Text(
            l10n.quizSubtitleTrackHint,
            style: theme.textTheme.labelSmall?.copyWith(
              color: colors.textMuted,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 8),
          if (_tracks.isEmpty)
            Text(
              l10n.quizNoSubtitleTracks,
              style: theme.textTheme.bodySmall?.copyWith(color: colors.coral),
            )
          else
            InputDecorator(
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                isDense: true,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  key: const ValueKey('quiz-subtitle-track'),
                  isExpanded: true,
                  value:
                      _tracks.any(
                        (track) => track.id == _selectedSubtitleTrackId,
                      )
                      ? _selectedSubtitleTrackId
                      : null,
                  items: [
                    for (final track in _tracks)
                      DropdownMenuItem(
                        value: track.id,
                        child: Text(
                          _subtitleTrackLabel(l10n, track),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: _generating
                      ? null
                      : (value) => unawaited(_selectSubtitleTrack(value)),
                ),
              ),
            ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                key: const ValueKey('quiz-subtitle-pick-file'),
                onPressed: _generating
                    ? null
                    : () => unawaited(_pickSubtitleFile()),
                icon: const Icon(Icons.folder_open_outlined, size: 18),
                label: Text(l10n.quizSubtitlePickFile),
              ),
              OutlinedButton.icon(
                key: const ValueKey('quiz-subtitle-generate-asr'),
                onPressed: _generating
                    ? null
                    : () => unawaited(_generateSubtitlesFromAsr()),
                icon: const Icon(Icons.subtitles_outlined, size: 18),
                label: Text(l10n.quizSubtitleGenerate),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(l10n.quizSubtitleOffsetLabel, style: theme.textTheme.titleSmall),
          const SizedBox(height: 2),
          Text(
            l10n.quizSubtitleOffsetHint,
            style: theme.textTheme.labelSmall?.copyWith(
              color: colors.textMuted,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 140,
                child: TextField(
                  key: const ValueKey('quiz-subtitle-offset'),
                  controller: _offsetController,
                  enabled: !_generating,
                  keyboardType: const TextInputType.numberWithOptions(
                    signed: true,
                  ),
                  decoration: const InputDecoration(
                    suffixText: 'ms',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  onChanged: (raw) {
                    final parsed = int.tryParse(raw.trim().replaceAll('+', ''));
                    if (parsed != null) {
                      _setSubtitleOffset(parsed, fromInput: true);
                    }
                  },
                ),
              ),
              for (final delta in const [-500, -100, 100, 500])
                OutlinedButton(
                  key: ValueKey('quiz-subtitle-offset-$delta'),
                  onPressed: _generating
                      ? null
                      : () => _adjustSubtitleOffset(delta),
                  child: Text(delta > 0 ? '+$delta' : '$delta'),
                ),
              TextButton(
                key: const ValueKey('quiz-subtitle-offset-reset'),
                onPressed: _generating ? null : () => _setSubtitleOffset(0),
                child: Text(l10n.quizSubtitleOffsetReset),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildPreviewCard(context, l10n),
          const SizedBox(height: 18),
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton.icon(
              key: const ValueKey('quiz-generate'),
              onPressed: _canGenerate ? () => unawaited(_generate()) : null,
              icon: const Icon(Icons.auto_awesome_outlined),
              label: Text(l10n.quizGenerate),
            ),
          ),
        ],
      ),
    );
  }

  static bool _isJapaneseLanguage(String? value) {
    final clean = (value ?? '').trim().toLowerCase();
    return clean == 'ja' ||
        clean == 'jp' ||
        clean == 'jpn' ||
        clean == 'japanese' ||
        clean.startsWith('ja-') ||
        clean.startsWith('ja_');
  }

  static String _audioTrackLabel(
    AppLocalizations l10n,
    MediaStreamInfo stream,
    int index,
  ) {
    final parts = <String>[];
    final language = stream.language?.trim();
    if (language != null && language.isNotEmpty) {
      parts.add(language.toUpperCase());
    }
    final title = stream.title?.trim();
    if (title != null && title.isNotEmpty) {
      parts.add(title);
    }
    final codec = stream.codec?.trim();
    if (codec != null && codec.isNotEmpty) {
      parts.add(codec);
    }
    if (stream.channels != null) {
      parts.add('${stream.channels}ch');
    }
    if (stream.isDefault) {
      parts.add(l10n.quizAudioDefaultBadge);
    }
    return parts.isEmpty
        ? l10n.quizAudioTrackNumber(index + 1)
        : parts.join(' · ');
  }

  static String _subtitleTrackLabel(
    AppLocalizations l10n,
    SubtitleTrack track,
  ) {
    final parts = <String>[
      track.language.toUpperCase(),
      p.basename(track.path),
      if (track.isPrimary) l10n.quizSubtitlePrimaryBadge,
      if (track.isGenerated) l10n.quizSubtitleGeneratedBadge,
    ];
    return parts.join(' · ');
  }

  Widget _buildPreviewCard(BuildContext context, AppLocalizations l10n) {
    final colors = context.andillo;
    final theme = Theme.of(context);
    final episode = _episode;
    final hasVideoFile =
        episode != null && File(episode.videoPath).existsSync();
    final hasSubtitles = _previewTimeline != null;
    final playback = _previewPlayback;
    final subtitle = _activePreviewSubtitle();
    final primaryText = subtitle.primary?.text.trim();
    final translationText = subtitle.translation?.text.trim();
    final durationMs = _previewDuration.inMilliseconds;
    final positionMs = _previewPosition.inMilliseconds.clamp(
      0,
      durationMs > 0 ? durationMs : 0,
    );
    final ready = hasVideoFile && hasSubtitles && playback != null;

    Widget placeholder(Widget child) {
      return AspectRatio(
        aspectRatio: 16 / 9,
        child: ColoredBox(
          color: Colors.black.withValues(alpha: 0.55),
          child: Center(
            child: Padding(padding: const EdgeInsets.all(14), child: child),
          ),
        ),
      );
    }

    Widget videoArea;
    if (_loadingInfo) {
      videoArea = placeholder(const CircularProgressIndicator());
    } else if (!hasVideoFile) {
      videoArea = placeholder(
        Text(
          l10n.quizPreviewUnavailable,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall?.copyWith(color: colors.textMuted),
        ),
      );
    } else if (!hasSubtitles) {
      videoArea = placeholder(
        Text(
          l10n.quizErrorNoSubtitles,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall?.copyWith(color: colors.textMuted),
        ),
      );
    } else if (playback == null) {
      videoArea = placeholder(
        _previewError == null
            ? const CircularProgressIndicator()
            : Text(
                l10n.quizClipError(_previewError!),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(color: colors.coral),
              ),
      );
    } else {
      videoArea = AspectRatio(
        aspectRatio: 16 / 9,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (_previewHasVideo)
              playback.buildVideo()
            else
              ColoredBox(
                color: Colors.black.withValues(alpha: 0.55),
                child: Center(
                  child: Icon(
                    Icons.graphic_eq,
                    color: colors.textMuted,
                    size: 32,
                  ),
                ),
              ),
            Positioned(
              left: 10,
              right: 10,
              bottom: 10,
              child: IgnorePointer(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.68),
                    borderRadius: BorderRadius.circular(AndilloRadii.md),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (primaryText != null && primaryText.isNotEmpty)
                        Text(
                          primaryText,
                          key: const ValueKey('quiz-preview-subtitle'),
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontFamily: 'NotoSansJP',
                            color: Colors.white,
                            height: 1.35,
                            shadows: const [
                              Shadow(offset: Offset(0, 1), blurRadius: 4),
                            ],
                          ),
                        )
                      else
                        Text(
                          l10n.quizPreviewNoSubtitle,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: Colors.white70,
                          ),
                        ),
                      if (translationText != null &&
                          translationText.isNotEmpty) ...[
                        const SizedBox(height: 3),
                        Text(
                          translationText,
                          key: const ValueKey(
                            'quiz-preview-subtitle-translation',
                          ),
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.white,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.quizPreviewPlayerTitle, style: theme.textTheme.titleSmall),
        const SizedBox(height: 2),
        Text(
          l10n.quizPreviewPlayerHint,
          style: theme.textTheme.labelSmall?.copyWith(
            color: colors.textMuted,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 8),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Container(
            key: const ValueKey('quiz-preview-player'),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: colors.surfaceAlt.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(AndilloRadii.lg),
              border: Border.all(color: colors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(AndilloRadii.md),
                  child: videoArea,
                ),
                const SizedBox(height: 6),
                if (ready) ...[
                  Row(
                    children: [
                      IconButton(
                        key: const ValueKey('quiz-preview-play'),
                        tooltip: _previewPlaying
                            ? l10n.quizPauseClip
                            : l10n.quizPreviewPlay,
                        onPressed: () => unawaited(_togglePreview()),
                        icon: Icon(
                          _previewPlaying
                              ? Icons.pause_circle_filled
                              : Icons.play_circle_fill,
                        ),
                        color: colors.primary,
                      ),
                      IconButton(
                        key: const ValueKey('quiz-preview-prev-line'),
                        tooltip: l10n.quizPreviewPreviousLine,
                        onPressed: () => _stepPreviewLine(-1),
                        icon: const Icon(Icons.skip_previous_outlined),
                        color: colors.primarySoft,
                      ),
                      IconButton(
                        key: const ValueKey('quiz-preview-next-line'),
                        tooltip: l10n.quizPreviewNextLine,
                        onPressed: () => _stepPreviewLine(1),
                        icon: const Icon(Icons.skip_next_outlined),
                        color: colors.primarySoft,
                      ),
                      Expanded(
                        child: Slider(
                          key: const ValueKey('quiz-preview-slider'),
                          value: positionMs / 1000,
                          max: durationMs > 0 ? durationMs / 1000 : 1,
                          onChanged: durationMs > 0
                              ? (value) => unawaited(
                                  _seekPreview(
                                    Duration(
                                      milliseconds: (value * 1000).round(),
                                    ),
                                  ),
                                )
                              : null,
                        ),
                      ),
                      Text(
                        '${_formatPreviewTime(_previewPosition)} / '
                        '${_formatPreviewTime(_previewDuration)}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colors.textMuted,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      const SizedBox(width: 8),
                      Text(
                        l10n.quizPreviewOffset(_subtitleOffsetMs),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colors.primarySoft,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  static String _formatPreviewTime(Duration duration) {
    final totalSeconds = duration.inSeconds;
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  Widget _buildProgressCard(BuildContext context, AppLocalizations l10n) {
    final colors = context.andillo;
    final theme = Theme.of(context);
    final progress = _progress!;
    final label = switch (progress.stage) {
      QuizGenerationStage.preparing => l10n.quizGeneratingPreparing,
      QuizGenerationStage.analyzing => l10n.quizGeneratingQuestions,
      QuizGenerationStage.translating => l10n.quizGeneratingTranslations,
      QuizGenerationStage.clips => l10n.quizGeneratingClips(
        progress.current,
        progress.total,
      ),
      QuizGenerationStage.saving => l10n.quizGeneratingSaving,
    };
    return Container(
      key: const ValueKey('quiz-generating-card'),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.surface.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(AndilloRadii.xl),
        border: Border.all(color: colors.primary.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.hourglass_top_outlined, color: colors.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n.quizGeneratingTitle,
                  style: theme.textTheme.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(color: colors.textMuted),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(AndilloRadii.pill),
            child: LinearProgressIndicator(
              value: progress.overall,
              minHeight: 6,
              backgroundColor: colors.surfaceAlt,
              color: colors.primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorCard(BuildContext context, AppLocalizations l10n) {
    final colors = context.andillo;
    final theme = Theme.of(context);
    return Container(
      key: const ValueKey('quiz-generation-error'),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.coral.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AndilloRadii.xl),
        border: Border.all(color: colors.coral.withValues(alpha: 0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.error_outline, color: colors.coral),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n.quizErrorTitle,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: colors.coral,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            _generateError!,
            style: theme.textTheme.bodyMedium?.copyWith(color: colors.text),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            key: const ValueKey('quiz-generation-retry'),
            onPressed: () => unawaited(_generate(_lastConfig)),
            icon: const Icon(Icons.refresh),
            label: Text(l10n.aiRetry),
          ),
        ],
      ),
    );
  }

  Widget _buildHistory(BuildContext context, AppLocalizations l10n) {
    final colors = context.andillo;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.quizHistoryTitle, style: theme.textTheme.titleMedium),
        const SizedBox(height: 10),
        if (_historyLoading)
          Row(
            children: [
              const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              const SizedBox(width: 10),
              Text(
                l10n.quizHistoryLoading,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.textMuted,
                ),
              ),
            ],
          )
        else if (_historyError)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colors.surface.withValues(alpha: 0.85),
              borderRadius: BorderRadius.circular(AndilloRadii.lg),
              border: Border.all(color: colors.coral.withValues(alpha: 0.4)),
            ),
            child: Row(
              children: [
                Icon(Icons.error_outline, color: colors.coral, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l10n.quizHistoryLoadError,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.textMuted,
                    ),
                  ),
                ),
                IconButton(
                  key: const ValueKey('quiz-history-retry'),
                  tooltip: l10n.aiRetry,
                  onPressed: () => unawaited(_loadHistory()),
                  icon: const Icon(Icons.refresh),
                ),
              ],
            ),
          )
        else if (_history.isEmpty)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: colors.surface.withValues(alpha: 0.78),
              borderRadius: BorderRadius.circular(AndilloRadii.lg),
              border: Border.all(color: colors.border),
            ),
            child: Text(
              l10n.quizHistoryEmpty,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.textMuted,
              ),
            ),
          )
        else
          for (final entry in _history)
            _HistoryCard(
              key: ValueKey('quiz-history-${entry.quiz.id}'),
              entry: entry,
              l10n: l10n,
              onReplay: () => unawaited(_openQuiz(entry.quiz)),
              onResults: () => unawaited(_showResults(entry)),
              onPreview: () => unawaited(_showPreview(entry)),
              onDelete: () => unawaited(_confirmDelete(entry)),
            ),
      ],
    );
  }
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({
    required this.entry,
    required this.l10n,
    required this.onReplay,
    required this.onResults,
    required this.onPreview,
    required this.onDelete,
    super.key,
  });

  final QuizHistoryEntry entry;
  final AppLocalizations l10n;
  final VoidCallback onReplay;
  final VoidCallback onResults;
  final VoidCallback onPreview;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;
    final theme = Theme.of(context);
    final quiz = entry.quiz;
    final latest = entry.latestAttempt;
    final best = entry.bestPercent;
    final dateLabel = _formatDateTime(context, quiz.createdAt);
    final levels = [
      for (final level in JlptLevel.values)
        if (quiz.config.levels.contains(level)) level,
    ];
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface.withValues(alpha: 0.86),
        borderRadius: BorderRadius.circular(AndilloRadii.lg),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 10,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                l10n.quizHistoryCreatedAt(dateLabel),
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colors.textMuted,
                ),
              ),
              for (final level in levels)
                Chip(
                  label: Text(level.label),
                  visualDensity: VisualDensity.compact,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  padding: EdgeInsets.zero,
                  labelStyle: theme.textTheme.labelSmall?.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                  backgroundColor: colors.primary.withValues(alpha: 0.12),
                  side: BorderSide(
                    color: colors.primary.withValues(alpha: 0.3),
                  ),
                ),
              Text(
                l10n.quizHistoryQuestions(quiz.questions.length),
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colors.textMuted,
                ),
              ),
              Text(
                l10n.quizHistoryAttempts(entry.attempts.length),
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colors.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (latest == null)
            Text(
              l10n.quizHistoryNoAttempts,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.textFaint,
              ),
            )
          else
            Wrap(
              spacing: 14,
              runSpacing: 4,
              children: [
                Text(
                  l10n.quizHistoryLast(latest.score, latest.total),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.textMuted,
                  ),
                ),
                Text(
                  l10n.quizHistoryBest(best ?? latest.percent),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            alignment: WrapAlignment.end,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              FilledButton.tonalIcon(
                key: ValueKey('quiz-history-replay-${quiz.id}'),
                onPressed: onReplay,
                icon: const Icon(Icons.play_arrow, size: 18),
                label: Text(l10n.quizHistoryReplay),
              ),
              OutlinedButton.icon(
                key: ValueKey('quiz-history-results-${quiz.id}'),
                onPressed: onResults,
                icon: const Icon(Icons.bar_chart_outlined, size: 18),
                label: Text(l10n.quizHistoryResults),
              ),
              OutlinedButton.icon(
                key: ValueKey('quiz-history-preview-${quiz.id}'),
                onPressed: onPreview,
                icon: const Icon(Icons.video_library_outlined, size: 18),
                label: Text(l10n.quizReviewTitle),
              ),
              IconButton(
                key: ValueKey('quiz-history-delete-${quiz.id}'),
                tooltip: l10n.quizHistoryDelete,
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline),
                color: colors.coral,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AttemptRow extends StatelessWidget {
  const _AttemptRow({
    required this.attempt,
    required this.l10n,
    required this.dateLabel,
  });

  final QuizAttempt attempt;
  final AppLocalizations l10n;
  final String dateLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.surfaceAlt.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(AndilloRadii.md),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            dateLabel,
            style: theme.textTheme.labelSmall?.copyWith(
              color: colors.textMuted,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            l10n.quizAttemptScore(
              attempt.score,
              attempt.total,
              attempt.percent,
            ),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.text,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (attempt.elapsedMs > 0)
            Text(
              l10n.quizAttemptDuration(_formatElapsed(attempt.elapsedMs)),
              style: theme.textTheme.labelSmall?.copyWith(
                color: colors.textFaint,
              ),
            ),
        ],
      ),
    );
  }
}

String _formatDateTime(BuildContext context, DateTime date) {
  final material = MaterialLocalizations.of(context);
  final local = date.toLocal();
  final dateText = material.formatMediumDate(local);
  final timeText = material.formatTimeOfDay(TimeOfDay.fromDateTime(local));
  return '$dateText $timeText';
}

String _formatElapsed(int milliseconds) {
  final totalSeconds = milliseconds < 0 ? 0 : milliseconds ~/ 1000;
  final hours = totalSeconds ~/ 3600;
  final minutes = (totalSeconds % 3600) ~/ 60;
  final seconds = totalSeconds % 60;
  final paddedSeconds = seconds.toString().padLeft(2, '0');
  if (hours > 0) {
    return '$hours:${minutes.toString().padLeft(2, '0')}:$paddedSeconds';
  }
  return '$minutes:$paddedSeconds';
}

String _generationErrorMessage(AppLocalizations l10n, Object error) {
  if (error is QuizException) {
    return switch (error.code) {
      QuizErrorCode.invalidConfig => l10n.quizErrorInvalidConfig,
      QuizErrorCode.episodeNotFound => l10n.quizErrorEpisodeNotFound,
      QuizErrorCode.missingVideo => l10n.quizErrorMissingVideo,
      QuizErrorCode.noSubtitles => l10n.quizErrorNoSubtitles,
      QuizErrorCode.noDictionary => l10n.quizErrorNoDictionary,
      QuizErrorCode.noMatchingWords => l10n.quizErrorNoMatchingWords,
      QuizErrorCode.noQuestions => l10n.quizErrorNoQuestions,
      QuizErrorCode.clipFailed => l10n.quizErrorClipFailed,
      QuizErrorCode.unknown => l10n.quizErrorUnknown(
        error.message ?? error.code.name,
      ),
    };
  }
  return l10n.quizErrorUnknown('$error');
}
