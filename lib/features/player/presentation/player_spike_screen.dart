import 'dart:async';
import 'dart:io';

import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/theme/theme_extensions.dart';
import 'package:andillo/core/dictionary/models.dart';
import 'package:andillo/core/playback/playback_clock.dart';
import 'package:andillo/core/subtitles/models.dart';
import 'package:andillo/core/subtitles/subtitle_loader.dart';
import 'package:andillo/core/subtitles/subtitle_navigation.dart';
import 'package:andillo/core/subtitles/subtitle_timeline.dart';
import 'package:andillo/features/ai/domain/ai_models.dart';
import 'package:andillo/features/ai/presentation/ai_panel.dart';
import 'package:andillo/features/dictionary/presentation/dictionary_hover_text.dart';
import 'package:andillo/features/library/data/library_repository.dart';
import 'package:andillo/features/library/domain/library_models.dart'
    show LibraryPlayback;
import 'package:andillo/features/mining/domain/mining_models.dart';
import 'package:andillo/features/settings/data/preferences_repository.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:path/path.dart' as p;
import 'package:window_manager/window_manager.dart' as wm;

class PlayerSpikeScreen extends ConsumerStatefulWidget {
  const PlayerSpikeScreen({this.playback, super.key});

  final LibraryPlayback? playback;

  @override
  ConsumerState<PlayerSpikeScreen> createState() => _PlayerSpikeScreenState();
}

class _PlayerSpikeScreenState extends ConsumerState<PlayerSpikeScreen> {
  late final Player _player;
  late final VideoController _videoController;
  late final PlaybackClock _clock;
  final _subscriptions = <StreamSubscription<dynamic>>[];
  late final LibraryRepository _library;
  Timer? _subtitleTimer;
  Timer? _progressTimer;
  bool _progressSaving = false;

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
  SubtitleLine? _activeSubtitle;
  List<SubtitleLine> _upcoming = const [];
  int _subtitleOffsetMs = 0;
  String _subtitleKey = '';
  bool _showAiPanel = false;
  AiWordContext? _aiSelectedWord;
  bool _aiAutoRun = false;
  bool _aiDemoStarted = false;
  String? _episodeLabel;
  final _playerFocusNode = FocusNode(debugLabel: 'player');
  bool _isFullscreen = false;
  double _lastVolume = 100;

  List<AudioTrack> get _audioTracks => _tracks.audio
      .where((track) => track.id != 'auto' && track.id != 'no')
      .toList(growable: false);

  @override
  void initState() {
    super.initState();
    MediaKit.ensureInitialized();
    _library = ref.read(libraryRepositoryProvider);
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

  Future<void> _loadSubtitles(String path) async {
    try {
      final document = await SubtitleLoader.load(path);
      if (!mounted) {
        return;
      }
      setState(() {
        _timeline = SubtitleTimeline(document.lines);
        _subtitlePath = path;
        _activeSubtitle = null;
        _upcoming = const [];
        _subtitleKey = '';
        _error = null;
      });
      _updateSubtitle();
    } on Object catch (error) {
      if (mounted) {
        setState(() => _error = error.toString());
      }
    }
  }

  void _updateSubtitle() {
    final timeline = _timeline;
    if (!mounted || timeline == null) {
      return;
    }
    final positionMs = _clock.position.inMilliseconds + _subtitleOffsetMs;
    final active = timeline.activeAt(positionMs);
    final upcoming = timeline.upcomingAt(positionMs);
    final key =
        '${active?.index ?? -1}|'
        '${upcoming.map((line) => line.index).join(',')}';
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
      _upcoming = upcoming;
      _subtitleKey = key;
    });
  }

  void _changeSubtitleOffset(int deltaMs) {
    setState(() {
      _subtitleOffsetMs += deltaMs;
      _subtitleKey = '';
    });
    _updateSubtitle();
  }

  Future<void> _openPath(String path) async {
    if (_loading) {
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
      _path = path;
      _position = Duration.zero;
      _duration = Duration.zero;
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
      await _player.open(Media(Uri.file(path).toString()));
      _clock.onSeek(Duration.zero);
      final resume =
          widget.playback != null && widget.playback!.videoPath == path
          ? widget.playback!.startPosition
          : Duration.zero;
      if (resume > Duration.zero) {
        await _player.seek(resume);
        _clock.onSeek(resume);
        if (mounted) {
          setState(() => _position = resume);
        }
      }
      await _player.setSubtitleTrack(SubtitleTrack.no());
      if (platform is NativePlayer) {
        await platform.setProperty('sub-auto', 'no');
        await platform.setProperty('sub-visibility', 'no');
      }
      if (mounted) {
        setState(() => _loading = false);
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

  Future<void> _seekTo(Duration target) async {
    _clock.onSeek(target);
    await _player.seek(target);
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

  Future<void> _changeRate(int direction) async {
    const rates = [0.5, 0.75, 1.0, 1.25, 1.5, 2.0];
    var index = rates.indexWhere((value) => (value - _rate).abs() < 0.01);
    if (index < 0) {
      index = rates.indexOf(1.0);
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
    unawaited(
      _seekTo(Duration(milliseconds: seekMs < 0 ? 0 : seekMs)),
    );
  }

  void _toggleFullscreen() {
    final window = wm.WindowManager.instance.getCurrent();
    if (window == null) {
      return;
    }
    _setFullscreen(!window.isFullScreen);
  }

  void _exitFullscreen() {
    if (_isFullscreen) {
      _setFullscreen(false);
    }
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
        ScaffoldMessenger.maybeOf(
          context,
        )?.showSnackBar(SnackBar(content: Text('$error')));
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

  Map<ShortcutActivator, VoidCallback> _shortcutBindings() {
    final bindings = <ShortcutActivator, VoidCallback>{
      const SingleActivator(LogicalKeyboardKey.f11): _toggleFullscreen,
      if (_isFullscreen)
        const SingleActivator(LogicalKeyboardKey.escape): _exitFullscreen,
    };
    // The AI prompt contains a text field. Do not intercept typing there.
    if (_showAiPanel) {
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
      const SingleActivator(LogicalKeyboardKey.comma): () => _seekSubtitle(-1),
      const SingleActivator(LogicalKeyboardKey.period): () => _seekSubtitle(1),
      const SingleActivator(LogicalKeyboardKey.arrowUp): () =>
          unawaited(_changeVolume(5)),
      const SingleActivator(LogicalKeyboardKey.arrowDown): () =>
          unawaited(_changeVolume(-5)),
      const SingleActivator(LogicalKeyboardKey.keyM): () =>
          unawaited(_toggleMute()),
      const SingleActivator(LogicalKeyboardKey.keyF): _toggleFullscreen,
      const SingleActivator(LogicalKeyboardKey.bracketLeft): () =>
          unawaited(_changeRate(-1)),
      const SingleActivator(LogicalKeyboardKey.bracketRight): () =>
          unawaited(_changeRate(1)),
      const SingleActivator(LogicalKeyboardKey.keyH): () =>
          unawaited(_showShortcutHelp()),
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

  void _openAiPanel({DictionaryMatch? word}) {
    setState(() {
      _showAiPanel = true;
      _aiSelectedWord = word == null ? null : _toAiWord(word);
      _aiAutoRun = word != null;
    });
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
      return;
    }
    final audioIndex = _audioTracks.indexWhere(
      (track) => track.id == _selectedAudioId,
    );
    final definitions = [
      for (final entry in match.entries)
        MiningDefinition(
          source: entry.sourceName,
          expression: entry.expression,
          reading: entry.reading,
          definitions: [glossaryPlainText(entry.definitions)],
        ),
    ];
    final draft = MiningDraft(
      expression: match.matchedForm,
      reading: match.reading,
      sentence: line.text,
      definitions: definitions,
      sourcePath: path,
      sourceTimestampMs: line.startMs,
      sentenceEndMs: line.endMs,
      sourceTitle: p.basename(path),
      audioTrack: audioIndex < 0 ? 0 : audioIndex,
    );
    unawaited(context.push('/mining/compose', extra: draft));
  }

  String _formatDuration(Duration value) {
    final hours = value.inHours;
    final minutes = value.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = value.inSeconds.remainder(60).toString().padLeft(2, '0');
    return hours > 0 ? '$hours:$minutes:$seconds' : '$minutes:$seconds';
  }

  Future<void> _saveProgress() async {
    final playback = widget.playback;
    if (playback == null || _progressSaving) {
      return;
    }
    _progressSaving = true;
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
    } finally {
      _progressSaving = false;
    }
  }

  @override
  void dispose() {
    _subtitleTimer?.cancel();
    _progressTimer?.cancel();
    _playerFocusNode.dispose();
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

    return CallbackShortcuts(
      bindings: _shortcutBindings(),
      child: Focus(
        focusNode: _playerFocusNode,
        autofocus: true,
        child: Scaffold(
          appBar: AppBar(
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
              IconButton(
                tooltip: l10n.playerOpenVideo,
                onPressed: _pickVideo,
                icon: const Icon(Icons.folder_open_outlined),
              ),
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
                          onOpen: _pickVideo,
                          title: l10n.playerNoVideoTitle,
                          body: l10n.playerNoVideoBody,
                          action: l10n.playerOpenVideo,
                        )
                      : Stack(
                          fit: StackFit.expand,
                          children: [
                            Video(controller: _videoController, controls: null),
                            if (_loading || _buffering)
                              const Center(child: CircularProgressIndicator()),
                            if (_subtitlePath != null)
                              Positioned(
                                top: 12,
                                left: 12,
                                child: _SubtitleToolbar(
                                  fileName: p.basename(_subtitlePath!),
                                  offsetMs: _subtitleOffsetMs,
                                  onOpen: _pickSubtitle,
                                  onEarlier: () => _changeSubtitleOffset(-100),
                                  onLater: () => _changeSubtitleOffset(100),
                                  l10n: l10n,
                                ),
                              ),
                            if (_upcoming.isNotEmpty)
                              Positioned(
                                top: 12,
                                right: 12,
                                width: 280,
                                child: _UpcomingSubtitles(
                                  lines: _upcoming,
                                  title: l10n.playerNextSubtitles,
                                ),
                              ),
                            if (_activeSubtitle != null)
                              Positioned(
                                left: 16,
                                right: 16,
                                bottom: 16,
                                child: _SubtitleOverlay(
                                  line: _activeSubtitle!,
                                  fontSize: prefs?.subtitleFontSize ?? 30,
                                  fontFamily:
                                      prefs?.subtitleFontFamily ?? 'NotoSansJP',
                                  showFurigana: prefs?.showFurigana ?? true,
                                  hoverEnabled: !_playing,
                                  requireShift: true,
                                  hint: _playing
                                      ? null
                                      : l10n.playerPausedLookupHint,
                                  onAddToDeck: _openComposer,
                                  onAskAi: (match) => _openAiPanel(word: match),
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
                      currentLine: AiLine(text: _activeSubtitle?.text ?? ''),
                      previousLines: _aiPreviousLines(),
                      selectedWord: _aiSelectedWord,
                      autoRun: _aiAutoRun,
                      initialAction: _aiSelectedWord == null
                          ? AiAction.explainLine
                          : AiAction.explainWord,
                      onClose: () => setState(() => _showAiPanel = false),
                      onConfigure: () {
                        unawaited(context.push('/settings/ai'));
                      },
                    ),
                  ),
              ],
            ),
          ),
          if (_path != null)
            _PlayerControls(
              player: _player,
              path: _path!,
              position: _position,
              duration: _duration,
              playing: _playing,
              volume: _volume,
              rate: _rate,
              audioTracks: _audioTracks,
              selectedAudioId: _selectedAudioId,
              videoParams: _videoParams,
              hwdecCurrent: _hwdecCurrent,
              videoCodec: _videoCodec,
              audioCodec: _audioCodec,
              subtitleCount: _tracks.subtitle
                  .where((track) => track.id != 'auto' && track.id != 'no')
                  .length,
              onOpen: _pickVideo,
              onTogglePlay: _togglePlay,
              onSeekBy: _seekBy,
              onSeek: (value) => _seekTo(Duration(milliseconds: value.round())),
              onVolumeChanged: (value) => _player.setVolume(value),
              onRateChanged: (value) => _player.setRate(value),
              onAudioChanged: _selectAudio,
              formatDuration: _formatDuration,
              colors: colors,
              l10n: l10n,
            ),
        ],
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
    required this.l10n,
  });

  final String fileName;
  final int offsetMs;
  final VoidCallback onOpen;
  final VoidCallback onEarlier;
  final VoidCallback onLater;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;
    final theme = Theme.of(context);
    final offsetLabel = offsetMs > 0 ? '+$offsetMs ms' : '$offsetMs ms';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.62),
        borderRadius: BorderRadius.circular(AndilloRadii.pill),
        border: Border.all(color: colors.primary.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: l10n.playerOpenSubtitles,
            onPressed: onOpen,
            icon: const Icon(Icons.subtitles_outlined, size: 18),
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
            offsetLabel,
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
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.textMuted,
              ),
            ),
          ),
          const SizedBox(width: 6),
        ],
      ),
    );
  }
}

class _UpcomingSubtitles extends StatelessWidget {
  const _UpcomingSubtitles({required this.lines, required this.title});

  final List<SubtitleLine> lines;
  final String title;

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.58),
        borderRadius: BorderRadius.circular(AndilloRadii.md),
        border: Border.all(color: colors.primary.withValues(alpha: 0.25)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.labelSmall?.copyWith(
              color: colors.primary,
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(height: 6),
          for (final line in lines)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                line.text,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: 'NotoSansJP',
                  fontSize: 12,
                  height: 1.3,
                  color: Color(0xFFD8FFE0),
                ),
              ),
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
    this.hint,
    this.onAddToDeck,
    this.onAskAi,
  });

  final SubtitleLine line;
  final double fontSize;
  final String fontFamily;
  final bool showFurigana;
  final bool hoverEnabled;
  final bool requireShift;
  final String? hint;
  final ValueChanged<DictionaryMatch>? onAddToDeck;
  final ValueChanged<DictionaryMatch>? onAskAi;

  @override
  Widget build(BuildContext context) {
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

  final VoidCallback onOpen;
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

class _PlayerControls extends StatelessWidget {
  const _PlayerControls({
    required this.player,
    required this.path,
    required this.position,
    required this.duration,
    required this.playing,
    required this.volume,
    required this.rate,
    required this.audioTracks,
    required this.selectedAudioId,
    required this.videoParams,
    required this.hwdecCurrent,
    required this.videoCodec,
    required this.audioCodec,
    required this.subtitleCount,
    required this.onOpen,
    required this.onTogglePlay,
    required this.onSeekBy,
    required this.onSeek,
    required this.onVolumeChanged,
    required this.onRateChanged,
    required this.onAudioChanged,
    required this.formatDuration,
    required this.colors,
    required this.l10n,
  });

  final Player player;
  final String path;
  final Duration position;
  final Duration duration;
  final bool playing;
  final double volume;
  final double rate;
  final List<AudioTrack> audioTracks;
  final String? selectedAudioId;
  final VideoParams? videoParams;
  final String? hwdecCurrent;
  final String? videoCodec;
  final String? audioCodec;
  final int subtitleCount;
  final VoidCallback onOpen;
  final Future<void> Function() onTogglePlay;
  final Future<void> Function(Duration) onSeekBy;
  final ValueChanged<double> onSeek;
  final ValueChanged<double> onVolumeChanged;
  final ValueChanged<double> onRateChanged;
  final ValueChanged<String?> onAudioChanged;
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
            ],
          ),
          const SizedBox(height: 4),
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
                        value: selectedAudioId,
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
                        onChanged: onAudioChanged,
                      ),
              ),
              const SizedBox(width: 16),
              const Icon(Icons.subtitles_off_outlined, size: 18),
              const SizedBox(width: 6),
              Text(
                l10n.playerSubtitlesOff,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            p.basename(path),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(color: colors.textFaint),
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
                value: hwdecCurrent ?? '—',
                colors: colors,
              ),
              _Diagnostic(
                label: 'codec',
                value: '${videoCodec ?? '—'} / ${audioCodec ?? '—'}',
                colors: colors,
              ),
              _Diagnostic(
                label: 'subtitles',
                value: '$subtitleCount',
                colors: colors,
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _videoSummary() {
    final params = videoParams;
    if (params == null) {
      return '—';
    }
    final size = '${params.w ?? '?'}x${params.h ?? '?'}';
    final pixel = params.hwPixelformat ?? params.pixelformat ?? '?';
    return '$size · $pixel';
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
