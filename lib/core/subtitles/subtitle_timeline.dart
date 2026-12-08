import 'package:andillo/core/subtitles/models.dart';

class SubtitleTimeline {
  SubtitleTimeline(List<SubtitleLine> inputLines)
    : lines = List.unmodifiable(
        List<SubtitleLine>.of(inputLines)..sort((a, b) {
          final start = a.startMs.compareTo(b.startMs);
          return start != 0 ? start : a.endMs.compareTo(b.endMs);
        }),
      );

  final List<SubtitleLine> lines;

  SubtitleLine? activeAt(int positionMs) {
    final index = activeIndexAt(positionMs);
    return index == null ? null : lines[index];
  }

  int? activeIndexAt(int positionMs) {
    if (lines.isEmpty) {
      return null;
    }

    var low = 0;
    var high = lines.length - 1;
    var candidate = -1;
    while (low <= high) {
      final mid = low + ((high - low) >> 1);
      if (lines[mid].startMs <= positionMs) {
        candidate = mid;
        low = mid + 1;
      } else {
        high = mid - 1;
      }
    }

    for (var index = candidate; index >= 0; index--) {
      final line = lines[index];
      if (line.endMs > positionMs) {
        return index;
      }
    }
    return null;
  }

  List<SubtitleLine> upcomingAt(int positionMs, {int count = 3}) {
    if (lines.isEmpty || count <= 0) {
      return const [];
    }

    final active = activeIndexAt(positionMs);
    final start = active == null ? _firstIndexAfter(positionMs) : active + 1;
    if (start >= lines.length) {
      return const [];
    }

    return List.unmodifiable(lines.skip(start).take(count));
  }

  int _firstIndexAfter(int positionMs) {
    var low = 0;
    var high = lines.length;
    while (low < high) {
      final mid = low + ((high - low) >> 1);
      if (lines[mid].startMs > positionMs) {
        high = mid;
      } else {
        low = mid + 1;
      }
    }
    return low;
  }
}
