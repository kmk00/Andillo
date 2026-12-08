import 'dart:async';
import 'dart:math' as math;

import 'package:andillo/core/dictionary/models.dart';
import 'package:andillo/core/subtitles/subtitle_timeline.dart';

/// Annotates one subtitle line for the heatmap pass.
typedef LineAnnotator = Future<AnnotatedLine> Function(String text);

/// Dictionary knowledge for a single subtitle line.
class UnknownLineStats {
  const UnknownLineStats({
    required this.lineIndex,
    required this.startMs,
    required this.endMs,
    required this.text,
    required this.trackedWords,
    required this.unknownWords,
  });

  final int lineIndex;
  final int startMs;
  final int endMs;
  final String text;

  /// Dictionary-recognised words. Punctuation and other unmatched text is
  /// ignored so it does not skew the fraction.
  final int trackedWords;

  final int unknownWords;

  bool get hasData => trackedWords > 0;

  double? get unknownFraction => hasData ? unknownWords / trackedWords : null;

  bool get isIPlusOne => trackedWords > 0 && unknownWords == 1;
}

/// One clickable time slice of the unknown-word strip.
class UnknownHeatmapBucket {
  const UnknownHeatmapBucket({
    required this.startMs,
    required this.endMs,
    required this.trackedWords,
    required this.unknownWords,
  });

  final int startMs;
  final int endMs;
  final int trackedWords;
  final int unknownWords;

  bool get hasData => trackedWords > 0;

  double? get unknownFraction => hasData ? unknownWords / trackedWords : null;
}

/// Cached result of annotating a whole subtitle timeline.
class UnknownWordHeatmap {
  const UnknownWordHeatmap({
    required this.startMs,
    required this.endMs,
    required this.bucketMs,
    required this.lineStats,
    required this.buckets,
    required this.totalWords,
    required this.unknownWords,
  });

  final int startMs;
  final int endMs;
  final int bucketMs;

  /// Stats indexed by subtitle line position. Signs, empty lines and failed
  /// lookups are `null`, so callers can map back to [SubtitleTimeline.lines].
  final List<UnknownLineStats?> lineStats;

  final List<UnknownHeatmapBucket> buckets;
  final int totalWords;
  final int unknownWords;

  bool get hasData => totalWords > 0;

  double get unknownFraction => hasData ? unknownWords / totalWords : 0;

  UnknownLineStats? lineAt(int lineIndex) {
    if (lineIndex < 0 || lineIndex >= lineStats.length) {
      return null;
    }
    return lineStats[lineIndex];
  }
}

/// Builds the unknown-word heatmap off the frame path.
///
/// Every non-sign subtitle line is annotated once through [annotate]. The
/// dictionary service already caches annotations, and [UnknownWordHeatmapCache]
/// avoids repeating the whole pass for the same subtitle file.
Future<UnknownWordHeatmap> buildUnknownWordHeatmap({
  required SubtitleTimeline timeline,
  required LineAnnotator annotate,
  int durationMs = 0,
  int targetBuckets = 48,
  void Function(int completed, int total)? onProgress,
}) async {
  final lines = timeline.lines;
  final stats = List<UnknownLineStats?>.filled(lines.length, null);
  var totalWords = 0;
  var unknownWords = 0;
  var completed = 0;

  for (var index = 0; index < lines.length; index++) {
    final line = lines[index];
    if (line.isSign || line.text.trim().isEmpty) {
      completed++;
      onProgress?.call(completed, lines.length);
      continue;
    }

    final annotated = await annotate(line.text);
    var tracked = 0;
    var lineUnknown = 0;
    for (final token in annotated.tokens) {
      if (token.match == null || token.text.trim().isEmpty) {
        continue;
      }
      tracked++;
      if (!token.isKnown) {
        lineUnknown++;
      }
    }

    stats[index] = UnknownLineStats(
      lineIndex: index,
      startMs: line.startMs,
      endMs: line.endMs,
      text: line.text,
      trackedWords: tracked,
      unknownWords: lineUnknown,
    );
    totalWords += tracked;
    unknownWords += lineUnknown;
    completed++;
    onProgress?.call(completed, lines.length);
  }

  final lastLineEnd = lines.isEmpty ? 0 : lines.last.endMs;
  final endMs = math.max(1000, math.max(durationMs, lastLineEnd));
  const startMs = 0;
  final dataLineCount = stats
      .where((stat) => stat != null && stat.hasData)
      .length;
  final requestedBuckets = math.min(
    targetBuckets,
    math.max(1, dataLineCount * 4),
  );
  final bucketMs = math.max(
    1,
    ((endMs - startMs) / math.max(1, requestedBuckets)).ceil(),
  );
  final bucketCount = math.max(1, ((endMs - startMs) / bucketMs).ceil());
  final mutable = List<_MutableBucket>.generate(bucketCount, (index) {
    final start = startMs + index * bucketMs;
    return _MutableBucket(
      startMs: start,
      endMs: math.min(endMs, start + bucketMs),
    );
  });

  for (final stat in stats) {
    if (stat == null || !stat.hasData) {
      continue;
    }
    final firstBucket = ((stat.startMs - startMs) ~/ bucketMs).clamp(
      0,
      bucketCount - 1,
    );
    final lastBucket =
        (((stat.endMs - 1).clamp(startMs, endMs - 1) - startMs) ~/ bucketMs)
            .clamp(firstBucket, bucketCount - 1);
    for (var index = firstBucket; index <= lastBucket; index++) {
      mutable[index]
        ..trackedWords += stat.trackedWords
        ..unknownWords += stat.unknownWords;
    }
  }

  return UnknownWordHeatmap(
    startMs: startMs,
    endMs: endMs,
    bucketMs: bucketMs,
    lineStats: List.unmodifiable(stats),
    buckets: List.unmodifiable(
      mutable.map(
        (bucket) => UnknownHeatmapBucket(
          startMs: bucket.startMs,
          endMs: bucket.endMs,
          trackedWords: bucket.trackedWords,
          unknownWords: bucket.unknownWords,
        ),
      ),
    ),
    totalWords: totalWords,
    unknownWords: unknownWords,
  );
}

/// A nearby subtitle line that is close to the learner's i+1 level.
class IPlusOneSuggestion {
  const IPlusOneSuggestion({
    required this.lineIndex,
    required this.startMs,
    required this.endMs,
    required this.text,
    required this.trackedWords,
    required this.unknownWords,
  });

  final int lineIndex;
  final int startMs;
  final int endMs;
  final String text;
  final int trackedWords;
  final int unknownWords;

  bool get isIPlusOne => unknownWords == 1;

  double get unknownFraction =>
      trackedWords == 0 ? 0 : unknownWords / trackedWords;
}

/// Finds a nearby line with exactly one unknown word, or the easiest nearby
/// line with a small number of unknown words.
///
/// Forward lines are preferred because they are the next useful listening
/// target. A small backward window is only used when nothing better follows the
/// current position.
IPlusOneSuggestion? findIPlusOneSuggestion({
  required UnknownWordHeatmap heatmap,
  required SubtitleTimeline timeline,
  required int positionMs,
  int forwardWindow = 12,
  int backwardWindow = 6,
  int maxFallbackUnknown = 4,
}) {
  if (!heatmap.hasData || timeline.lines.isEmpty) {
    return null;
  }

  final active = timeline.activeIndexAt(positionMs);
  final reference = active ?? _firstIndexAtOrAfter(timeline, positionMs);
  final forwardStart = active == null ? reference : active + 1;
  final candidates = <UnknownLineStats>[];
  for (var index = forwardStart; index < timeline.lines.length; index++) {
    if (index > forwardStart + forwardWindow) {
      break;
    }
    final stat = heatmap.lineAt(index);
    if (stat != null && stat.hasData) {
      candidates.add(stat);
    }
  }
  if (active != null) {
    for (var index = active - 1; index >= 0; index--) {
      if (index < active - backwardWindow) {
        break;
      }
      final stat = heatmap.lineAt(index);
      if (stat != null && stat.hasData) {
        candidates.add(stat);
      }
    }
  }

  if (candidates.isEmpty) {
    return null;
  }

  UnknownLineStats? best;
  for (final candidate in candidates) {
    if (candidate.isIPlusOne) {
      best = candidate;
      break;
    }
  }

  if (best == null) {
    for (final candidate in candidates) {
      if (candidate.unknownWords < 1 ||
          candidate.unknownWords > maxFallbackUnknown) {
        continue;
      }
      if (best == null ||
          candidate.unknownWords < best.unknownWords ||
          (candidate.unknownWords == best.unknownWords &&
              (candidate.lineIndex - reference).abs() <
                  (best.lineIndex - reference).abs())) {
        best = candidate;
      }
    }
  }

  if (best == null) {
    return null;
  }

  return IPlusOneSuggestion(
    lineIndex: best.lineIndex,
    startMs: best.startMs,
    endMs: best.endMs,
    text: best.text,
    trackedWords: best.trackedWords,
    unknownWords: best.unknownWords,
  );
}

/// Per-player cache for completed heatmap passes.
class UnknownWordHeatmapCache {
  final _entries = <String, _HeatmapCacheEntry>{};

  int get length => _entries.length;

  bool contains(String key) => _entries.containsKey(key);

  Future<UnknownWordHeatmap> load({
    required String key,
    required Future<UnknownWordHeatmap> Function() compute,
  }) {
    final existing = _entries[key];
    if (existing != null) {
      return existing.future;
    }

    final future = compute();
    _entries[key] = _HeatmapCacheEntry(future);
    unawaited(
      future.then<void>(
        (_) {},
        onError: (Object error, StackTrace stackTrace) {
          if (identical(_entries[key]?.future, future)) {
            _entries.remove(key);
          }
        },
      ),
    );
    return future;
  }

  void clear() => _entries.clear();
}

class _HeatmapCacheEntry {
  const _HeatmapCacheEntry(this.future);

  final Future<UnknownWordHeatmap> future;
}

int _firstIndexAtOrAfter(SubtitleTimeline timeline, int positionMs) {
  var low = 0;
  var high = timeline.lines.length;
  while (low < high) {
    final mid = low + ((high - low) >> 1);
    if (timeline.lines[mid].startMs >= positionMs) {
      high = mid;
    } else {
      low = mid + 1;
    }
  }
  return low;
}

class _MutableBucket {
  _MutableBucket({required this.startMs, required this.endMs});

  final int startMs;
  final int endMs;
  int trackedWords = 0;
  int unknownWords = 0;
}
