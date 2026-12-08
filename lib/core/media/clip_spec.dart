import 'dart:math' as math;

import 'package:andillo/core/media/media_probe.dart';

class ClipSpec {
  const ClipSpec({
    required this.sourcePath,
    required this.startMs,
    required this.endMs,
    this.audioTrack = 0,
    this.paddingMs = 150,
    this.videoHeight = 540,
    this.crf = 28,
    this.fade = true,
  });

  final String sourcePath;
  final int startMs;
  final int endMs;
  final int audioTrack;
  final int paddingMs;
  final int videoHeight;
  final int crf;
  final bool fade;

  ClipRange resolve(MediaInfo info) {
    final sourceDuration = math.max(0, info.durationMs);
    var start = math.max<int>(0, startMs - paddingMs);
    var end = math.min(sourceDuration, endMs + paddingMs);
    if (end <= start) {
      end = math.min(sourceDuration, start + 800);
    }
    if (end - start < 400) {
      end = math.min(sourceDuration, start + 400);
      start = math.max<int>(0, end - 400);
    }
    if (end - start > 30000) {
      end = start + 30000;
    }
    final duration = math.max<int>(0, end - start);
    final screenshot = start + math.min<int>(400, (duration * 0.25).round());
    return ClipRange(
      start: Duration(milliseconds: start),
      end: Duration(milliseconds: end),
      screenshot: Duration(milliseconds: screenshot),
    );
  }
}

class ClipRange {
  const ClipRange({
    required this.start,
    required this.end,
    required this.screenshot,
  });

  final Duration start;
  final Duration end;
  final Duration screenshot;

  Duration get duration => end - start;
  double get seconds => duration.inMicroseconds / 1000000;
  String get startLabel => label(start);
  String get durationLabel => label(duration);

  static String label(Duration value) {
    final seconds = value.inMilliseconds / 1000;
    return seconds.toStringAsFixed(3);
  }
}
