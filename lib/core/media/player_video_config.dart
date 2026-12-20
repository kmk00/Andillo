import 'dart:io';

import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

/// Hardware-decoding codec whitelist safe for media_kit's bundled libmpv on
/// Linux.
///
/// mpv's default whitelist includes AV1. On Linux/NVIDIA the bundled libmpv
/// picks `vdpau-copy` for AV1, which leaves the mpv core thread spinning at
/// 100% CPU and freezes the Flutter UI (seen with 4K AV1 YouTube imports).
/// Software libdav1d decodes those files fine, so keep AV1 off the hardware
/// whitelist while retaining hardware decoding for HEVC/VP9/H.264.
const String linuxSafeHwdecCodecs =
    'h264,vc1,hevc,vp8,vp9,prores,prores_raw,ffv1,dpx';

/// Default `hwdec` mode for every app player.
///
/// `ANDILLO_SPIKE_HWDEC` can still override it for diagnostics.
String playerHwdecOption({String? override}) {
  final value = (override ?? Platform.environment['ANDILLO_SPIKE_HWDEC'])
      ?.trim();
  if (value != null && value.isNotEmpty) {
    return value;
  }
  return 'auto-safe';
}

/// Creates the app's video output with the safe hardware-decoding defaults.
VideoController createAppVideoController(Player player) {
  return VideoController(
    player,
    configuration: VideoControllerConfiguration(hwdec: playerHwdecOption()),
  );
}

/// Applies native mpv properties that must be set before opening media.
///
/// Call this before `Player.open` so the codec whitelist is in place when mpv
/// picks a decoder for the first file.
Future<void> configureAppVideoPlayer(Player player) async {
  final platform = player.platform;
  if (platform is NativePlayer && Platform.isLinux) {
    await platform.setProperty('hwdec-codecs', linuxSafeHwdecCodecs);
  }
}
