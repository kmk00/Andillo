import 'dart:async';
import 'dart:io';

import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/theme/theme_extensions.dart';
import 'package:file_selector/file_selector.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:path/path.dart' as p;

class PlayerSpikeScreen extends StatefulWidget {
  const PlayerSpikeScreen({super.key});

  @override
  State<PlayerSpikeScreen> createState() => _PlayerSpikeScreenState();
}

class _PlayerSpikeScreenState extends State<PlayerSpikeScreen> {
  late final Player _player;
  late final VideoController _videoController;
  final _subscriptions = <StreamSubscription<dynamic>>[];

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

  List<AudioTrack> get _audioTracks => _tracks.audio
      .where((track) => track.id != 'auto' && track.id != 'no')
      .toList(growable: false);

  @override
  void initState() {
    super.initState();
    MediaKit.ensureInitialized();
    _player = Player();
    _videoController = VideoController(_player);
    _bindStreams();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final autoOpen = Platform.environment['ANDILLO_SPIKE_VIDEO'];
      if (autoOpen != null && autoOpen.isNotEmpty) {
        unawaited(_openPath(autoOpen));
      }
    });
  }

  void _bindStreams() {
    _subscriptions
      ..add(
        _player.stream.playing.listen((playing) {
          if (mounted) {
            setState(() => _playing = playing);
          }
        }),
      )
      ..add(
        _player.stream.position.listen((position) {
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
    await _player.seek(clamped);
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

  String _formatDuration(Duration value) {
    final hours = value.inHours;
    final minutes = value.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = value.inSeconds.remainder(60).toString().padLeft(2, '0');
    return hours > 0 ? '$hours:$minutes:$seconds' : '$minutes:$seconds';
  }

  @override
  void dispose() {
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

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.playerSpikeTitle),
        actions: [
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
              onSeek: (value) =>
                  _player.seek(Duration(milliseconds: value.round())),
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
