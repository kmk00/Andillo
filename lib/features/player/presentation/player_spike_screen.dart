import 'dart:async';
import 'dart:io';

import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/theme/theme_extensions.dart';
import 'package:andillo/core/asr/asr_models.dart';
import 'package:andillo/core/dictionary/dictionary_service.dart';
import 'package:andillo/core/dictionary/models.dart';
import 'package:andillo/core/media/embedded_subtitle_extractor.dart';
import 'package:andillo/core/media/ffmpeg_locator.dart';
import 'package:andillo/core/media/media_job_service.dart';
import 'package:andillo/core/media/media_models.dart';
import 'package:andillo/core/media/media_probe.dart';
import 'package:andillo/core/playback/line_loop.dart';
import 'package:andillo/core/playback/lookup_pause.dart';
import 'package:andillo/core/playback/playback_clock.dart';
import 'package:andillo/core/playback/unknown_word_heatmap.dart';
import 'package:andillo/core/subtitles/dual_subtitles.dart';
import 'package:andillo/core/subtitles/models.dart';
import 'package:andillo/core/subtitles/subtitle_clip.dart';
import 'package:andillo/core/subtitles/subtitle_loader.dart';
import 'package:andillo/core/subtitles/subtitle_navigation.dart';
import 'package:andillo/core/subtitles/subtitle_timeline.dart';
import 'package:andillo/features/ai/domain/ai_models.dart';
import 'package:andillo/features/ai/presentation/ai_panel.dart';
import 'package:andillo/features/dictionary/presentation/dictionary_hover_text.dart';
import 'package:andillo/features/library/data/asr_subtitle_service.dart';
import 'package:andillo/features/library/data/library_repository.dart';
import 'package:andillo/features/library/domain/library_models.dart'
    show LibraryPlayback;
import 'package:andillo/features/library/domain/library_models.dart'
    as models
    show SubtitleTrack;
import 'package:andillo/features/mining/domain/mining_models.dart';
import 'package:andillo/features/player/presentation/translation_subtitle_chooser.dart';
import 'package:andillo/features/player/presentation/unknown_heatmap_strip.dart';
import 'package:andillo/features/settings/data/preferences_repository.dart';
import 'package:andillo/features/settings/domain/app_preferences.dart';
import 'package:andillo/shared/widgets/asr_generation_dialog.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:path/path.dart' as p;
import 'package:window_manager/window_manager.dart' as wm;

typedef SubtitleDocumentLoader = Future<SubtitleDocument> Function(String path);

class PlayerSpikeScreen extends ConsumerStatefulWidget {
  const PlayerSpikeScreen({
    this.playback,
    this.initialVideoPath,
    this.initialTranslationPath,
    this.subtitleLoader,
    super.key,
  });

  final LibraryPlayback? playback;

  /// Optional video opened when the screen starts without a library episode.
  ///
  /// Used by deep links and widget tests; the standalone player also reads
  /// `ANDILLO_SPIKE_VIDEO`.
  final String? initialVideoPath;

  /// Optional translation subtitle opened at startup.
  ///
  /// Used by deep links and widget tests; the standalone player also reads
  /// `ANDILLO_SPIKE_TRANSLATION`.
  final String? initialTranslationPath;

  /// Overrides subtitle parsing for tests that cannot use real file I/O.
  final SubtitleDocumentLoader? subtitleLoader;

  @override
  ConsumerState<PlayerSpikeScreen> createState() => _PlayerSpikeScreenState();
}

class _PlayerSpikeScreenState extends ConsumerState<PlayerSpikeScreen>
    with WidgetsBindingObserver {
  late final Player _player;
  late final VideoController _videoController;
  late final PlaybackClock _clock;
  final _subscriptions = <StreamSubscription<dynamic>>[];
  late final LibraryRepository _library;
  Timer? _subtitleTimer;
  Timer? _progressTimer;
  Future<void>? _progressSave;
  bool _videoReady = false;
  Duration? _resumePending;

  Tracks _tracks = const Tracks();
  String? _selectedAudioId;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  bool _playing = false;
  bool _buffering = false;
  bool _loading = false;
  double _volume = 100;
  double _rate = 1;
  String? _path;
  String? _error;
  String? _hwdecCurrent;
  String? _videoCodec;
  String? _audioCodec;
  VideoParams? _videoParams;
  SubtitleTimeline? _timeline;
  String? _subtitlePath;
  String? _subtitleSource;
  List<MediaStreamInfo> _embeddedSubtitles = const [];
  MediaStreamInfo? _selectedEmbeddedSubtitle;
  Directory? _extractedSubtitleDirectory;
  final _embeddedExtractionCache = <String, File>{};
  bool _subtitleBusy = false;
  SubtitleLine? _activeSubtitle;
  int _subtitleOffsetMs = 0;
  String _subtitleKey = '';
  SubtitleTimeline? _translationTimeline;
  String? _translationPath;
  String? _translationSource;
  int? _translationEmbeddedIndex;
  SubtitleLine? _activeTranslation;
  int _translationOffsetMs = 0;
  bool _showTranslation = true;
  Directory? _asrTempDirectory;
  AsrAvailability? _asrAvailability;
  bool _asrChecking = false;
  bool _generatingSubtitles = false;
  LineLoop? _lineLoop;
  bool _loopSeeking = false;
  final _heatmapCache = UnknownWordHeatmapCache();
  UnknownWordHeatmap? _heatmap;
  String? _heatmapKey;
  bool _heatmapLoading = false;
  bool _heatmapFailed = false;
  int _heatmapGeneration = 0;
  bool _showAiPanel = false;
  AiWordContext? _aiSelectedWord;
  AiAction _aiAction = AiAction.explainLine;
  bool _aiAutoRun = false;
  bool _aiDemoStarted = false;
  int _aiRunRequest = 0;
  String? _episodeLabel;
  final _playerFocusNode = FocusNode(debugLabel: 'player');
  bool _isFullscreen = false;
  double _lastVolume = 100;
  late final Stream<List<MediaJob>> _cardGenerationJobs;

  List<AudioTrack> get _audioTracks => _tracks.audio
      .where((track) => track.id != 'auto' && track.id != 'no')
      .toList(growable: false);

  Stream<List<MediaJob>> _activeCardJobs() {
    try {
      return ref
          .read(mediaJobServiceProvider)
          .watchJobs(limit: 30)
          .map(
            (jobs) => jobs
                .where(
                  (job) =>
                      job.status == MediaJobStatus.pending ||
                      job.status == MediaJobStatus.running,
                )
                .toList(growable: false),
          );
    } on Object {
      // The player can run with an in-memory database in tests.
      return const Stream<List<MediaJob>>.empty();
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    MediaKit.ensureInitialized();
    _library = ref.read(libraryRepositoryProvider);
    _cardGenerationJobs = _activeCardJobs();
    _player = Player();
    _videoController = VideoController(_player);
    _clock = PlaybackClock();
    _bindStreams();
    _subtitleTimer = Timer.periodic(
      const Duration(milliseconds: 50),
      (_) => _updateSubtitle(),
    );
    _progressTimer = Timer.periodic(
      const Duration(seconds: 5),
      (_) => unawaited(_saveProgress()),
    );
    _episodeLabel = widget.playback?.label;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final autoOpen =
          widget.playback?.videoPath ??
          widget.initialVideoPath ??
          Platform.environment['ANDILLO_SPIKE_VIDEO'];
      if (autoOpen != null && autoOpen.isNotEmpty) {
        unawaited(_openPath(autoOpen));
      }
      final autoSubtitle =
          widget.playback?.subtitlePath ??
          Platform.environment['ANDILLO_SPIKE_SUBTITLE'];
      if (autoSubtitle != null && autoSubtitle.isNotEmpty) {
        unawaited(_loadSubtitles(autoSubtitle));
      }
      final autoTranslation =
          widget.initialTranslationPath ??
          Platform.environment['ANDILLO_SPIKE_TRANSLATION'];
      if (autoTranslation != null && autoTranslation.isNotEmpty) {
        unawaited(_loadTranslationSubtitles(autoTranslation));
      }
    });
  }

  void _bindStreams() {
    _subscriptions
      ..add(
        _player.stream.playing.listen((playing) {
          _clock.setPlaying(playing);
          if (mounted) {
            setState(() => _playing = playing);
          }
        }),
      )
      ..add(
        _player.stream.position.listen((position) {
          _clock.onPosition(position);
          if (mounted) {
            setState(() => _position = position);
          }
          _maybeWrapLineLoop(position);
        }),
      )
      ..add(
        _player.stream.duration.listen((duration) {
          if (mounted) {
            setState(() => _duration = duration);
          }
        }),
      )
      ..add(
        _player.stream.buffering.listen((buffering) {
          if (mounted) {
            setState(() => _buffering = buffering);
          }
        }),
      )
      ..add(
        _player.stream.volume.listen((volume) {
          if (mounted) {
            setState(() => _volume = volume);
          }
        }),
      )
      ..add(
        _player.stream.rate.listen((rate) {
          _clock.setRate(rate);
          if (mounted) {
            setState(() => _rate = rate);
          }
        }),
      )
      ..add(
        _player.stream.videoParams.listen((params) {
          if (mounted) {
            setState(() => _videoParams = params);
          }
        }),
      )
      ..add(
        _player.stream.error.listen((error) {
          if (mounted) {
            setState(() => _error = error);
          }
        }),
      )
      ..add(
        _player.stream.tracks.listen((tracks) {
          if (!mounted) {
            return;
          }
          final available = tracks.audio
              .where((track) => track.id != 'auto' && track.id != 'no')
              .toList(growable: false);
          final current = _player.state.track.audio.id;
          setState(() {
            _tracks = tracks;
            if (!available.any((track) => track.id == _selectedAudioId)) {
              _selectedAudioId = available.any((track) => track.id == current)
                  ? current
                  : (available.isEmpty ? null : available.first.id);
            }
          });
        }),
      )
      ..add(
        _player.stream.track.listen((track) {
          if (!mounted || track.audio.id == 'auto' || track.audio.id == 'no') {
            return;
          }
          setState(() => _selectedAudioId = track.audio.id);
        }),
      );
  }

  Future<void> _pickVideo() async {
    if (widget.playback != null) {
      _showPlayerToast(AppLocalizations.of(context).playerBoundEpisodeMessage);
      return;
    }
    const typeGroup = XTypeGroup(
      label: 'Video',
      extensions: ['mkv', 'mp4', 'webm', 'avi', 'm4v', 'mov'],
    );
    final file = await openFile(acceptedTypeGroups: [typeGroup]);
    if (file != null) {
      await _openPath(file.path);
    }
  }

  Future<void> _pickSubtitle() async {
    const typeGroup = XTypeGroup(
      label: 'Subtitles',
      extensions: ['ass', 'ssa', 'srt', 'vtt'],
    );
    final file = await openFile(acceptedTypeGroups: [typeGroup]);
    if (file != null) {
      await _loadSubtitles(file.path);
    }
  }

  Future<void> _showTranslationChooser() async {
    final l10n = AppLocalizations.of(context);
    await showDialog<void>(
      context: context,
      builder: (context) => TranslationSubtitleChooserDialog(
        embeddedTracks: _embeddedSubtitles,
        primaryTrackIndex: _selectedEmbeddedSubtitle?.index,
        onPickExternal: _pickTranslationSubtitle,
        onSelectEmbedded: _loadTranslationEmbeddedTrack,
        l10n: l10n,
      ),
    );
  }

  Future<void> _pickTranslationSubtitle() async {
    const typeGroup = XTypeGroup(
      label: 'Translation subtitles',
      extensions: ['ass', 'ssa', 'srt', 'vtt'],
    );
    final file = await openFile(acceptedTypeGroups: [typeGroup]);
    if (file != null) {
      await _loadTranslationSubtitles(file.path);
    }
  }

  Future<void> _loadTranslationEmbeddedTrack(MediaStreamInfo track) async {
    final videoPath = _path;
    if (videoPath == null) {
      throw const EmbeddedSubtitleFailure('No video is loaded');
    }
    if (_selectedEmbeddedSubtitle?.index == track.index) {
      final l10n = AppLocalizations.of(context);
      throw EmbeddedSubtitleFailure(l10n.playerTranslationPrimaryConflict);
    }
    final file = await _extractEmbeddedTrack(videoPath, track);
    final document = await _loadDocument(file.path);
    if (!mounted) {
      return;
    }
    final l10n = AppLocalizations.of(context);
    setState(() {
      _translationTimeline = SubtitleTimeline(document.lines);
      _translationPath = file.path;
      _translationSource =
          '${l10n.playerSubtitlesEmbedded} · '
          '${embeddedSubtitleLabel(track)}';
      _translationEmbeddedIndex = track.index;
      _translationOffsetMs = 0;
      _activeTranslation = null;
      _showTranslation = true;
      _subtitleKey = '';
    });
    _updateSubtitle();
  }

  Future<void> _loadTranslationSubtitles(String path) async {
    try {
      final document = await _loadDocument(path);
      if (!mounted) {
        return;
      }
      setState(() {
        _translationTimeline = SubtitleTimeline(document.lines);
        _translationPath = path;
        _translationSource = p.basename(path);
        _translationEmbeddedIndex = null;
        _translationOffsetMs = 0;
        _activeTranslation = null;
        _showTranslation = true;
        _subtitleKey = '';
      });
      _updateSubtitle();
    } on Object catch (error) {
      if (mounted) {
        setState(() => _error = error.toString());
      }
    }
  }

  void _clearTranslationSubtitles() {
    setState(() {
      _translationTimeline = null;
      _translationPath = null;
      _translationSource = null;
      _translationEmbeddedIndex = null;
      _translationOffsetMs = 0;
      _activeTranslation = null;
      _showTranslation = true;
      _subtitleKey = '';
    });
    _updateSubtitle();
  }

  void _toggleTranslationVisibility() {
    if (_translationTimeline == null) {
      return;
    }
    setState(() => _showTranslation = !_showTranslation);
  }

  void _changeTranslationOffset(int deltaMs) {
    setState(() {
      _translationOffsetMs += deltaMs;
      _subtitleKey = '';
    });
    _updateSubtitle();
  }

  Future<SubtitleDocument> _loadDocument(String path) {
    return (widget.subtitleLoader ?? SubtitleLoader.load)(path);
  }

  Future<void> _loadSubtitles(String path, {String? sourceLabel}) async {
    if (sourceLabel == null) {
      _cleanupExtractedSubtitle();
    }
    try {
      final document = await _loadDocument(path);
      if (!mounted) {
        return;
      }
      setState(() {
        _timeline = SubtitleTimeline(document.lines);
        _subtitlePath = path;
        _subtitleSource = sourceLabel ?? p.basename(path);
        if (sourceLabel == null) {
          _selectedEmbeddedSubtitle = null;
        }
        _activeSubtitle = null;
        _subtitleKey = '';
        _lineLoop = null;
        _resetHeatmap();
        _error = null;
      });
      _updateSubtitle();
    } on Object catch (error) {
      if (mounted) {
        setState(() => _error = error.toString());
      }
    }
  }

  Future<void> _discoverEmbeddedSubtitles(String videoPath) async {
    try {
      final info = await MediaProbe(FfmpegLocator()).probe(videoPath);
      final tracks = info.subtitleStreams
          .where((track) => track.isTextSubtitle)
          .toList(growable: false);
      if (!mounted || _path != videoPath) {
        return;
      }
      setState(() => _embeddedSubtitles = tracks);
      if (_subtitlePath == null && tracks.isNotEmpty) {
        final preferred = tracks.firstWhere(
          (track) => track.language == 'jpn' || track.language == 'ja',
          orElse: () => tracks.first,
        );
        await _selectEmbeddedSubtitle(preferred);
      }
    } on Object {
      // Embedded subtitles are optional; the video remains usable without them.
    }
  }

  Future<void> _selectEmbeddedSubtitle(MediaStreamInfo? track) async {
    if (track == null) {
      _clearSubtitles();
      return;
    }
    final videoPath = _path;
    if (videoPath == null) {
      return;
    }
    setState(() {
      _subtitleBusy = true;
      _selectedEmbeddedSubtitle = track;
      _error = null;
    });
    try {
      final file = await _extractEmbeddedTrack(videoPath, track);
      if (!mounted) {
        return;
      }
      final l10n = AppLocalizations.of(context);
      await _loadSubtitles(
        file.path,
        sourceLabel:
            '${l10n.playerSubtitlesEmbedded} · '
            '${embeddedSubtitleLabel(track)}',
      );
      if (mounted) {
        setState(() {
          _selectedEmbeddedSubtitle = track;
          if (_translationEmbeddedIndex == track.index) {
            _translationTimeline = null;
            _translationPath = null;
            _translationSource = null;
            _translationEmbeddedIndex = null;
            _activeTranslation = null;
            _translationOffsetMs = 0;
            _showTranslation = true;
          }
        });
        _updateSubtitle();
      }
    } on Object catch (error) {
      if (mounted) {
        final l10n = AppLocalizations.of(context);
        setState(() {
          _selectedEmbeddedSubtitle = null;
          _error = l10n.playerSubtitlesFailed(error.toString());
        });
      }
    } finally {
      if (mounted) {
        setState(() => _subtitleBusy = false);
      }
    }
  }

  /// Extracts an embedded text track once per video and reuses the temp file.
  ///
  /// The primary and translation pickers share this cache, so selecting the
  /// same track twice does not run ffmpeg again. The whole directory is removed
  /// when the video or player lifecycle ends.
  Future<File> _extractEmbeddedTrack(
    String videoPath,
    MediaStreamInfo track,
  ) async {
    final key = '$videoPath#${track.index}';
    final cached = _embeddedExtractionCache[key];
    if (cached != null && cached.existsSync()) {
      return cached;
    }
    final directory = _extractedSubtitleDirectory ??= await Directory.systemTemp
        .createTemp('andillo-embedded-subs-');
    final file = await EmbeddedSubtitleExtractor(FfmpegLocator())
        .extractTrack(videoPath, track, workDirectory: directory);
    _embeddedExtractionCache[key] = file;
    return file;
  }

  void _clearSubtitles() {
    _cleanupExtractedSubtitle();
    setState(() {
      _timeline = null;
      _subtitlePath = null;
      _subtitleSource = null;
      _selectedEmbeddedSubtitle = null;
      _activeSubtitle = null;
      _subtitleKey = '';
      _subtitleOffsetMs = 0;
      _translationTimeline = null;
      _translationPath = null;
      _translationSource = null;
      _translationEmbeddedIndex = null;
      _activeTranslation = null;
      _translationOffsetMs = 0;
      _showTranslation = true;
      _lineLoop = null;
      _resetHeatmap();
    });
  }

  void _cleanupExtractedSubtitle() {
    _embeddedExtractionCache.clear();
    final directory = _extractedSubtitleDirectory;
    _extractedSubtitleDirectory = null;
    if (directory == null || !directory.existsSync()) {
      return;
    }
    try {
      directory.deleteSync(recursive: true);
    } on Object {
      // Temp files are best-effort cleanup.
    }
  }

  void _cleanupAsrTemp() {
    final directory = _asrTempDirectory;
    _asrTempDirectory = null;
    if (directory == null || !directory.existsSync()) {
      return;
    }
    try {
      directory.deleteSync(recursive: true);
    } on Object {
      // Temp files are best-effort cleanup.
    }
  }

  String _subtitleStatus(AppLocalizations l10n) {
    if (_selectedEmbeddedSubtitle != null) {
      return '${l10n.playerSubtitlesEmbedded} · '
          '${embeddedSubtitleLabel(_selectedEmbeddedSubtitle!)}';
    }
    if (_subtitlePath != null) {
      return _subtitleSource ?? p.basename(_subtitlePath!);
    }
    return l10n.playerSubtitlesOff;
  }

  void _updateSubtitle() {
    final timeline = _timeline;
    if (!mounted || timeline == null) {
      return;
    }
    final positionMs = _clock.position.inMilliseconds;
    final activePair = DualSubtitleTimeline(
      primary: timeline,
      translation: _translationTimeline,
      primaryOffsetMs: _subtitleOffsetMs,
      translationOffsetMs: _translationOffsetMs,
    ).activeAt(positionMs);
    final active = activePair.primary;
    final translation = activePair.translation;
    final key = '${active?.index ?? -1}|${translation?.index ?? -1}';
    if (key == _subtitleKey) {
      return;
    }
    setState(() {
      if (_activeSubtitle?.index != active?.index) {
        _aiSelectedWord = null;
      }
      if (active != null &&
          !_aiDemoStarted &&
          Platform.environment['ANDILLO_AI_DEMO'] == '1') {
        _aiDemoStarted = true;
        _showAiPanel = true;
        _aiAutoRun = true;
      }
      _activeSubtitle = active;
      _activeTranslation = translation;
      _subtitleKey = key;
    });
  }

  void _resetHeatmap() {
    _heatmapGeneration++;
    _heatmap = null;
    _heatmapKey = null;
    _heatmapLoading = false;
    _heatmapFailed = false;
  }

  /// Starts an asynchronous annotation pass for the loaded subtitle timeline.
  ///
  /// Called from [build] so a dictionary that finishes loading after the
  /// subtitles is picked up automatically. It only mutates cheap state during
  /// build; the actual work runs off the frame path and rebuilds when complete.
  void _maybeRequestHeatmap(DictionaryService? service) {
    final timeline = _timeline;
    final path = _path;
    if (timeline == null || timeline.lines.isEmpty || path == null) {
      return;
    }
    if (service == null) {
      return;
    }

    if (!service.hasEnabledSources) {
      final key =
          'no-dictionary|$path|${timeline.lines.length}|'
          '${timeline.lines.last.endMs}';
      if (_heatmapKey != key) {
        _resetHeatmap();
        _heatmapKey = key;
      }
      return;
    }

    final durationMs = _duration.inMilliseconds;
    final key = [
      path,
      timeline.lines.length,
      timeline.lines.first.startMs,
      timeline.lines.last.endMs,
      durationMs,
      service.revision,
      identityHashCode(service),
    ].join('|');
    if (key == _heatmapKey) {
      return;
    }

    _resetHeatmap();
    _heatmapKey = key;
    _heatmapLoading = true;
    final generation = _heatmapGeneration;
    unawaited(
      _loadHeatmap(
        timeline: timeline,
        service: service,
        key: key,
        durationMs: durationMs,
        generation: generation,
      ),
    );
  }

  Future<void> _loadHeatmap({
    required SubtitleTimeline timeline,
    required DictionaryService service,
    required String key,
    required int durationMs,
    required int generation,
  }) async {
    try {
      final heatmap = await _heatmapCache.load(
        key: key,
        compute: () => buildUnknownWordHeatmap(
          timeline: timeline,
          annotate: service.annotate,
          durationMs: durationMs,
        ),
      );
      if (!mounted || generation != _heatmapGeneration) {
        return;
      }
      setState(() {
        _heatmap = heatmap;
        _heatmapLoading = false;
      });
    } on Object {
      if (!mounted || generation != _heatmapGeneration) {
        return;
      }
      setState(() {
        _heatmapFailed = true;
        _heatmapLoading = false;
      });
    }
  }

  void _changeSubtitleOffset(int deltaMs) {
    setState(() {
      _subtitleOffsetMs += deltaMs;
      _subtitleKey = '';
      _lineLoop = null;
    });
    _updateSubtitle();
  }

  Future<void> _openPath(String path) async {
    if (_loading) {
      return;
    }
    final playback = widget.playback;
    if (playback != null && path != playback.videoPath) {
      if (mounted) {
        _showPlayerToast(
          AppLocalizations.of(context).playerBoundEpisodeMessage,
        );
      }
      return;
    }
    _cleanupExtractedSubtitle();
    _cleanupAsrTemp();
    setState(() {
      _loading = true;
      _error = null;
      _path = path;
      _position = Duration.zero;
      _duration = Duration.zero;
      _videoReady = false;
      _resumePending = null;
      _timeline = null;
      _subtitlePath = null;
      _subtitleSource = null;
      _embeddedSubtitles = const [];
      _selectedEmbeddedSubtitle = null;
      _activeSubtitle = null;
      _subtitleKey = '';
      _subtitleOffsetMs = 0;
      _translationTimeline = null;
      _translationPath = null;
      _translationSource = null;
      _translationEmbeddedIndex = null;
      _activeTranslation = null;
      _translationOffsetMs = 0;
      _showTranslation = true;
      _lineLoop = null;
      _asrAvailability = null;
      _resetHeatmap();
    });

    try {
      if (!File(path).existsSync()) {
        throw FileSystemException('File not found', path);
      }
      final platform = _player.platform;
      final hwdec = Platform.environment['ANDILLO_SPIKE_HWDEC'];
      if (platform is NativePlayer && hwdec != null && hwdec.isNotEmpty) {
        await platform.setProperty('hwdec', hwdec);
      }
      final resume =
          widget.playback != null && widget.playback!.videoPath == path
          ? widget.playback!.startPosition
          : Duration.zero;
      _resumePending = resume > Duration.zero ? resume : null;
      // Pass the start offset to mpv while loading the file. Seeking right
      // after open() can run before the demuxer is ready and silently land on
      // the beginning of the video.
      await _player.open(
        Media(
          Uri.file(path).toString(),
          // Always set start so mpv resets it between different files.
          start: resume,
        ),
      );
      _clock.onSeek(resume);
      if (mounted) {
        setState(() => _position = resume);
      }
      await _player.setSubtitleTrack(SubtitleTrack.no());
      if (platform is NativePlayer) {
        await platform.setProperty('sub-auto', 'no');
        await platform.setProperty('sub-visibility', 'no');
      }
      _videoReady = true;
      if (mounted) {
        setState(() => _loading = false);
      }
      unawaited(_discoverEmbeddedSubtitles(path));
      if (resume > Duration.zero) {
        unawaited(_verifyResume(resume, path));
      }
      await Future<void>.delayed(const Duration(milliseconds: 1200));
      await _refreshDiagnostics();
    } on Object catch (error) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = error.toString();
        });
      }
    }
  }

  /// Fallback for containers where mpv ignores the initial `start` offset.
  /// Waits for the duration to be known, then seeks forward only when playback
  /// still clearly sits before the saved position.
  Future<void> _verifyResume(Duration target, String path) async {
    try {
      if (_player.state.duration <= Duration.zero) {
        try {
          await _player.stream.duration
              .firstWhere((value) => value > Duration.zero)
              .timeout(const Duration(seconds: 6));
        } on Object {
          return;
        }
      }
      if (!mounted || _path != path) {
        return;
      }
      final current = _player.state.position;
      if (current + const Duration(seconds: 5) < target) {
        await _player.seek(target);
        _clock.onSeek(target);
        if (mounted && _path == path) {
          setState(() => _position = target);
        }
      }
    } on Object {
      // Restoring the position is best effort.
    } finally {
      if (_resumePending == target) {
        _resumePending = null;
      }
    }
  }

  Future<void> _refreshDiagnostics() async {
    final platform = _player.platform;
    if (platform is! NativePlayer) {
      return;
    }
    try {
      final values = await Future.wait([
        platform.getProperty('hwdec-current'),
        platform.getProperty('video-codec'),
        platform.getProperty('audio-codec-name'),
      ]);
      if (mounted) {
        setState(() {
          _hwdecCurrent = values[0];
          _videoCodec = values[1];
          _audioCodec = values[2];
        });
      }
    } on Object {
      // Diagnostics are best effort during the spike.
    }
  }

  Future<void> _seekBy(Duration delta) async {
    final target = _position + delta;
    final max = _duration.inMilliseconds;
    final clamped = max <= 0
        ? target
        : Duration(milliseconds: target.inMilliseconds.clamp(0, max));
    await _seekTo(clamped);
  }

  Future<void> _seekTo(Duration target, {bool exitLoop = true}) async {
    if (exitLoop && _lineLoop != null) {
      setState(() => _lineLoop = null);
    }
    _clock.onSeek(target);
    await _player.seek(target);
  }

  /// Wraps playback back to the loop start when the current position reaches
  /// the loop end. Manual seeks exit loop mode first, so this never fights the
  /// user's own seeking.
  void _maybeWrapLineLoop(Duration position) {
    final loop = _lineLoop;
    if (loop == null || _loopSeeking) {
      return;
    }
    if (!_playing && !_player.state.playing) {
      return;
    }
    if (!loop.isFinishedAt(position.inMilliseconds)) {
      return;
    }
    _loopSeeking = true;
    unawaited(
      _seekTo(
        Duration(milliseconds: loop.startMs),
        exitLoop: false,
      ).whenComplete(() => _loopSeeking = false),
    );
  }

  void _toggleLineLoop() {
    final l10n = AppLocalizations.of(context);
    if (_lineLoop != null) {
      setState(() => _lineLoop = null);
      _showPlayerToast(l10n.playerLoopOff);
      return;
    }
    final positionMs = _clock.position.inMilliseconds;
    final loop = LineLoop.fromLine(
      _activeSubtitle,
      positionMs: positionMs,
      offsetMs: _subtitleOffsetMs,
    );
    setState(() => _lineLoop = loop);
    if (!loop.contains(positionMs)) {
      unawaited(_seekTo(Duration(milliseconds: loop.startMs), exitLoop: false));
    }
    _showPlayerToast(l10n.playerLoopOn);
  }

  void _showPlayerToast(String message) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) {
      return;
    }
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(milliseconds: 1100),
        ),
      );
  }

  /// Optional auto-pause for dictionary lookups. It only pauses when the user
  /// enabled the preference, playback is running, and the popup opened.
  void _handleLookupOpened() {
    final autoPause =
        ref.read(appPreferencesProvider).value?.autoPauseOnLookup ?? true;
    if (shouldAutoPauseForLookup(
      autoPauseEnabled: autoPause,
      playing: _player.state.playing || _playing,
      popupOpened: true,
    )) {
      unawaited(_player.pause());
    }
  }

  Future<void> _selectAudio(String? id) async {
    if (id == null) {
      return;
    }
    final track = _tracks.audio.where((track) => track.id == id).firstOrNull;
    if (track != null) {
      await _player.setAudioTrack(track);
      setState(() => _selectedAudioId = id);
    }
  }

  Future<void> _togglePlay() async {
    await _player.playOrPause();
  }

  Future<void> _changeVolume(double delta) async {
    final next = (_volume + delta).clamp(0, 100).toDouble();
    await _player.setVolume(next);
  }

  Future<void> _toggleMute() async {
    if (_volume > 0) {
      _lastVolume = _volume;
      await _player.setVolume(0);
      return;
    }
    await _player.setVolume(_lastVolume <= 0 ? 100 : _lastVolume);
  }

  Future<void> _toggleFurigana() async {
    final current =
        ref.read(appPreferencesProvider).value?.showFurigana ?? true;
    final next = !current;
    await ref.read(preferencesRepositoryProvider).setShowFurigana(next);
    if (!mounted) {
      return;
    }
    ref.invalidate(appPreferencesProvider);
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger?.hideCurrentSnackBar();
    messenger?.showSnackBar(
      SnackBar(
        content: Text(next ? l10n.playerFuriganaOn : l10n.playerFuriganaOff),
        duration: const Duration(milliseconds: 900),
      ),
    );
  }

  Future<void> _changeRate(int direction) async {
    const rates = [0.5, 0.75, 1.0, 1.25, 1.5, 2.0];
    var index = rates.indexWhere((value) => (value - _rate).abs() < 0.01);
    if (index < 0) {
      index = rates.indexOf(1);
    }
    final next = (index + direction).clamp(0, rates.length - 1);
    if (next != index) {
      await _player.setRate(rates[next]);
    }
  }

  void _seekSubtitle(int direction) {
    final timeline = _timeline;
    if (timeline == null) {
      return;
    }
    final navigation = SubtitleNavigation(timeline);
    final positionMs = _position.inMilliseconds + _subtitleOffsetMs;
    final targetMs = direction < 0
        ? navigation.previousStartMs(positionMs)
        : navigation.nextStartMs(positionMs);
    if (targetMs == null) {
      return;
    }
    final seekMs = targetMs - _subtitleOffsetMs;
    unawaited(_seekTo(Duration(milliseconds: seekMs < 0 ? 0 : seekMs)));
  }

  void _toggleFullscreen() {
    final window = wm.WindowManager.instance.getCurrent();
    if (window == null) {
      return;
    }
    _setFullscreen(!window.isFullScreen);
  }

  void _exitFullscreen() {
    _setFullscreen(false);
  }

  void _setFullscreen(bool value) {
    final window = wm.WindowManager.instance.getCurrent();
    if (window == null) {
      return;
    }
    try {
      window.isFullScreen = value;
      if (mounted) {
        setState(() => _isFullscreen = window.isFullScreen);
      }
    } on Object catch (error) {
      if (mounted) {
        ScaffoldMessenger.maybeOf(context)
            ?.showSnackBar(SnackBar(content: Text('$error')));
      }
    }
  }

  Future<void> _showShortcutHelp() {
    final l10n = AppLocalizations.of(context);
    return showDialog<void>(
      context: context,
      builder: (context) => _ShortcutHelpDialog(l10n: l10n),
    );
  }

  bool get _hasUsableSubtitleTrack =>
      _timeline != null || _embeddedSubtitles.isNotEmpty;

  Future<void> _showPlayerSettings() async {
    final l10n = AppLocalizations.of(context);
    if (_path != null && !_hasUsableSubtitleTrack) {
      await _checkAsrAvailability();
      if (!mounted) {
        return;
      }
    }
    await showDialog<void>(
      context: context,
      builder: (context) => PlayerSettingsDialog(
        path: _path,
        audioTracks: _audioTracks,
        selectedAudioId: _selectedAudioId,
        onAudioChanged: _selectAudio,
        videoParams: _videoParams,
        hwdecCurrent: _hwdecCurrent,
        videoCodec: _videoCodec,
        audioCodec: _audioCodec,
        subtitleCount: _tracks.subtitle
            .where((track) => track.id != 'auto' && track.id != 'no')
            .length,
        embeddedSubtitles: _embeddedSubtitles,
        selectedEmbeddedSubtitleIndex: _selectedEmbeddedSubtitle?.index,
        externalSubtitleName: _selectedEmbeddedSubtitle == null
            ? (_subtitlePath == null
                  ? null
                  : _subtitleSource ?? p.basename(_subtitlePath!))
            : null,
        subtitleBusy: _subtitleBusy,
        onSubtitleSelected: _selectEmbeddedSubtitle,
        onPickSubtitle: _pickSubtitle,
        showGenerateSubtitles: _path != null && !_hasUsableSubtitleTrack,
        asrChecking: _asrChecking,
        asrAvailability: _asrAvailability,
        onGenerateSubtitles: () {
          Navigator.of(context).pop();
          unawaited(_generateSubtitlesFromPlayer());
        },
        onOpenAsrSettings: () {
          Navigator.of(context).pop();
          unawaited(context.push('/settings?section=subtitles'));
        },
        l10n: l10n,
      ),
    );
  }

  Future<void> _checkAsrAvailability() async {
    if (_asrChecking) {
      return;
    }
    setState(() => _asrChecking = true);
    try {
      final prefs = await ref.read(preferencesRepositoryProvider).load();
      final availability = await ref
          .read(asrSubtitleServiceProvider)
          .availability(
            executable: prefs.asrWhisperExecutable,
            modelPath: prefs.asrWhisperModelPath,
          );
      if (mounted) {
        setState(() => _asrAvailability = availability);
      }
    } on Object catch (error) {
      if (mounted) {
        setState(
          () => _asrAvailability = AsrAvailability(
            available: false,
            reason: '$error',
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _asrChecking = false);
      }
    }
  }

  Future<void> _generateSubtitlesFromPlayer() async {
    if (_generatingSubtitles) {
      return;
    }
    final playback = widget.playback;
    final path = _path;
    if (path == null) {
      return;
    }
    final l10n = AppLocalizations.of(context);
    if (_asrAvailability == null || !_asrAvailability!.available) {
      await _checkAsrAvailability();
      if (!mounted) {
        return;
      }
    }
    final availability = _asrAvailability;
    if (availability == null || !availability.available) {
      await _showAsrNotInstalled(
        availability?.label ?? l10n.asrNotInstalledTitle,
      );
      return;
    }
    final prefs = await ref.read(preferencesRepositoryProvider).load();
    if (!mounted) {
      return;
    }
    setState(() => _generatingSubtitles = true);
    try {
      if (playback != null) {
        await _generateForLibraryEpisode(
          playback: playback,
          prefs: prefs,
          availability: availability,
          l10n: l10n,
        );
      } else {
        await _generateForStandaloneVideo(
          path: path,
          prefs: prefs,
          availability: availability,
          l10n: l10n,
        );
      }
    } on Object catch (error) {
      if (mounted) {
        _showPlayerToast(l10n.asrFailed('$error'));
      }
    } finally {
      if (mounted) {
        setState(() => _generatingSubtitles = false);
      }
    }
  }

  Future<void> _generateForLibraryEpisode({
    required LibraryPlayback playback,
    required AppPreferences prefs,
    required AsrAvailability availability,
    required AppLocalizations l10n,
  }) async {
    final existing = await _library.getTracks(playback.episodeId);
    final generated = existing.where((track) => track.isGenerated).toList();
    if (generated.isNotEmpty) {
      if (!mounted) {
        return;
      }
      final replace = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l10n.playerAsrReplaceTitle),
          content: Text(l10n.playerAsrReplaceBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.playerAsrKeep),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.playerAsrReplace),
            ),
          ],
        ),
      );
      if (replace != true || !mounted) {
        return;
      }
    }
    if (!await _confirmAsrGeneration(availability, l10n) || !mounted) {
      return;
    }
    await _pauseForGeneration();
    if (!mounted) {
      return;
    }
    final service = ref.read(asrSubtitleServiceProvider);
    final outcome = await showDialog<AsrOutcome<models.SubtitleTrack>>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AsrGenerationDialog<models.SubtitleTrack>(
        l10n: l10n,
        run: (cancellation, onProgress) => service.generateForEpisode(
          episodeId: playback.episodeId,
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
    final track = outcome.value;
    if (track != null) {
      await _loadSubtitles(
        track.path,
        sourceLabel: l10n.playerSubtitlesGenerated,
      );
      if (mounted) {
        setState(() => _selectedEmbeddedSubtitle = null);
        final segments = track.metadata['segments'];
        _showPlayerToast(l10n.asrDone(segments is int ? segments : 0));
      }
    } else if (outcome.cancelled) {
      _showPlayerToast(l10n.asrCancelled);
    } else {
      _showPlayerToast(l10n.asrFailed('${outcome.error}'));
    }
  }

  Future<void> _generateForStandaloneVideo({
    required String path,
    required AppPreferences prefs,
    required AsrAvailability availability,
    required AppLocalizations l10n,
  }) async {
    if (!await _confirmAsrGeneration(availability, l10n) || !mounted) {
      return;
    }
    await _pauseForGeneration();
    if (!mounted) {
      return;
    }
    _cleanupAsrTemp();
    final temp = Directory.systemTemp.createTempSync('andillo-player-asr-');
    _asrTempDirectory = temp;
    final output = File(p.join(temp.path, 'asr.srt'));
    final outcome = await showDialog<AsrOutcome<AsrResult>>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AsrGenerationDialog<AsrResult>(
        l10n: l10n,
        run: (cancellation, onProgress) => ref
            .read(asrServiceProvider)
            .generate(
              media: File(path),
              output: output,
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
    final result = outcome.value;
    if (result != null) {
      await _loadSubtitles(
        result.file.path,
        sourceLabel: l10n.playerSubtitlesGenerated,
      );
      if (mounted) {
        setState(() => _selectedEmbeddedSubtitle = null);
        _showPlayerToast(l10n.asrDone(result.segments));
      }
    } else if (outcome.cancelled) {
      _showPlayerToast(l10n.asrCancelled);
    } else {
      _showPlayerToast(l10n.asrFailed('${outcome.error}'));
    }
  }

  Future<void> _pauseForGeneration() async {
    if (_player.state.playing || _playing) {
      await _player.pause();
    }
  }

  Future<bool> _confirmAsrGeneration(
    AsrAvailability availability,
    AppLocalizations l10n,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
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
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.asrGenerate),
          ),
        ],
      ),
    );
    return confirmed == true;
  }

  Future<void> _showAsrNotInstalled(String reason) async {
    final l10n = AppLocalizations.of(context);
    final openSettings = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.asrNotInstalledTitle),
        content: SizedBox(
          width: 520,
          child: Text(l10n.asrNotInstalledBody(reason)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.commonClose),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.asrOpenSettings),
          ),
        ],
      ),
    );
    if (openSettings == true && mounted) {
      await context.push('/settings?section=subtitles');
    }
  }

  Map<ShortcutActivator, VoidCallback> _shortcutBindings() {
    final bindings = <ShortcutActivator, VoidCallback>{
      const SingleActivator(LogicalKeyboardKey.f11): _toggleFullscreen,
      const SingleActivator(LogicalKeyboardKey.escape): _exitFullscreen,
      // Available even while the AI prompt has focus: Ctrl is not used for
      // typing, so it cannot interfere with the question field.
      const SingleActivator(LogicalKeyboardKey.keyT, control: true):
          _toggleTutorPanel,
    };
    // While the AI question field is focused, let it receive typing. Clicking
    // the video moves focus back to the player and restores all shortcuts.
    if (_showAiPanel && !_playerFocusNode.hasPrimaryFocus) {
      return bindings;
    }
    bindings.addAll({
      const SingleActivator(LogicalKeyboardKey.space): () =>
          unawaited(_togglePlay()),
      const SingleActivator(LogicalKeyboardKey.keyK): () =>
          unawaited(_togglePlay()),
      const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
          unawaited(_seekBy(const Duration(seconds: -15))),
      const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
          unawaited(_seekBy(const Duration(seconds: 15))),
      const SingleActivator(LogicalKeyboardKey.keyJ): () =>
          unawaited(_seekBy(const Duration(seconds: -10))),
      const SingleActivator(LogicalKeyboardKey.keyL): () =>
          unawaited(_seekBy(const Duration(seconds: 10))),
      const SingleActivator(LogicalKeyboardKey.keyA): () => _seekSubtitle(-1),
      const SingleActivator(LogicalKeyboardKey.keyD): () => _seekSubtitle(1),
      const SingleActivator(LogicalKeyboardKey.keyS): _toggleLineLoop,
      const SingleActivator(LogicalKeyboardKey.comma): () => _seekSubtitle(-1),
      const SingleActivator(LogicalKeyboardKey.period): () => _seekSubtitle(1),
      const SingleActivator(LogicalKeyboardKey.arrowUp): () =>
          unawaited(_changeVolume(5)),
      const SingleActivator(LogicalKeyboardKey.arrowDown): () =>
          unawaited(_changeVolume(-5)),
      const SingleActivator(LogicalKeyboardKey.keyM): () =>
          unawaited(_toggleMute()),
      const SingleActivator(LogicalKeyboardKey.keyR): () =>
          unawaited(_toggleFurigana()),
      const SingleActivator(LogicalKeyboardKey.keyF): _toggleFullscreen,
      const SingleActivator(LogicalKeyboardKey.bracketLeft): () =>
          unawaited(_changeRate(-1)),
      const SingleActivator(LogicalKeyboardKey.bracketRight): () =>
          unawaited(_changeRate(1)),
      const SingleActivator(LogicalKeyboardKey.keyH): () =>
          unawaited(_showShortcutHelp()),
      const SingleActivator(LogicalKeyboardKey.keyT):
          _toggleTranslationVisibility,
      const SingleActivator(LogicalKeyboardKey.keyT, shift: true): () =>
          _openAiPanel(autoRunLine: true),
      const SingleActivator(LogicalKeyboardKey.slash, shift: true): () =>
          unawaited(_showShortcutHelp()),
    });
    return bindings;
  }

  AiWordContext _toAiWord(DictionaryMatch match) {
    return AiWordContext(
      expression: match.matchedForm,
      matchedForm: match.surface,
      reading: match.reading,
      deinflection: match.reasons,
      definitions: [
        for (final entry in match.entries.take(3))
          AiDefinition(
            source: entry.sourceName,
            expression: entry.expression,
            reading: entry.reading,
            definitions: [
              for (final node in entry.definitions)
                if (node is GlossaryText)
                  node.text
                else if (node is GlossaryElement)
                  node.children
                      .whereType<GlossaryText>()
                      .map((node) => node.text)
                      .join(),
            ],
            tags: entry.tags,
          ),
      ],
    );
  }

  void _openAiPanel({
    DictionaryMatch? word,
    bool autoRunLine = false,
    AiAction? action,
  }) {
    if (autoRunLine && _activeSubtitle == null) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).playerTutorNoLine),
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }
    setState(() {
      _showAiPanel = true;
      if (autoRunLine) {
        _aiSelectedWord = null;
        _aiAction = AiAction.explainLine;
        _aiAutoRun = true;
        _aiRunRequest++;
        return;
      }
      if (word != null) {
        _aiSelectedWord = _toAiWord(word);
        _aiAction =
            action ??
            (AiPanel.isWordAction(_aiAction)
                ? _aiAction
                : AiAction.explainWord);
        _aiAutoRun = true;
        _aiRunRequest++;
        return;
      }
      _aiAutoRun = false;
    });
  }

  void _onAiActionChanged(AiAction action) {
    if (_aiAction == action) {
      return;
    }
    setState(() => _aiAction = action);
  }

  /// Runs the AI panel's current word action for [match] without opening the
  /// dictionary popup first. Allowed while the tutor is open or playback is
  /// paused.
  void _runCurrentAiActionForWord(DictionaryMatch match) {
    if (!_showAiPanel && _playing) {
      return;
    }
    final action = AiPanel.isWordAction(_aiAction)
        ? _aiAction
        : AiAction.explainWord;
    _openAiPanel(word: match, action: action);
  }

  AiPlaybackContext? _aiPlaybackContext() {
    final line = _activeSubtitle;
    final path = _path;
    if (line == null || path == null) {
      return null;
    }
    final audioIndex = _audioTracks.indexWhere(
      (track) => track.id == _selectedAudioId,
    );
    final prefs = ref.read(appPreferencesProvider).value;
    final clip = subtitleClipRange(line, offsetMs: _subtitleOffsetMs);
    return AiPlaybackContext(
      sourcePath: path,
      sentenceStartMs: clip.startMs,
      sentenceEndMs: clip.endMs,
      audioTrack: audioIndex < 0 ? 0 : audioIndex,
      sourceTitle: p.basename(path),
      sourceEpisodeLabel: _episodeLabel,
      videoHeight: prefs?.videoHeight ?? 540,
      paddingMs: prefs?.miningPaddingMs ?? 150,
      includeVideo: prefs?.includeVideo ?? true,
    );
  }

  void _toggleTutorPanel() {
    if (_showAiPanel) {
      setState(() => _showAiPanel = false);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _playerFocusNode.requestFocus();
        }
      });
      return;
    }
    _openAiPanel();
  }

  List<AiLine> _aiPreviousLines() {
    final timeline = _timeline;
    if (timeline == null) {
      return const [];
    }
    final position = _position.inMilliseconds + _subtitleOffsetMs;
    final index = timeline.activeIndexAt(position);
    if (index == null) {
      return const [];
    }
    final lines = <AiLine>[];
    for (var cursor = index - 1; cursor >= 0 && lines.length < 3; cursor--) {
      final line = timeline.lines[cursor];
      if (line.isSign) {
        continue;
      }
      lines.insert(0, AiLine(text: line.text));
    }
    return lines;
  }

  void _openComposer(DictionaryMatch match) {
    final line = _activeSubtitle;
    final path = _path;
    if (line == null || path == null) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).libraryMissing)),
      );
      return;
    }
    final audioIndex = _audioTracks.indexWhere(
      (track) => track.id == _selectedAudioId,
    );
    final clip = subtitleClipRange(line, offsetMs: _subtitleOffsetMs);
    final definitions = [
      for (final entry in match.entries)
        MiningDefinition(
          source: entry.sourceName,
          expression: entry.expression,
          reading: entry.reading,
          definitions: [glossaryPlainText(entry.definitions)],
          glossaryJson: entry.glossaryJson,
          nodes: entry.definitions,
        ),
    ];
    final draft = MiningDraft(
      expression: match.matchedForm,
      reading: match.reading,
      sentence: line.text,
      definitions: definitions,
      sourcePath: path,
      sourceTimestampMs: clip.startMs,
      sentenceEndMs: clip.endMs,
      sourceTitle: p.basename(path),
      audioTrack: audioIndex < 0 ? 0 : audioIndex,
      origin: MiningOrigin.player,
    );
    unawaited(context.push('/mining/compose', extra: draft));
  }

  String _formatDuration(Duration value) {
    final hours = value.inHours;
    final minutes = value.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = value.inSeconds.remainder(60).toString().padLeft(2, '0');
    return hours > 0 ? '$hours:$minutes:$seconds' : '$minutes:$seconds';
  }

  Future<void> _saveProgress() {
    final playback = widget.playback;
    if (playback == null || !_videoReady || _resumePending != null) {
      return Future<void>.value();
    }
    // A library session is bound to one episode. Never write a position from a
    // different file (for example a video opened before the bound path) into
    // that episode's progress.
    if (_path != playback.videoPath) {
      return Future<void>.value();
    }
    final active = _progressSave;
    if (active != null) {
      return active;
    }
    final save = _writeProgress(playback);
    _progressSave = save;
    return save.whenComplete(() {
      if (identical(_progressSave, save)) {
        _progressSave = null;
      }
    });
  }

  Future<void> _writeProgress(LibraryPlayback playback) async {
    try {
      final durationMs = _duration.inMilliseconds;
      final finished =
          durationMs > 0 && _position.inMilliseconds >= durationMs * 0.95;
      await _library.updateProgress(
        episodeId: playback.episodeId,
        position: _position,
        watched: _position,
        finished: finished,
      );
    } on Object {
      // Progress saving is best effort during playback.
    }
  }

  Future<void> _closePlayer() async {
    await _saveProgress();
    // Make sure the final position is persisted even if a timer save was
    // already running when the user left the player.
    await _saveProgress();
    if (mounted) {
      Navigator.of(context).maybePop();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached) {
      unawaited(_saveProgress());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _subtitleTimer?.cancel();
    _progressTimer?.cancel();
    _playerFocusNode.dispose();
    _cleanupExtractedSubtitle();
    _cleanupAsrTemp();
    unawaited(_saveProgress());
    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }
    unawaited(_player.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.andillo;
    final prefs = ref.watch(appPreferencesProvider).value;
    final autoPauseLookup = prefs?.autoPauseOnLookup ?? true;
    final dictionary = ref.watch(dictionaryServiceProvider);
    final dictionaryService = dictionary.value;
    _maybeRequestHeatmap(dictionaryService);
    final timeline = _timeline;
    final positionMs = _position.inMilliseconds + _subtitleOffsetMs;
    final suggestion = timeline != null && _heatmap != null
        ? findIPlusOneSuggestion(
            heatmap: _heatmap!,
            timeline: timeline,
            positionMs: positionMs,
          )
        : null;

    return ListenableBuilder(
      listenable: _playerFocusNode,
      builder: (context, child) =>
          CallbackShortcuts(bindings: _shortcutBindings(), child: child!),
      child: Focus(
        focusNode: _playerFocusNode,
        autofocus: true,
        child: Scaffold(
          appBar: AppBar(
            leading: BackButton(onPressed: _closePlayer),
            title: Text(_episodeLabel ?? l10n.playerSpikeTitle),
            actions: [
              IconButton(
                tooltip: l10n.playerShortcuts,
                onPressed: _showShortcutHelp,
                icon: const Icon(Icons.keyboard_outlined),
              ),
              IconButton(
                tooltip: l10n.aiPanelTitle,
                onPressed: _openAiPanel,
                icon: const Icon(Icons.auto_awesome),
              ),
              IconButton(
                tooltip: l10n.dictionaryTitle,
                onPressed: () => context.push('/dictionary'),
                icon: const Icon(Icons.translate_outlined),
              ),
              IconButton(
                tooltip: l10n.playerOpenSubtitles,
                onPressed: _pickSubtitle,
                icon: const Icon(Icons.subtitles_outlined),
              ),
              if (widget.playback == null)
                IconButton(
                  tooltip: l10n.playerOpenVideo,
                  onPressed: _pickVideo,
                  icon: const Icon(Icons.folder_open_outlined),
                ),
              IconButton(
                tooltip: l10n.playerSettings,
                onPressed: _showPlayerSettings,
                icon: const Icon(Icons.settings_outlined),
              ),
              _CardGenerationIndicator(jobs: _cardGenerationJobs),
            ],
          ),
          body: Column(
            children: [
              if (_error != null)
                _ErrorBanner(
                  title: l10n.playerError,
                  message: _error!,
                  onDismiss: () => setState(() => _error = null),
                ),
              Expanded(
                child: Row(
                  children: [
                    Expanded(
                      child: _path == null
                          ? _EmptyPlayer(
                              onOpen: widget.playback == null
                                  ? _pickVideo
                                  : null,
                              title: l10n.playerNoVideoTitle,
                              body: widget.playback == null
                                  ? l10n.playerNoVideoBody
                                  : l10n.playerBoundEpisodeEmptyBody,
                              action: l10n.playerOpenVideo,
                            )
                          : Stack(
                              fit: StackFit.expand,
                              children: [
                                GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: _playerFocusNode.requestFocus,
                                  child: Video(
                                    controller: _videoController,
                                    controls: null,
                                  ),
                                ),
                                if (_loading || _buffering)
                                  const Center(
                                    child: CircularProgressIndicator(),
                                  ),
                                if (_subtitlePath != null)
                                  Positioned(
                                    top: 12,
                                    left: 12,
                                    child: _SubtitleToolbar(
                                      fileName:
                                          _subtitleSource ??
                                          p.basename(_subtitlePath!),
                                      offsetMs: _subtitleOffsetMs,
                                      onOpen: _pickSubtitle,
                                      onEarlier: () =>
                                          _changeSubtitleOffset(-100),
                                      onLater: () => _changeSubtitleOffset(100),
                                      translationName:
                                          _translationSource ??
                                          (_translationPath == null
                                              ? null
                                              : p.basename(_translationPath!)),
                                      translationOffsetMs: _translationOffsetMs,
                                      onOpenTranslation:
                                          _showTranslationChooser,
                                      onClearTranslation:
                                          _clearTranslationSubtitles,
                                      onTranslationEarlier: () =>
                                          _changeTranslationOffset(-100),
                                      onTranslationLater: () =>
                                          _changeTranslationOffset(100),
                                      l10n: l10n,
                                    ),
                                  ),
                                if (_activeSubtitle != null)
                                  Positioned(
                                    left: 16,
                                    right: 16,
                                    bottom: 16,
                                    child: _SubtitleOverlay(
                                      line: _activeSubtitle!,
                                      translation: _showTranslation
                                          ? _activeTranslation?.text.trim()
                                          : null,
                                      fontSize: prefs?.subtitleFontSize ?? 30,
                                      fontFamily:
                                          prefs?.subtitleFontFamily ??
                                          'NotoSansJP',
                                      showFurigana: prefs?.showFurigana ?? true,
                                      hoverEnabled:
                                          !_playing || autoPauseLookup,
                                      requireShift: true,
                                      hint: _playing
                                          ? null
                                          : l10n.playerPausedLookupHint,
                                      onPopupOpened: _handleLookupOpened,
                                      onAddToDeck: _openComposer,
                                      onAskAi: (match) =>
                                          _openAiPanel(word: match),
                                      onShiftSecondaryTap:
                                          _runCurrentAiActionForWord,
                                    ),
                                  ),
                                if (_lineLoop != null)
                                  Positioned(
                                    top: 12,
                                    right: 12,
                                    child: _LoopIndicator(
                                      loop: _lineLoop!,
                                      onExit: _toggleLineLoop,
                                      l10n: l10n,
                                    ),
                                  ),
                              ],
                            ),
                    ),
                    if (_showAiPanel)
                      SizedBox(
                        width: 400,
                        child: AiPanel(
                          locale: Localizations.localeOf(context).languageCode,
                          showTitle: _path == null
                              ? null
                              : p.basenameWithoutExtension(_path!),
                          currentLine: AiLine(
                            text: _activeSubtitle?.text ?? '',
                          ),
                          previousLines: _aiPreviousLines(),
                          selectedWord: _aiSelectedWord,
                          autoRun: _aiAutoRun,
                          runRequest: _aiRunRequest,
                          initialAction: _aiAction,
                          playbackContext: _aiPlaybackContext(),
                          onActionChanged: _onAiActionChanged,
                          onClose: () => setState(() => _showAiPanel = false),
                          onConfigure: () {
                            unawaited(context.push('/settings/ai'));
                          },
                        ),
                      ),
                  ],
                ),
              ),
              if (_path != null &&
                  timeline != null &&
                  timeline.lines.isNotEmpty)
                UnknownHeatmapStrip(
                  heatmap: _heatmap,
                  suggestion: suggestion,
                  positionMs: positionMs,
                  loading: dictionary.isLoading || _heatmapLoading,
                  hasDictionary: dictionaryService?.hasEnabledSources ?? false,
                  failed: dictionary.hasError || _heatmapFailed,
                  onSeekMs: (targetMs) {
                    final videoMs = targetMs - _subtitleOffsetMs;
                    unawaited(
                      _seekTo(
                        Duration(milliseconds: videoMs < 0 ? 0 : videoMs),
                      ),
                    );
                  },
                ),
              if (_path != null)
                _PlayerControls(
                  player: _player,
                  position: _position,
                  duration: _duration,
                  playing: _playing,
                  volume: _volume,
                  rate: _rate,
                  onOpen: widget.playback == null ? _pickVideo : null,
                  onTogglePlay: _togglePlay,
                  onSeekBy: _seekBy,
                  onSeek: (value) =>
                      _seekTo(Duration(milliseconds: value.round())),
                  onVolumeChanged: (value) => _player.setVolume(value),
                  onRateChanged: (value) => _player.setRate(value),
                  isFullscreen: _isFullscreen,
                  onToggleFullscreen: _toggleFullscreen,
                  loopActive: _lineLoop != null,
                  onToggleLoop: _toggleLineLoop,
                  subtitleStatus: _subtitleStatus(l10n),
                  formatDuration: _formatDuration,
                  colors: colors,
                  l10n: l10n,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

extension on Iterable<AudioTrack> {
  AudioTrack? get firstOrNull {
    final iterator = this.iterator;
    return iterator.moveNext() ? iterator.current : null;
  }
}

class _SubtitleToolbar extends StatelessWidget {
  const _SubtitleToolbar({
    required this.fileName,
    required this.offsetMs,
    required this.onOpen,
    required this.onEarlier,
    required this.onLater,
    required this.translationName,
    required this.translationOffsetMs,
    required this.onOpenTranslation,
    required this.onClearTranslation,
    required this.onTranslationEarlier,
    required this.onTranslationLater,
    required this.l10n,
  });

  final String fileName;
  final int offsetMs;
  final VoidCallback onOpen;
  final VoidCallback onEarlier;
  final VoidCallback onLater;
  final String? translationName;
  final int translationOffsetMs;
  final VoidCallback onOpenTranslation;
  final VoidCallback onClearTranslation;
  final VoidCallback onTranslationEarlier;
  final VoidCallback onTranslationLater;
  final AppLocalizations l10n;

  String _offsetLabel(int value) => value > 0 ? '+$value ms' : '$value ms';

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.62),
        borderRadius: BorderRadius.circular(AndilloRadii.pill),
        border: Border.all(color: colors.primary.withValues(alpha: 0.35)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _row(
            colors: colors,
            theme: theme,
            icon: Icons.subtitles_outlined,
            iconTooltip: l10n.playerOpenSubtitles,
            onIcon: onOpen,
            offsetMs: offsetMs,
            onEarlier: onEarlier,
            onLater: onLater,
            fileName: fileName,
            extraAction: IconButton(
              tooltip: l10n.playerTranslationOpen,
              onPressed: onOpenTranslation,
              icon: const Icon(Icons.translate, size: 16),
              color: colors.primarySoft,
              visualDensity: VisualDensity.compact,
              constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
              padding: EdgeInsets.zero,
            ),
          ),
          if (translationName != null) ...[
            const SizedBox(height: 2),
            _row(
              colors: colors,
              theme: theme,
              icon: Icons.translate,
              iconTooltip: l10n.playerTranslationSubtitles,
              onIcon: onOpenTranslation,
              offsetMs: translationOffsetMs,
              onEarlier: onTranslationEarlier,
              onLater: onTranslationLater,
              fileName: translationName!,
              extraAction: IconButton(
                tooltip: l10n.playerTranslationClear,
                onPressed: onClearTranslation,
                icon: const Icon(Icons.close, size: 15),
                color: colors.textMuted,
                visualDensity: VisualDensity.compact,
                constraints: const BoxConstraints(minWidth: 26, minHeight: 26),
                padding: EdgeInsets.zero,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _row({
    required AndilloColors colors,
    required ThemeData theme,
    required IconData icon,
    required String iconTooltip,
    required VoidCallback onIcon,
    required int offsetMs,
    required VoidCallback onEarlier,
    required VoidCallback onLater,
    required String fileName,
    required Widget extraAction,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: iconTooltip,
          onPressed: onIcon,
          icon: Icon(icon, size: 18),
          color: colors.primarySoft,
          visualDensity: VisualDensity.compact,
          constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
          padding: EdgeInsets.zero,
        ),
        IconButton(
          tooltip: l10n.playerSubtitlesEarlier,
          onPressed: onEarlier,
          icon: const Icon(Icons.remove, size: 16),
          color: colors.primarySoft,
          visualDensity: VisualDensity.compact,
          constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
          padding: EdgeInsets.zero,
        ),
        Text(
          _offsetLabel(offsetMs),
          style: theme.textTheme.bodySmall?.copyWith(
            color: colors.primarySoft,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        IconButton(
          tooltip: l10n.playerSubtitlesLater,
          onPressed: onLater,
          icon: const Icon(Icons.add, size: 16),
          color: colors.primarySoft,
          visualDensity: VisualDensity.compact,
          constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
          padding: EdgeInsets.zero,
        ),
        Container(
          width: 1,
          height: 16,
          margin: const EdgeInsets.symmetric(horizontal: 6),
          color: colors.primary.withValues(alpha: 0.3),
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 180),
          child: Text(
            fileName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(color: colors.textMuted),
          ),
        ),
        const SizedBox(width: 4),
        extraAction,
      ],
    );
  }
}

class _LoopIndicator extends StatelessWidget {
  const _LoopIndicator({
    required this.loop,
    required this.onExit,
    required this.l10n,
  });

  final LineLoop loop;
  final VoidCallback onExit;
  final AppLocalizations l10n;

  String _format(int milliseconds) {
    final duration = Duration(milliseconds: milliseconds);
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    final tenths = (duration.inMilliseconds.remainder(1000) ~/ 100).toString();
    return '$minutes:$seconds.$tenths';
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.fromLTRB(8, 2, 2, 2),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.62),
        borderRadius: BorderRadius.circular(AndilloRadii.pill),
        border: Border.all(color: colors.primary.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.repeat_one, size: 16, color: colors.primarySoft),
          const SizedBox(width: 6),
          Text(
            '${l10n.playerLoopActive} · '
            '${_format(loop.startMs)}–${_format(loop.endMs)}',
            style: theme.textTheme.labelSmall?.copyWith(
              color: colors.primarySoft,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          IconButton(
            tooltip: l10n.playerLoopOff,
            onPressed: onExit,
            icon: const Icon(Icons.close, size: 15),
            color: colors.textMuted,
            visualDensity: VisualDensity.compact,
            constraints: const BoxConstraints(minWidth: 26, minHeight: 26),
            padding: EdgeInsets.zero,
          ),
        ],
      ),
    );
  }
}

class _SubtitleOverlay extends StatelessWidget {
  const _SubtitleOverlay({
    required this.line,
    required this.fontSize,
    required this.fontFamily,
    required this.showFurigana,
    required this.hoverEnabled,
    required this.requireShift,
    this.translation,
    this.hint,
    this.onPopupOpened,
    this.onAddToDeck,
    this.onAskAi,
    this.onShiftSecondaryTap,
  });

  final SubtitleLine line;
  final String? translation;
  final double fontSize;
  final String fontFamily;
  final bool showFurigana;
  final bool hoverEnabled;
  final bool requireShift;
  final String? hint;
  final VoidCallback? onPopupOpened;
  final ValueChanged<DictionaryMatch>? onAddToDeck;
  final ValueChanged<DictionaryMatch>? onAskAi;
  final ValueChanged<DictionaryMatch>? onShiftSecondaryTap;

  @override
  Widget build(BuildContext context) {
    final translationText = translation?.trim();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.62),
        borderRadius: BorderRadius.circular(AndilloRadii.md),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (hint != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                hint!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: fontFamily,
                  fontSize: 11,
                  color: Colors.white.withValues(alpha: 0.55),
                ),
              ),
            ),
          DictionaryHoverText(
            text: line.text,
            textAlign: TextAlign.center,
            onAddToDeck: onAddToDeck,
            onAskAi: onAskAi,
            onShiftSecondaryTap: onShiftSecondaryTap,
            onPopupOpened: onPopupOpened,
            showFurigana: showFurigana,
            hoverEnabled: hoverEnabled,
            requireShift: requireShift,
            style: TextStyle(
              fontFamily: fontFamily,
              fontSize: fontSize,
              height: 1.25,
              color: Colors.white,
              shadows: const [Shadow(blurRadius: 6)],
            ),
          ),
          if (translationText != null && translationText.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              translationText,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: fontFamily,
                fontSize: fontSize * 0.6,
                height: 1.3,
                color: Colors.white.withValues(alpha: 0.78),
                shadows: const [Shadow(blurRadius: 5)],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _EmptyPlayer extends StatelessWidget {
  const _EmptyPlayer({
    required this.onOpen,
    required this.title,
    required this.body,
    required this.action,
  });

  final VoidCallback? onOpen;
  final String title;
  final String body;
  final String action;

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;
    final theme = Theme.of(context);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.movie_outlined, size: 56, color: colors.primary),
              const SizedBox(height: 16),
              Text(title, style: theme.textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text(
                body,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.textMuted,
                ),
              ),
              const SizedBox(height: 24),
              if (onOpen != null)
                FilledButton.icon(
                  onPressed: onOpen,
                  icon: const Icon(Icons.folder_open_outlined),
                  label: Text(action),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({
    required this.title,
    required this.message,
    required this.onDismiss,
  });

  final String title;
  final String message;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;
    final l10n = AppLocalizations.of(context);

    return Material(
      color: colors.coral.withValues(alpha: 0.16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            Icon(Icons.error_outline, color: colors.coral),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                '$title: $message',
                style: TextStyle(color: colors.text),
              ),
            ),
            IconButton(
              tooltip: l10n.dictionaryClose,
              onPressed: onDismiss,
              icon: const Icon(Icons.close),
              color: colors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}

class _CardGenerationIndicator extends StatelessWidget {
  const _CardGenerationIndicator({required this.jobs});

  final Stream<List<MediaJob>> jobs;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.andillo;
    final theme = Theme.of(context);
    return StreamBuilder<List<MediaJob>>(
      stream: jobs,
      builder: (context, snapshot) {
        final active = snapshot.data;
        if (active == null || active.isEmpty) {
          return const SizedBox.shrink();
        }
        return Tooltip(
          message: l10n.playerGeneratingCard,
          child: Container(
            margin: const EdgeInsets.only(left: 2, right: 10),
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
            decoration: BoxDecoration(
              color: colors.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AndilloRadii.pill),
              border: Border.all(color: colors.primary.withValues(alpha: 0.3)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: colors.primary,
                  ),
                ),
                const SizedBox(width: 7),
                Text(
                  l10n.playerGeneratingCard,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.primarySoft,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _PlayerControls extends StatelessWidget {
  const _PlayerControls({
    required this.player,
    required this.position,
    required this.duration,
    required this.playing,
    required this.volume,
    required this.rate,
    required this.onOpen,
    required this.onTogglePlay,
    required this.onSeekBy,
    required this.onSeek,
    required this.onVolumeChanged,
    required this.onRateChanged,
    required this.isFullscreen,
    required this.onToggleFullscreen,
    required this.loopActive,
    required this.onToggleLoop,
    required this.subtitleStatus,
    required this.formatDuration,
    required this.colors,
    required this.l10n,
  });

  final Player player;
  final Duration position;
  final Duration duration;
  final bool playing;
  final double volume;
  final double rate;
  final VoidCallback? onOpen;
  final Future<void> Function() onTogglePlay;
  final Future<void> Function(Duration) onSeekBy;
  final ValueChanged<double> onSeek;
  final ValueChanged<double> onVolumeChanged;
  final ValueChanged<double> onRateChanged;
  final bool isFullscreen;
  final VoidCallback onToggleFullscreen;
  final bool loopActive;
  final VoidCallback onToggleLoop;
  final String subtitleStatus;
  final String Function(Duration) formatDuration;
  final AndilloColors colors;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final maxMs = duration.inMilliseconds > 0 ? duration.inMilliseconds : 1;
    final positionMs = position.inMilliseconds.clamp(0, maxMs);

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.border)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              if (onOpen != null)
                IconButton(
                  tooltip: l10n.playerOpenVideo,
                  onPressed: onOpen,
                  icon: const Icon(Icons.folder_open_outlined),
                ),
              IconButton(
                tooltip: l10n.playerBack10,
                onPressed: () => onSeekBy(const Duration(seconds: -10)),
                icon: const Icon(Icons.replay_10),
              ),
              IconButton.filled(
                tooltip: playing ? l10n.playerPause : l10n.playerPlay,
                onPressed: onTogglePlay,
                icon: Icon(playing ? Icons.pause : Icons.play_arrow),
              ),
              IconButton(
                tooltip: l10n.playerForward10,
                onPressed: () => onSeekBy(const Duration(seconds: 10)),
                icon: const Icon(Icons.forward_10),
              ),
              IconButton(
                tooltip: loopActive ? l10n.playerLoopOff : l10n.playerLoopLine,
                onPressed: onToggleLoop,
                icon: const Icon(Icons.repeat_one),
                color: loopActive ? colors.primary : null,
              ),
              const SizedBox(width: 8),
              Text(
                '${formatDuration(position)} / ${formatDuration(duration)}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.textMuted,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Slider(
                  value: positionMs.toDouble(),
                  max: maxMs.toDouble(),
                  onChanged: onSeek,
                ),
              ),
              const SizedBox(width: 12),
              Icon(Icons.volume_up_outlined, color: colors.textMuted),
              SizedBox(
                width: 110,
                child: Slider(
                  value: volume.clamp(0, 100).toDouble(),
                  max: 100,
                  onChanged: onVolumeChanged,
                ),
              ),
              const SizedBox(width: 8),
              DropdownButton<double>(
                value: rate,
                underline: const SizedBox.shrink(),
                items: const [0.5, 0.75, 1.0, 1.25, 1.5, 2.0]
                    .map(
                      (value) => DropdownMenuItem(
                        value: value,
                        child: Text('${value}x'),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    onRateChanged(value);
                  }
                },
              ),
              IconButton(
                tooltip: isFullscreen
                    ? l10n.playerExitFullscreen
                    : l10n.playerFullscreen,
                onPressed: onToggleFullscreen,
                icon: Icon(
                  isFullscreen ? Icons.fullscreen_exit : Icons.fullscreen,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class PlayerSettingsDialog extends StatefulWidget {
  const PlayerSettingsDialog({
    required this.path,
    required this.audioTracks,
    required this.selectedAudioId,
    required this.onAudioChanged,
    required this.videoParams,
    required this.hwdecCurrent,
    required this.videoCodec,
    required this.audioCodec,
    required this.subtitleCount,
    required this.embeddedSubtitles,
    required this.selectedEmbeddedSubtitleIndex,
    required this.externalSubtitleName,
    required this.subtitleBusy,
    required this.onSubtitleSelected,
    required this.onPickSubtitle,
    required this.showGenerateSubtitles,
    required this.asrChecking,
    required this.asrAvailability,
    required this.onGenerateSubtitles,
    required this.onOpenAsrSettings,
    required this.l10n,
    super.key,
  });

  final String? path;
  final List<AudioTrack> audioTracks;
  final String? selectedAudioId;
  final ValueChanged<String?> onAudioChanged;
  final VideoParams? videoParams;
  final String? hwdecCurrent;
  final String? videoCodec;
  final String? audioCodec;
  final int subtitleCount;
  final List<MediaStreamInfo> embeddedSubtitles;
  final int? selectedEmbeddedSubtitleIndex;
  final String? externalSubtitleName;
  final bool subtitleBusy;
  final Future<void> Function(MediaStreamInfo?) onSubtitleSelected;
  final Future<void> Function() onPickSubtitle;
  final bool showGenerateSubtitles;
  final bool asrChecking;
  final AsrAvailability? asrAvailability;
  final VoidCallback onGenerateSubtitles;
  final VoidCallback onOpenAsrSettings;
  final AppLocalizations l10n;

  @override
  State<PlayerSettingsDialog> createState() => _PlayerSettingsDialogState();
}

class _PlayerSettingsDialogState extends State<PlayerSettingsDialog> {
  late String? _selectedAudioId = widget.selectedAudioId;
  late String _subtitleSelection = widget.selectedEmbeddedSubtitleIndex != null
      ? 'embedded:${widget.selectedEmbeddedSubtitleIndex}'
      : (widget.externalSubtitleName != null ? 'external' : 'off');

  String get _effectiveSubtitleSelection {
    if (_subtitleSelection == 'external' &&
        widget.externalSubtitleName == null) {
      return 'off';
    }
    if (_subtitleSelection.startsWith('embedded:')) {
      final index = int.tryParse(
        _subtitleSelection.substring('embedded:'.length),
      );
      if (!widget.embeddedSubtitles.any((track) => track.index == index)) {
        return 'off';
      }
    }
    return _subtitleSelection;
  }

  String _subtitleTrackLabel(MediaStreamInfo track) {
    final parts = <String>[
      '${track.index}',
      track.language ?? '?',
      track.codec ?? '?',
      if (track.title != null && track.title!.trim().isNotEmpty)
        track.title!.trim(),
    ];
    return parts.join(' · ');
  }

  String _videoSummary() {
    final params = widget.videoParams;
    if (params == null) {
      return '—';
    }
    final size = '${params.w ?? '?'}x${params.h ?? '?'}';
    final pixel = params.hwPixelformat ?? params.pixelformat ?? '?';
    return '$size · $pixel';
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;
    final theme = Theme.of(context);
    final l10n = widget.l10n;
    final audioTracks = widget.audioTracks;

    return AlertDialog(
      title: Text(l10n.playerSettings),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Icon(Icons.audiotrack_outlined, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    l10n.playerAudioTrack,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.textMuted,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: audioTracks.isEmpty
                        ? Text(
                            l10n.playerNoAudioTracks,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.textMuted,
                            ),
                          )
                        : DropdownButton<String>(
                            value: _selectedAudioId,
                            isExpanded: true,
                            underline: const SizedBox.shrink(),
                            items: audioTracks
                                .map(
                                  (track) => DropdownMenuItem(
                                    value: track.id,
                                    child: Text(
                                      '${track.id} · '
                                      '${track.language ?? '?'} · '
                                      '${track.codec ?? '?'}',
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) {
                              setState(() => _selectedAudioId = value);
                              widget.onAudioChanged(value);
                            },
                          ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.subtitles_outlined, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    l10n.playerSubtitles,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.textMuted,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: DropdownButton<String>(
                      value: _effectiveSubtitleSelection,
                      isExpanded: true,
                      underline: const SizedBox.shrink(),
                      items: [
                        DropdownMenuItem(
                          value: 'off',
                          child: Text(l10n.playerSubtitlesOff),
                        ),
                        if (widget.externalSubtitleName != null)
                          DropdownMenuItem(
                            value: 'external',
                            child: Text(
                              '${l10n.playerSubtitlesExternal}: '
                              '${widget.externalSubtitleName}',
                            ),
                          ),
                        for (final track in widget.embeddedSubtitles)
                          DropdownMenuItem(
                            value: 'embedded:${track.index}',
                            child: Text(_subtitleTrackLabel(track)),
                          ),
                      ],
                      onChanged: widget.subtitleBusy
                          ? null
                          : (value) {
                              if (value == null) {
                                return;
                              }
                              setState(() => _subtitleSelection = value);
                              if (value == 'off') {
                                unawaited(widget.onSubtitleSelected(null));
                                return;
                              }
                              if (value == 'external') {
                                return;
                              }
                              final index = int.tryParse(
                                value.substring('embedded:'.length),
                              );
                              for (final track in widget.embeddedSubtitles) {
                                if (track.index == index) {
                                  unawaited(widget.onSubtitleSelected(track));
                                  break;
                                }
                              }
                            },
                    ),
                  ),
                ],
              ),
              if (widget.subtitleBusy) ...[
                const SizedBox(height: 6),
                Text(
                  l10n.playerSubtitlesExtracting,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.textMuted,
                  ),
                ),
                const SizedBox(height: 4),
                const LinearProgressIndicator(minHeight: 2),
              ],
              if (widget.embeddedSubtitles.isEmpty &&
                  widget.externalSubtitleName == null) ...[
                const SizedBox(height: 4),
                Text(
                  l10n.playerSubtitlesNoEmbedded,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.textFaint,
                  ),
                ),
              ],
              if (widget.showGenerateSubtitles) ...[
                const SizedBox(height: 10),
                Text(
                  l10n.playerGenerateWhisperHint,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.textMuted,
                  ),
                ),
                const SizedBox(height: 6),
                if (widget.asrChecking) ...[
                  Text(
                    l10n.playerAsrChecking,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const LinearProgressIndicator(minHeight: 2),
                ] else if (widget.asrAvailability?.available ?? true)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: FilledButton.tonalIcon(
                      onPressed: widget.onGenerateSubtitles,
                      icon: const Icon(Icons.auto_awesome, size: 18),
                      label: Text(l10n.playerGenerateWhisper),
                    ),
                  )
                else ...[
                  Text(
                    l10n.asrMissing(widget.asrAvailability!.label),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.coral,
                    ),
                  ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: widget.onOpenAsrSettings,
                      icon: const Icon(Icons.settings_outlined, size: 18),
                      label: Text(l10n.asrOpenSettings),
                    ),
                  ),
                ],
              ],
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: widget.subtitleBusy
                      ? null
                      : () {
                          Navigator.of(context).pop();
                          unawaited(widget.onPickSubtitle());
                        },
                  icon: const Icon(Icons.folder_open_outlined, size: 18),
                  label: Text(l10n.playerOpenSubtitles),
                ),
              ),
              const SizedBox(height: 4),
              if (widget.path != null)
                Text(
                  p.basename(widget.path!),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.textFaint,
                  ),
                ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 14,
                runSpacing: 4,
                children: [
                  _Diagnostic(
                    label: l10n.playerDiagnostics,
                    value: _videoSummary(),
                    colors: colors,
                  ),
                  _Diagnostic(
                    label: 'hwdec',
                    value: widget.hwdecCurrent ?? '—',
                    colors: colors,
                  ),
                  _Diagnostic(
                    label: 'codec',
                    value:
                        '${widget.videoCodec ?? '—'} / '
                        '${widget.audioCodec ?? '—'}',
                    colors: colors,
                  ),
                  _Diagnostic(
                    label: 'subtitles',
                    value: '${widget.subtitleCount}',
                    colors: colors,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonDone),
        ),
      ],
    );
  }
}

class _Diagnostic extends StatelessWidget {
  const _Diagnostic({
    required this.label,
    required this.value,
    required this.colors,
  });

  final String label;
  final String value;
  final AndilloColors colors;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '$label: ',
            style: theme.textTheme.bodySmall?.copyWith(color: colors.textFaint),
          ),
          TextSpan(
            text: value,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.primarySoft,
            ),
          ),
        ],
      ),
    );
  }
}

class _ShortcutHelpDialog extends StatelessWidget {
  const _ShortcutHelpDialog({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final rows = <(String, String)>[
      ('Space / K', l10n.playerShortcutPlayPause),
      ('←', l10n.playerShortcutSeekBack15),
      ('→', l10n.playerShortcutSeekForward15),
      ('J', l10n.playerShortcutSeekBack10),
      ('L', l10n.playerShortcutSeekForward10),
      ('A / ,', l10n.playerShortcutPreviousLine),
      ('D / .', l10n.playerShortcutNextLine),
      ('S', l10n.playerShortcutLoopLine),
      ('↑ / ↓', l10n.playerShortcutVolumeUpDown),
      ('M', l10n.playerShortcutMute),
      ('R', l10n.playerShortcutToggleFurigana),
      ('T', l10n.playerShortcutToggleTranslation),
      ('[ / ]', l10n.playerShortcutSpeedDownUp),
      ('Shift + T', l10n.playerShortcutTutor),
      ('Shift + right-click', l10n.playerShortcutAiWord),
      ('Ctrl + T', l10n.playerShortcutToggleTutor),
      ('F / F11', l10n.playerShortcutToggleFullscreen),
      ('Esc', l10n.playerShortcutExitFullscreen),
      ('H / ?', l10n.playerShortcutHelp),
    ];
    final colors = context.andillo;
    final theme = Theme.of(context);

    return AlertDialog(
      title: Text(l10n.playerShortcuts),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final row in rows)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 92,
                        child: Text(
                          row.$1,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontFamily: 'monospace',
                            color: colors.primarySoft,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(row.$2, style: theme.textTheme.bodySmall),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 8),
              Text(
                l10n.playerShortcutAiNote,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonDone),
        ),
      ],
    );
  }
}
