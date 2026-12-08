import 'dart:math' as math;

import 'package:andillo/core/subtitles/models.dart';

/// A closed playback window used by shadowing / line-loop mode.
///
/// Positions are expressed in video time (the subtitle offset is already
/// removed), so the window can be compared directly with the player position.
class LineLoop {
  const LineLoop({required this.startMs, required this.endMs, this.lineIndex});

  /// Builds a loop from the active [line], or from the current position with a
  /// short fallback window when no line is active.
  factory LineLoop.fromLine(
    SubtitleLine? line, {
    required int positionMs,
    int offsetMs = 0,
    int fallbackWindowMs = LineLoop.fallbackWindowMs,
  }) {
    if (line != null) {
      final start = line.startMs - offsetMs;
      final end = line.endMs - offsetMs;
      if (end > 0 && end > start) {
        return LineLoop(
          startMs: math.max(0, start),
          endMs: end,
          lineIndex: line.index,
        );
      }
    }
    final start = math.max(0, positionMs);
    return LineLoop(
      startMs: start,
      endMs: start + math.max(1, fallbackWindowMs),
    );
  }

  /// Short window used when there is no active subtitle line.
  static const fallbackWindowMs = 4000;

  final int startMs;
  final int endMs;

  /// Index of the subtitle line this loop was built from, or `null` for the
  /// fallback window.
  final int? lineIndex;

  int get durationMs => endMs - startMs;

  bool contains(int positionMs) => positionMs >= startMs && positionMs < endMs;

  /// Whether playback has reached (or passed) the loop end and should wrap.
  bool isFinishedAt(int positionMs) => positionMs >= endMs;
}
