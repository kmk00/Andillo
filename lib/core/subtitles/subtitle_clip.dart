import 'package:andillo/core/subtitles/models.dart';

/// Video-time range for a subtitle line after applying the user's subtitle
/// offset.
///
/// The player looks up the active line with `position + offset`, so the real
/// audio for a line at subtitle time `T` happens at video time `T - offset`.
/// Media clips must use the same correction or they start too late/early.
class SubtitleClipRange {
  const SubtitleClipRange({required this.startMs, required this.endMs});

  final int startMs;
  final int endMs;

  bool get isValid => endMs > startMs;
}

SubtitleClipRange subtitleClipRange(
  SubtitleLine line, {
  required int offsetMs,
}) {
  final start = line.startMs - offsetMs;
  final end = line.endMs - offsetMs;
  return SubtitleClipRange(
    startMs: start < 0 ? 0 : start,
    endMs: end < 0 ? 0 : end,
  );
}
