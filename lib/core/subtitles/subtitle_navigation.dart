import 'package:andillo/core/subtitles/subtitle_timeline.dart';

/// Resolves subtitle-line navigation targets for the player.
///
/// Positions are expressed in subtitle time (video position + subtitle offset).
class SubtitleNavigation {
  const SubtitleNavigation(this.timeline);

  final SubtitleTimeline timeline;

  /// Start of the previous cue, or the current cue when the playhead is
  /// already more than [restartWindowMs] into it.
  int? previousStartMs(int positionMs, {int restartWindowMs = 1500}) {
    final lines = timeline.lines;
    if (lines.isEmpty) {
      return null;
    }
    final index = timeline.activeIndexAt(positionMs);
    if (index == null) {
      final next = _firstIndexAfter(positionMs);
      if (next <= 0) {
        return lines.first.startMs;
      }
      return lines[next - 1].startMs;
    }
    final active = lines[index];
    if (positionMs - active.startMs > restartWindowMs) {
      return active.startMs;
    }
    if (index == 0) {
      return active.startMs;
    }
    return lines[index - 1].startMs;
  }

  /// Start of the next cue, or `null` when there is no next cue.
  int? nextStartMs(int positionMs) {
    final lines = timeline.lines;
    if (lines.isEmpty) {
      return null;
    }
    final index = timeline.activeIndexAt(positionMs);
    if (index == null) {
      final next = _firstIndexAfter(positionMs);
      return next < lines.length ? lines[next].startMs : null;
    }
    if (index + 1 >= lines.length) {
      return null;
    }
    return lines[index + 1].startMs;
  }

  int _firstIndexAfter(int positionMs) {
    var low = 0;
    var high = timeline.lines.length;
    while (low < high) {
      final mid = low + ((high - low) >> 1);
      if (timeline.lines[mid].startMs > positionMs) {
        high = mid;
      } else {
        low = mid + 1;
      }
    }
    return low;
  }
}
