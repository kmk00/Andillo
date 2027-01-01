import 'dart:async';

import 'package:andillo/core/media/player_video_config.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

/// A tiny playback facade used by the episode script view.
///
/// The script view only needs a position/seek source and a video surface. This
/// keeps `media_kit` out of widget tests: tests provide a fake implementation
/// instead of creating a native player.
abstract interface class ScriptPlayback {
  Duration get position;
  Duration get duration;
  bool get playing;
  bool get hasVideo;

  Stream<Duration> get positionStream;
  Stream<Duration> get durationStream;
  Stream<bool> get playingStream;
  Stream<bool> get hasVideoStream;
  Stream<String> get errorStream;

  /// Video surface painted by the mini player.
  Widget buildVideo();

  Future<void> open(String path, {Duration start});

  Future<void> playOrPause();

  Future<void> seek(Duration position);

  Future<void> dispose();
}

/// Optional capability for playback implementations that can switch the
/// selected audio stream.
abstract interface class AudioTrackSelectablePlayback {
  Future<void> selectAudioTrack(int audioTrackIndex);
}

/// Production [ScriptPlayback] backed by `media_kit`.
///
/// It deliberately disables embedded subtitles: the script view renders its
/// own subtitle lines from the library database.
class MediaKitScriptPlayback
    implements ScriptPlayback, AudioTrackSelectablePlayback {
  MediaKitScriptPlayback() {
    MediaKit.ensureInitialized();
    _player = Player();
    _videoController = createAppVideoController(_player);
    _hasVideo = true;
    _widthSubscription = _player.stream.width.listen((width) {
      final hasVideo = width != null && width > 0;
      if (hasVideo != _hasVideo) {
        _hasVideo = hasVideo;
        _hasVideoController.add(hasVideo);
      }
    });
    _tracksSubscription = _player.stream.tracks.listen((tracks) {
      _audioTracks = tracks.audio
          .where((track) => track.id != 'auto' && track.id != 'no')
          .toList(growable: false);
      final pending = _pendingAudioTrackIndex;
      if (pending != null && pending < _audioTracks.length) {
        _pendingAudioTrackIndex = null;
        unawaited(_player.setAudioTrack(_audioTracks[pending]));
      }
    });
  }

  late final Player _player;
  late final VideoController _videoController;
  final _hasVideoController = StreamController<bool>.broadcast();
  StreamSubscription<int?>? _widthSubscription;
  StreamSubscription<Tracks>? _tracksSubscription;
  List<AudioTrack> _audioTracks = const [];
  int? _pendingAudioTrackIndex;
  var _hasVideo = true;

  @override
  Duration get position => _player.state.position;

  @override
  Duration get duration => _player.state.duration;

  @override
  bool get playing => _player.state.playing;

  @override
  bool get hasVideo => _hasVideo;

  @override
  Stream<Duration> get positionStream => _player.stream.position;

  @override
  Stream<Duration> get durationStream => _player.stream.duration;

  @override
  Stream<bool> get playingStream => _player.stream.playing;

  @override
  Stream<bool> get hasVideoStream => _hasVideoController.stream;

  @override
  Stream<String> get errorStream => _player.stream.error;

  @override
  Widget buildVideo() {
    return Video(controller: _videoController, controls: null);
  }

  @override
  Future<void> open(String path, {Duration start = Duration.zero}) async {
    await configureAppVideoPlayer(_player);
    await _player.open(
      Media(Uri.file(path).toString(), start: start),
      play: false,
    );
    await _player.setSubtitleTrack(SubtitleTrack.no());
    final platform = _player.platform;
    if (platform is NativePlayer) {
      await platform.setProperty('sub-auto', 'no');
      await platform.setProperty('sub-visibility', 'no');
    }
  }

  @override
  Future<void> selectAudioTrack(int audioTrackIndex) async {
    if (audioTrackIndex < 0) {
      return;
    }
    var tracks = _audioTracks;
    if (tracks.isEmpty) {
      tracks = _player.state.tracks.audio
          .where((track) => track.id != 'auto' && track.id != 'no')
          .toList(growable: false);
    }
    if (tracks.isEmpty) {
      // Tracks often arrive after `open`; apply the choice once they do.
      _pendingAudioTrackIndex = audioTrackIndex;
      return;
    }
    if (audioTrackIndex >= tracks.length) {
      return;
    }
    _pendingAudioTrackIndex = null;
    await _player.setAudioTrack(tracks[audioTrackIndex]);
  }

  @override
  Future<void> playOrPause() => _player.playOrPause();

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  @override
  Future<void> dispose() async {
    await _widthSubscription?.cancel();
    await _tracksSubscription?.cancel();
    await _hasVideoController.close();
    await _player.dispose();
  }
}
