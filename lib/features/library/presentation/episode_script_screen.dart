import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/theme/theme_extensions.dart';
import 'package:andillo/core/dictionary/dictionary_service.dart';
import 'package:andillo/core/dictionary/models.dart';
import 'package:andillo/core/media/ffmpeg_locator.dart';
import 'package:andillo/core/media/media_probe.dart';
import 'package:andillo/core/subtitles/models.dart';
import 'package:andillo/core/subtitles/subtitle_timeline.dart';
import 'package:andillo/features/dictionary/presentation/dictionary_hover_text.dart';
import 'package:andillo/features/library/data/library_repository.dart';
import 'package:andillo/features/library/domain/library_models.dart';
import 'package:andillo/features/library/presentation/episode_script_helpers.dart';
import 'package:andillo/features/player/script_playback.dart';
import 'package:andillo/features/settings/data/preferences_repository.dart';
import 'package:andillo/features/settings/domain/app_preferences.dart';
import 'package:andillo/features/word_notes/data/word_note_repository.dart';
import 'package:andillo/shared/background/banner_backdrop.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Readable episode script with a sticky mini player, dictionary lookups and
/// per-line mining actions.
class EpisodeScriptScreen extends ConsumerStatefulWidget {
  const EpisodeScriptScreen({
    required this.showId,
    required this.episodeId,
    this.playback,
    this.audioProbe,
    super.key,
  });

  final String showId;
  final String episodeId;

  /// Test seam. When omitted a `media_kit` player is created.
  final ScriptPlayback? playback;

  /// Test seam for probing the episode's audio streams.
  final Future<List<MediaStreamInfo>> Function(String path)? audioProbe;

  @override
  ConsumerState<EpisodeScriptScreen> createState() =>
      _EpisodeScriptScreenState();
}

class _EpisodeScriptScreenState extends ConsumerState<EpisodeScriptScreen> {
  final _scrollController = ScrollController();
  final _focusNode = FocusNode(debugLabel: 'episode-script');
  final _lineKeys = <int, GlobalKey>{};
  final _subscriptions = <StreamSubscription<dynamic>>[];

  late final LibraryRepository _library;
  ScriptPlayback? _playback;

  Show? _show;
  Episode? _episode;
  List<Episode> _episodes = const [];
  List<SubtitleTrack> _tracks = const [];
  SubtitleTrack? _track;
  List<SubtitleLine> _lines = const [];
  SubtitleTimeline? _timeline;
  Map<int, AnnotatedLine> _annotations = const {};
  Set<String> _notedExpressions = const {};
  EpisodeScriptFilter _filter = EpisodeScriptFilter.all;

  var _loading = true;
  var _loadingLines = false;
  var _annotating = false;
  String? _annotationKey;
  String? _error;
  String? _playerError;
  String? _openedPath;
  var _videoMissing = false;

  var _autoScroll = true;
  var _hasVideo = true;
  var _playing = false;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  int? _activeLineIndex;

  List<MediaStreamInfo> _audioStreams = const [];
  var _audioTrackIndex = 0;
  var _audioTrackEdited = false;

  @override
  void initState() {
    super.initState();
    _library = ref.read(libraryRepositoryProvider);
    _playback = widget.playback ?? MediaKitScriptPlayback();
    _bindPlayback(_playback!);
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  void _bindPlayback(ScriptPlayback playback) {
    _position = playback.position;
    _duration = playback.duration;
    _playing = playback.playing;
    _hasVideo = playback.hasVideo;
    _subscriptions.addAll([
      playback.positionStream.listen(_handlePosition),
      playback.durationStream.listen((duration) {
        if (mounted) {
          setState(() => _duration = duration);
        }
      }),
      playback.playingStream.listen((playing) {
        if (mounted) {
          setState(() => _playing = playing);
        }
      }),
      playback.hasVideoStream.listen((hasVideo) {
        if (mounted) {
          setState(() => _hasVideo = hasVideo);
        }
      }),
      playback.errorStream.listen((error) {
        if (mounted) {
          setState(() => _playerError = error);
        }
      }),
    ]);
  }

  void _handlePosition(Duration position) {
    final oldTick = _position.inMilliseconds ~/ 250;
    _position = position;
    final timeline = _timeline;
    final active = timeline?.activeAt(position.inMilliseconds)?.index;
    final changed = active != _activeLineIndex;
    _activeLineIndex = active;
    if (!mounted) {
      return;
    }
    if (changed || position.inMilliseconds ~/ 250 != oldTick) {
      setState(() {});
    }
    if (changed && active != null) {
      _scrollToLine(active);
    }
  }

  Future<void> _load() async {
    try {
      final show = await _library.getShow(widget.showId);
      final episodes = await _library.getEpisodes(widget.showId);
      final episode = await _library.getEpisode(widget.episodeId);
      final tracks = episode == null
          ? const <SubtitleTrack>[]
          : await _library.getTracks(episode.id);
      if (!mounted) {
        return;
      }
      var track = _track;
      if (track == null || !tracks.any((item) => item.id == track!.id)) {
        track =
            tracks.where((item) => item.isPrimary).firstOrNull ??
            tracks.firstOrNull;
      }
      setState(() {
        _show = show;
        _episodes = episodes;
        _episode = episode;
        _tracks = tracks;
        _track = track;
        _loading = false;
      });
      await _loadLines(track);
      if (episode != null) {
        await _openPlayback(episode);
        await _loadAudioTracks(episode.videoPath);
      }
    } on Object catch (error) {
      if (mounted) {
        setState(() {
          _error = '$error';
          _loading = false;
        });
      }
    }
  }

  Future<void> _loadLines(SubtitleTrack? track) async {
    if (track == null) {
      if (!mounted) {
        return;
      }
      setState(() {
        _lines = const [];
        _timeline = null;
        _annotations = const {};
        _notedExpressions = const {};
        _annotationKey = null;
        _activeLineIndex = null;
        _loadingLines = false;
      });
      return;
    }
    setState(() => _loadingLines = true);
    final lines = await _library.ensureLines(track);
    if (!mounted || _track?.id != track.id) {
      return;
    }
    final timeline = SubtitleTimeline(lines);
    setState(() {
      _lines = lines;
      _timeline = timeline;
      _annotations = const {};
      _notedExpressions = const {};
      _annotationKey = null;
      _activeLineIndex = timeline.activeAt(_position.inMilliseconds)?.index;
      _loadingLines = false;
    });
  }

  Future<void> _selectTrack(SubtitleTrack track) async {
    if (_track?.id == track.id) {
      return;
    }
    setState(() => _track = track);
    await _loadLines(track);
  }

  Future<void> _loadAudioTracks(String path) async {
    if (!File(path).existsSync()) {
      if (mounted && _audioStreams.isNotEmpty) {
        setState(() {
          _audioStreams = const [];
          _audioTrackIndex = 0;
        });
      }
      return;
    }
    List<MediaStreamInfo> streams;
    try {
      final probe = widget.audioProbe;
      streams = probe != null
          ? await probe(path)
          : (await MediaProbe(FfmpegLocator()).probe(path)).audioStreams;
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
    await _applyAudioTrack();
  }

  Future<void> _applyAudioTrack() async {
    if (_playback case final AudioTrackSelectablePlayback playback) {
      try {
        await playback.selectAudioTrack(_audioTrackIndex);
      } on Object catch (error) {
        if (mounted) {
          setState(() => _playerError = '$error');
        }
      }
    }
  }

  Future<void> _selectAudioTrack(int index) async {
    if (index == _audioTrackIndex) {
      return;
    }
    setState(() {
      _audioTrackIndex = index;
      _audioTrackEdited = true;
    });
    await _applyAudioTrack();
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
        ? '${l10n.playerAudioTrack} ${index + 1}'
        : parts.join(' · ');
  }

  Future<void> _openPlayback(Episode episode) async {
    final playback = _playback;
    if (playback == null || _openedPath == episode.videoPath) {
      return;
    }
    _openedPath = episode.videoPath;
    final start = episode.lastPosition;
    final missing = !File(episode.videoPath).existsSync();
    setState(() {
      _position = start;
      _activeLineIndex = _timeline?.activeAt(start.inMilliseconds)?.index;
      _videoMissing = missing;
    });
    if (missing) {
      return;
    }
    try {
      await playback.open(episode.videoPath, start: start);
    } on Object catch (error) {
      if (mounted) {
        setState(() => _playerError = '$error');
      }
    }
  }

  Future<void> _openPlayer() async {
    final episode = _episode;
    final show = _show;
    if (episode == null || show == null) {
      return;
    }
    await context.push(
      '/player/spike',
      extra: LibraryPlayback(
        episodeId: episode.id,
        videoPath: episode.videoPath,
        subtitlePath: _track?.path,
        title: episode.title,
        showTitle: show.title,
        number: episode.number,
        startPosition: _position,
      ),
    );
    if (mounted) {
      _openedPath = null;
      await _load();
    }
  }

  void _switchEpisode(Episode? episode) {
    if (episode == null) {
      return;
    }
    context.pushReplacement(
      '/library/${widget.showId}/episode/${episode.id}/script',
    );
  }

  void _scheduleAnnotations(DictionaryService? service) {
    final timeline = _timeline;
    if (service == null ||
        timeline == null ||
        timeline.lines.isEmpty ||
        !service.hasEnabledSources) {
      return;
    }
    final last = timeline.lines.last;
    final key =
        '${_track?.id}|${timeline.lines.length}|${last.endMs}|'
        '${service.revision}';
    if (key == _annotationKey) {
      return;
    }
    _annotationKey = key;
    unawaited(_annotateLines(service, key, timeline.lines));
  }

  Future<void> _annotateLines(
    DictionaryService service,
    String key,
    List<SubtitleLine> lines,
  ) async {
    // Let the current build finish before the first state update.
    await Future<void>.delayed(Duration.zero);
    if (!mounted || key != _annotationKey) {
      return;
    }
    setState(() => _annotating = true);
    try {
      final notes = await ref
          .read(wordNoteRepositoryProvider)
          .expressionsWithNotes();
      if (!mounted || key != _annotationKey) {
        return;
      }
      final result = <int, AnnotatedLine>{};
      for (var index = 0; index < lines.length; index++) {
        if (!mounted || key != _annotationKey) {
          return;
        }
        result[lines[index].index] = await service.annotate(lines[index].text);
        if (index % 20 == 19) {
          setState(() {
            _annotations = Map<int, AnnotatedLine>.of(result);
            _notedExpressions = notes;
          });
          await Future<void>.delayed(Duration.zero);
        }
      }
      if (!mounted || key != _annotationKey) {
        return;
      }
      setState(() {
        _annotations = Map<int, AnnotatedLine>.of(result);
        _notedExpressions = notes;
        _annotating = false;
      });
    } on Object {
      if (mounted && key == _annotationKey) {
        setState(() => _annotating = false);
      }
    }
  }

  Future<void> _markLineKnown(SubtitleLine line) async {
    final service = ref.read(dictionaryServiceProvider).value;
    final tokens = unknownScriptTokens(_annotations[line.index]);
    if (service == null || tokens.isEmpty) {
      return;
    }
    try {
      for (final token in tokens) {
        await service.markKnown(token.match!);
      }
      final updated = await service.annotate(line.text);
      if (!mounted) {
        return;
      }
      _annotationKey =
          '${_track?.id}|${_lines.length}|${_lines.isEmpty ? 0 : _lines.last.endMs}|'
          '${service.revision}';
      setState(() {
        _annotations = {..._annotations, line.index: updated};
        _annotating = false;
      });
      _snack(AppLocalizations.of(context).scriptMarkedKnown);
    } on Object catch (error) {
      if (mounted) {
        _snack('$error');
      }
    }
  }

  Future<void> _openComposer(DictionaryMatch match, SubtitleLine line) async {
    final show = _show;
    final episode = _episode;
    if (show == null || episode == null) {
      return;
    }
    final draft = buildScriptMiningDraft(
      show: show,
      episode: episode,
      line: line,
      match: match,
    );
    await context.push('/mining/compose', extra: draft);
    if (!mounted) {
      return;
    }
    try {
      final notes = await ref
          .read(wordNoteRepositoryProvider)
          .expressionsWithNotes();
      if (mounted) {
        setState(() => _notedExpressions = notes);
      }
    } on Object {
      // The mined indicator is best effort.
    }
  }

  Future<void> _copyLine(SubtitleLine line) async {
    await Clipboard.setData(ClipboardData(text: line.text));
    if (mounted) {
      _snack(AppLocalizations.of(context).scriptCopied);
    }
  }

  void _snack(String message) {
    ScaffoldMessenger.maybeOf(context)
        ?.showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _seekToLine(SubtitleLine line) async {
    final target = Duration(milliseconds: line.startMs);
    setState(() {
      _position = target;
      _activeLineIndex = line.index;
    });
    _scrollToLine(line.index);
    try {
      await _playback?.seek(target);
    } on Object {
      // Seeking is best effort; the script remains usable.
    }
  }

  Future<void> _seekRelative(int direction) async {
    final timeline = _timeline;
    if (timeline == null || timeline.lines.isEmpty) {
      return;
    }
    final positionMs = _position.inMilliseconds;
    final active = timeline.activeIndexAt(positionMs);
    int target;
    if (active == null) {
      target = direction > 0
          ? timeline.lines.indexWhere((line) => line.startMs > positionMs)
          : timeline.lines.lastIndexWhere((line) => line.startMs < positionMs);
    } else {
      target = (active + direction).clamp(0, timeline.lines.length - 1);
    }
    if (target < 0 || target >= timeline.lines.length) {
      return;
    }
    await _seekToLine(timeline.lines[target]);
  }

  Future<void> _togglePlay() async {
    try {
      await _playback?.playOrPause();
    } on Object {
      // Playback errors are surfaced through the player error banner.
    }
  }

  Future<void> _seekTo(Duration position) async {
    final clamped = _duration <= Duration.zero
        ? position
        : Duration(
            milliseconds: position.inMilliseconds.clamp(
              0,
              _duration.inMilliseconds,
            ),
          );
    _position = clamped;
    final timeline = _timeline;
    _activeLineIndex = timeline?.activeAt(clamped.inMilliseconds)?.index;
    if (mounted) {
      setState(() {});
    }
    try {
      await _playback?.seek(clamped);
    } on Object {
      // Seeking is best effort.
    }
  }

  void _scrollToLine(int lineIndex) {
    if (!_autoScroll) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_autoScroll) {
        return;
      }
      final lineContext = _lineKeys[lineIndex]?.currentContext;
      final reduced = context.andilloReducedMotion;
      final duration = reduced
          ? Duration.zero
          : const Duration(milliseconds: 220);
      if (lineContext != null) {
        Scrollable.ensureVisible(
          lineContext,
          alignment: 0.35,
          duration: duration,
          curve: Curves.easeOut,
        );
        return;
      }
      if (!_scrollController.hasClients) {
        return;
      }
      final visible = _visibleLines;
      final displayIndex = visible.indexWhere(
        (line) => line.index == lineIndex,
      );
      if (displayIndex < 0) {
        return;
      }
      final approximate = (displayIndex * 88.0).clamp(
        0.0,
        _scrollController.position.maxScrollExtent,
      );
      if (reduced) {
        _scrollController.jumpTo(approximate);
        return;
      }
      _scrollController.animateTo(
        approximate,
        duration: duration,
        curve: Curves.easeOut,
      );
    });
  }

  List<SubtitleLine> get _visibleLines => filterScriptLines(
    lines: _lines,
    filter: _filter,
    annotations: _annotations,
    notedExpressions: _notedExpressions,
  );

  Map<ShortcutActivator, VoidCallback> _shortcutBindings() {
    return {
      const SingleActivator(LogicalKeyboardKey.space): () =>
          unawaited(_togglePlay()),
      const SingleActivator(LogicalKeyboardKey.keyK): () =>
          unawaited(_togglePlay()),
      const SingleActivator(LogicalKeyboardKey.arrowDown): () =>
          unawaited(_seekRelative(1)),
      const SingleActivator(LogicalKeyboardKey.arrowUp): () =>
          unawaited(_seekRelative(-1)),
      const SingleActivator(LogicalKeyboardKey.period): () =>
          unawaited(_seekRelative(1)),
      const SingleActivator(LogicalKeyboardKey.comma): () =>
          unawaited(_seekRelative(-1)),
    };
  }

  Episode? get _previousEpisode {
    final episode = _episode;
    if (episode == null) {
      return null;
    }
    final index = _episodes.indexWhere((item) => item.id == episode.id);
    return index <= 0 ? null : _episodes[index - 1];
  }

  Episode? get _nextEpisode {
    final episode = _episode;
    if (episode == null) {
      return null;
    }
    final index = _episodes.indexWhere((item) => item.id == episode.id);
    return index < 0 || index >= _episodes.length - 1
        ? null
        : _episodes[index + 1];
  }

  @override
  void dispose() {
    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }
    unawaited(_playback?.dispose() ?? Future<void>.value());
    _scrollController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.andillo;
    final prefs = ref.watch(appPreferencesProvider).value;
    final dictionary = ref.watch(dictionaryServiceProvider);
    _scheduleAnnotations(dictionary.value);

    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final episode = _episode;
    if (episode == null) {
      return BannerScaffold(
        appBar: AppBar(title: Text(l10n.scriptTitle)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(AndilloSpacing.lg),
            child: Text(
              _error ?? l10n.libraryMissing,
              textAlign: TextAlign.center,
              style: TextStyle(color: colors.textMuted),
            ),
          ),
        ),
      );
    }

    return BannerScaffold(
      appBar: AppBar(
        title: Text(l10n.scriptTitle),
        actions: [
          IconButton(
            tooltip: l10n.scriptPreviousEpisode,
            onPressed: _previousEpisode == null
                ? null
                : () => _switchEpisode(_previousEpisode),
            icon: const Icon(Icons.skip_previous_outlined),
          ),
          IconButton(
            tooltip: l10n.scriptNextEpisode,
            onPressed: _nextEpisode == null
                ? null
                : () => _switchEpisode(_nextEpisode),
            icon: const Icon(Icons.skip_next_outlined),
          ),
        ],
      ),
      body: CallbackShortcuts(
        bindings: _shortcutBindings(),
        child: Focus(
          focusNode: _focusNode,
          autofocus: true,
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1100),
              child: Column(
                children: [
                  _buildPlayerHeader(context, l10n, prefs),
                  _buildFilterBar(context, l10n),
                  Expanded(child: _buildScript(context, l10n, prefs)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPlayerHeader(
    BuildContext context,
    AppLocalizations l10n,
    AppPreferences? prefs,
  ) {
    final colors = context.andillo;
    final episode = _episode;
    final show = _show;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: colors.surface.withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(AndilloRadii.lg),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  [
                    if (show != null) show.title,
                    if (episode != null) scriptEpisodeLabel(episode),
                  ].join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall
                      ?.copyWith(color: colors.textMuted),
                ),
              ),
              if (_tracks.length > 1)
                DropdownButtonHideUnderline(
                  child: DropdownButton<SubtitleTrack>(
                    value: _track,
                    isDense: true,
                    borderRadius: BorderRadius.circular(AndilloRadii.md),
                    items: [
                      for (var index = 0; index < _tracks.length; index++)
                        DropdownMenuItem(
                          value: _tracks[index],
                          child: Text(
                            '${l10n.scriptTrack} ${index + 1} · '
                            '${_tracks[index].language.toUpperCase()}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                    ],
                    onChanged: (track) {
                      if (track != null) {
                        unawaited(_selectTrack(track));
                      }
                    },
                  ),
                ),
            ],
          ),
          if (_audioStreams.length > 1) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                Icon(
                  Icons.audiotrack_outlined,
                  size: 16,
                  color: colors.textMuted,
                ),
                const SizedBox(width: 6),
                Text(
                  l10n.playerAudioTrack,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: colors.textMuted),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<int>(
                      key: const ValueKey('script-audio-track'),
                      value: _audioTrackIndex < _audioStreams.length
                          ? _audioTrackIndex
                          : 0,
                      isDense: true,
                      isExpanded: true,
                      borderRadius: BorderRadius.circular(AndilloRadii.md),
                      items: [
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
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          unawaited(_selectAudioTrack(value));
                        }
                      },
                    ),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 8),
          _buildVideoSurface(context, l10n),
          if (_playerError != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                _playerError!,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: colors.coral),
              ),
            ),
          _buildPlayerControls(context, l10n),
          Text(
            l10n.scriptKeyboardHint,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: colors.textFaint),
          ),
        ],
      ),
    );
  }

  Widget _buildVideoSurface(BuildContext context, AppLocalizations l10n) {
    final colors = context.andillo;
    return LayoutBuilder(
      builder: (context, constraints) {
        final height = math.min<double>(constraints.maxWidth * 9 / 16, 220);
        return ClipRRect(
          borderRadius: BorderRadius.circular(AndilloRadii.md),
          child: SizedBox(
            height: height,
            width: double.infinity,
            child: _videoMissing
                ? _PlayerPlaceholder(
                    icon: Icons.videocam_off_outlined,
                    label: l10n.scriptVideoMissing,
                    colors: colors,
                  )
                : !_hasVideo
                ? _PlayerPlaceholder(
                    icon: Icons.graphic_eq,
                    label: l10n.scriptAudioOnly,
                    colors: colors,
                  )
                : (_playback?.buildVideo() ??
                      _PlayerPlaceholder(
                        icon: Icons.play_circle_outline,
                        label: l10n.scriptOpenPlayer,
                        colors: colors,
                      )),
          ),
        );
      },
    );
  }

  Widget _buildPlayerControls(BuildContext context, AppLocalizations l10n) {
    final colors = context.andillo;
    final durationMs = _duration.inMilliseconds;
    final maxValue = durationMs > 0 ? durationMs.toDouble() : 1.0;
    final value = _position.inMilliseconds
        .clamp(0, maxValue.toInt())
        .toDouble();
    return Row(
      children: [
        IconButton(
          tooltip: _playing ? l10n.playerPause : l10n.playerPlay,
          onPressed: () => unawaited(_togglePlay()),
          icon: Icon(
            _playing ? Icons.pause_circle_filled : Icons.play_circle_filled,
          ),
          color: colors.primary,
        ),
        Text(
          formatScriptTimestamp(_position.inMilliseconds),
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: colors.textMuted,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        Expanded(
          child: Slider(
            value: value,
            max: maxValue,
            onChanged: (next) =>
                unawaited(_seekTo(Duration(milliseconds: next.round()))),
          ),
        ),
        Text(
          formatScriptTimestamp(durationMs),
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: colors.textMuted,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        IconButton(
          tooltip: l10n.scriptAutoScroll,
          onPressed: () => setState(() => _autoScroll = !_autoScroll),
          icon: Icon(
            _autoScroll
                ? Icons.vertical_align_center
                : Icons.vertical_align_center_outlined,
          ),
          color: _autoScroll ? colors.primary : colors.textFaint,
        ),
      ],
    );
  }

  Widget _buildFilterBar(BuildContext context, AppLocalizations l10n) {
    final colors = context.andillo;
    final filters = <(EpisodeScriptFilter, String)>[
      (EpisodeScriptFilter.all, l10n.scriptAllLines),
      (EpisodeScriptFilter.unknown, l10n.scriptUnknownOnly),
      (EpisodeScriptFilter.notMined, l10n.scriptNotMined),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
      child: Row(
        children: [
          Expanded(
            child: Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final (filter, label) in filters)
                  ChoiceChip(
                    label: Text(label),
                    selected: _filter == filter,
                    onSelected: (_) => setState(() => _filter = filter),
                  ),
              ],
            ),
          ),
          if (_annotating)
            Tooltip(
              message: l10n.scriptAnalyzing,
              child: SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: colors.primary,
                ),
              ),
            ),
          if (_filter != EpisodeScriptFilter.all && !_annotating)
            Text(
              '${_visibleLines.length}',
              style: Theme.of(context).textTheme.labelSmall
                  ?.copyWith(color: colors.textFaint),
            ),
        ],
      ),
    );
  }

  Widget _buildScript(
    BuildContext context,
    AppLocalizations l10n,
    AppPreferences? prefs,
  ) {
    if (_loadingLines) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_track == null || _lines.isEmpty) {
      return _NoSubtitlesState(l10n: l10n, onOpenPlayer: _openPlayer);
    }
    final visible = _visibleLines;
    if (visible.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AndilloSpacing.lg),
          child: Text(
            l10n.scriptEmptyFilter,
            textAlign: TextAlign.center,
            style: TextStyle(color: context.andillo.textMuted),
          ),
        ),
      );
    }
    final fontFamily = prefs?.subtitleFontFamily ?? 'NotoSansJP';
    final showFurigana = prefs?.showFurigana ?? true;
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
      itemCount: visible.length,
      itemBuilder: (context, index) {
        final line = visible[index];
        return _buildLineTile(
          context,
          l10n,
          line,
          fontFamily: fontFamily,
          showFurigana: showFurigana,
        );
      },
    );
  }

  Widget _buildLineTile(
    BuildContext context,
    AppLocalizations l10n,
    SubtitleLine line, {
    required String fontFamily,
    required bool showFurigana,
  }) {
    final colors = context.andillo;
    final theme = Theme.of(context);
    final active = line.index == _activeLineIndex;
    final annotation = _annotations[line.index];
    final unknown = unknownScriptTokens(annotation);
    final mined = scriptLineHasNote(annotation, _notedExpressions);
    final lineKey = _lineKeys.putIfAbsent(line.index, GlobalKey.new);
    final service = ref.read(dictionaryServiceProvider).value;
    final textStyle = theme.textTheme.bodyLarge?.copyWith(
      fontFamily: fontFamily,
      fontSize: 19,
      height: 1.65,
      color: active ? colors.primarySoft : colors.text,
    );

    return KeyedSubtree(
      key: ValueKey('script-line-${line.index}'),
      child: Container(
        key: lineKey,
        margin: const EdgeInsets.only(bottom: 2),
        decoration: BoxDecoration(
          color: active
              ? colors.primary.withValues(alpha: 0.13)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(AndilloRadii.md),
          border: Border(
            left: BorderSide(
              width: 3,
              color: active ? colors.primary : Colors.transparent,
            ),
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(AndilloRadii.md),
          onTap: () => unawaited(_seekToLine(line)),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 58,
                  child: TextButton(
                    key: ValueKey('script-timestamp-${line.index}'),
                    onPressed: () => unawaited(_seekToLine(line)),
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(54, 28),
                      alignment: Alignment.topLeft,
                    ),
                    child: Text(
                      formatScriptTimestamp(line.startMs),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: active ? colors.primary : colors.textFaint,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 3),
                    child: DictionaryHoverText(
                      text: line.text,
                      showFurigana: showFurigana,
                      requireShift: true,
                      style: textStyle,
                      onAddToDeck: (match) => _openComposer(match, line),
                    ),
                  ),
                ),
                if (active)
                  Container(
                    key: ValueKey('script-line-active-${line.index}'),
                    width: 3,
                    margin: const EdgeInsets.only(top: 5, bottom: 5),
                    decoration: BoxDecoration(
                      color: colors.primary,
                      borderRadius: BorderRadius.circular(AndilloRadii.pill),
                    ),
                  ),
                if (mined)
                  Tooltip(
                    message: l10n.scriptMined,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 7, left: 2),
                      child: Icon(
                        Icons.bookmark_added_outlined,
                        size: 15,
                        color: colors.secondary,
                      ),
                    ),
                  ),
                if (unknown.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 7, left: 2),
                    child: Text(
                      '${unknown.length}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.amber,
                      ),
                    ),
                  ),
                IconButton(
                  tooltip: l10n.scriptCopyLine,
                  onPressed: () => unawaited(_copyLine(line)),
                  icon: const Icon(Icons.copy_outlined, size: 17),
                  visualDensity: VisualDensity.compact,
                  constraints: const BoxConstraints(
                    minWidth: 30,
                    minHeight: 30,
                  ),
                  padding: EdgeInsets.zero,
                  color: colors.textFaint,
                ),
                IconButton(
                  tooltip: l10n.scriptMarkKnown,
                  onPressed: service == null || unknown.isEmpty
                      ? null
                      : () => unawaited(_markLineKnown(line)),
                  icon: const Icon(Icons.check_circle_outline, size: 17),
                  visualDensity: VisualDensity.compact,
                  constraints: const BoxConstraints(
                    minWidth: 30,
                    minHeight: 30,
                  ),
                  padding: EdgeInsets.zero,
                  color: colors.primary,
                ),
                IconButton(
                  tooltip: l10n.scriptMineWord,
                  onPressed: unknown.isEmpty
                      ? null
                      : () => _openComposer(unknown.first.match!, line),
                  icon: const Icon(Icons.add_card_outlined, size: 17),
                  visualDensity: VisualDensity.compact,
                  constraints: const BoxConstraints(
                    minWidth: 30,
                    minHeight: 30,
                  ),
                  padding: EdgeInsets.zero,
                  color: colors.secondary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PlayerPlaceholder extends StatelessWidget {
  const _PlayerPlaceholder({
    required this.icon,
    required this.label,
    required this.colors,
  });

  final IconData icon;
  final String label;
  final AndilloColors colors;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.black.withValues(alpha: 0.55),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: colors.textMuted, size: 34),
            const SizedBox(height: AndilloSpacing.sm),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: colors.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}

class _NoSubtitlesState extends StatelessWidget {
  const _NoSubtitlesState({required this.l10n, required this.onOpenPlayer});

  final AppLocalizations l10n;
  final VoidCallback onOpenPlayer;

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AndilloSpacing.lg),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.subtitles_off_outlined,
                size: 42,
                color: colors.textFaint,
              ),
              const SizedBox(height: AndilloSpacing.md),
              Text(
                l10n.scriptNoSubtitlesTitle,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: AndilloSpacing.sm),
              Text(
                l10n.scriptNoSubtitlesBody,
                textAlign: TextAlign.center,
                style: TextStyle(color: colors.textMuted, height: 1.5),
              ),
              const SizedBox(height: AndilloSpacing.lg),
              FilledButton.icon(
                onPressed: onOpenPlayer,
                icon: const Icon(Icons.play_circle_outline, size: 18),
                label: Text(l10n.scriptGenerateSubtitles),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
