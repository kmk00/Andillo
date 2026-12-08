import 'package:andillo/core/dictionary/models.dart';
import 'package:andillo/core/playback/unknown_word_heatmap.dart';
import 'package:andillo/core/subtitles/models.dart';
import 'package:andillo/core/subtitles/subtitle_timeline.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Each entry describes dictionary-recognised tokens on a line:
  // true = known word, false = unknown word, null = unmatched text.
  final knowledge = <String, List<bool?>>{
    'a': [true, false],
    'b': [true, null],
    'c': [false, false, false],
    'known': [true, true],
    'easy': [true, false],
    'two': [false, false],
    'three': [false, false, false],
    'four': [false, false, false, false],
    'five': List<bool?>.filled(5, false),
    'unmatched': [null, null],
  };

  Future<AnnotatedLine> annotate(String text) async {
    final flags = knowledge[text] ?? const <bool?>[];
    final tokens = <AnnotatedToken>[];
    for (var index = 0; index < flags.length; index++) {
      final flag = flags[index];
      tokens.add(
        AnnotatedToken(
          text: '語$index',
          start: index,
          end: index + 1,
          match: flag == null
              ? null
              : DictionaryMatch(
                  surface: '語$index',
                  matchedForm: '語$index',
                  start: index,
                  end: index + 1,
                  entries: const [],
                  reasons: const [],
                  isKnown: flag,
                ),
        ),
      );
    }
    return AnnotatedLine(text: text, tokens: tokens);
  }

  SubtitleLine line(
    int index,
    String text, {
    int? startMs,
    int? endMs,
    bool isSign = false,
  }) {
    final start = startMs ?? index * 1000;
    return SubtitleLine(
      index: index,
      startMs: start,
      endMs: endMs ?? start + 1000,
      text: text,
      rawText: text,
      isSign: isSign,
    );
  }

  SubtitleTimeline timelineOf(List<SubtitleLine> lines) =>
      SubtitleTimeline(lines);

  group('buildUnknownWordHeatmap', () {
    test(
      'counts known and unknown dictionary words per line and bucket',
      () async {
        final timeline = timelineOf([line(0, 'a'), line(1, 'b'), line(2, 'c')]);

        final heatmap = await buildUnknownWordHeatmap(
          timeline: timeline,
          annotate: annotate,
          durationMs: 3000,
          targetBuckets: 3,
        );

        expect(heatmap.hasData, isTrue);
        expect(heatmap.totalWords, 6);
        expect(heatmap.unknownWords, 4);
        expect(heatmap.lineAt(0)!.trackedWords, 2);
        expect(heatmap.lineAt(0)!.unknownWords, 1);
        expect(heatmap.lineAt(1)!.unknownFraction, 0);
        expect(heatmap.lineAt(2)!.unknownFraction, 1);
        expect(heatmap.buckets, hasLength(3));
        expect(heatmap.buckets[0].trackedWords, 2);
        expect(heatmap.buckets[0].unknownWords, 1);
        expect(heatmap.buckets[1].trackedWords, 1);
        expect(heatmap.buckets[1].unknownWords, 0);
        expect(heatmap.buckets[2].trackedWords, 3);
        expect(heatmap.buckets[2].unknownWords, 3);
      },
    );

    test('ignores signs, empty lines and unmatched text', () async {
      final timeline = timelineOf([
        line(0, 'sign', isSign: true),
        line(1, '   '),
        line(2, 'unmatched'),
      ]);

      final heatmap = await buildUnknownWordHeatmap(
        timeline: timeline,
        annotate: annotate,
        durationMs: 3000,
      );

      expect(heatmap.hasData, isFalse);
      expect(heatmap.totalWords, 0);
      expect(heatmap.lineAt(0), isNull);
      expect(heatmap.lineAt(1), isNull);
      expect(heatmap.lineAt(2)!.trackedWords, 0);
    });

    test(
      'reports progress and extends the range to the media duration',
      () async {
        var completed = 0;
        final heatmap = await buildUnknownWordHeatmap(
          timeline: timelineOf([line(0, 'a')]),
          annotate: annotate,
          durationMs: 60000,
          targetBuckets: 3,
          onProgress: (done, total) {
            expect(done, lessThanOrEqualTo(total));
            completed = done;
          },
        );

        expect(completed, 1);
        expect(heatmap.endMs, 60000);
        expect(heatmap.buckets, hasLength(3));
      },
    );
  });

  group('findIPlusOneSuggestion', () {
    test(
      'prefers the nearest forward line with exactly one unknown word',
      () async {
        final timeline = timelineOf([
          line(0, 'a'),
          line(1, 'b'),
          line(2, 'easy'),
          line(3, 'two'),
        ]);
        final heatmap = await buildUnknownWordHeatmap(
          timeline: timeline,
          annotate: annotate,
          durationMs: 4000,
        );

        final suggestion = findIPlusOneSuggestion(
          heatmap: heatmap,
          timeline: timeline,
          positionMs: 500,
        );

        expect(suggestion, isNotNull);
        expect(suggestion!.lineIndex, 2);
        expect(suggestion.isIPlusOne, isTrue);
        expect(suggestion.unknownWords, 1);
        expect(suggestion.text, 'easy');
      },
    );

    test('falls back to the easiest nearby low-unknown line', () async {
      final timeline = timelineOf([
        line(0, 'a'),
        line(1, 'known'),
        line(2, 'three'),
        line(3, 'two'),
      ]);
      final heatmap = await buildUnknownWordHeatmap(
        timeline: timeline,
        annotate: annotate,
        durationMs: 4000,
      );

      final suggestion = findIPlusOneSuggestion(
        heatmap: heatmap,
        timeline: timeline,
        positionMs: 500,
      );

      expect(suggestion, isNotNull);
      expect(suggestion!.lineIndex, 3);
      expect(suggestion.isIPlusOne, isFalse);
      expect(suggestion.unknownWords, 2);
    });

    test('does not suggest lines above the fallback difficulty', () async {
      final timeline = timelineOf([
        line(0, 'a'),
        line(1, 'known'),
        line(2, 'five'),
      ]);
      final heatmap = await buildUnknownWordHeatmap(
        timeline: timeline,
        annotate: annotate,
        durationMs: 3000,
      );

      expect(
        findIPlusOneSuggestion(
          heatmap: heatmap,
          timeline: timeline,
          positionMs: 500,
        ),
        isNull,
      );
    });

    test('uses an exact i+1 line behind the current position when forward lines are known', () async {
      final timeline = timelineOf([
        line(0, 'known'),
        line(1, 'known'),
        line(2, 'easy'),
        line(3, 'known'),
        line(4, 'known'),
      ]);
      final heatmap = await buildUnknownWordHeatmap(
        timeline: timeline,
        annotate: annotate,
        durationMs: 5000,
      );

      final suggestion = findIPlusOneSuggestion(
        heatmap: heatmap,
        timeline: timeline,
        positionMs: 3500,
        forwardWindow: 2,
        backwardWindow: 3,
      );

      expect(suggestion, isNotNull);
      expect(suggestion!.lineIndex, 2);
      expect(suggestion.isIPlusOne, isTrue);
    });

    test('returns null without dictionary data', () async {
      final timeline = timelineOf([line(0, 'unmatched'), line(1, 'unmatched')]);
      final heatmap = await buildUnknownWordHeatmap(
        timeline: timeline,
        annotate: annotate,
        durationMs: 2000,
      );

      expect(
        findIPlusOneSuggestion(
          heatmap: heatmap,
          timeline: timeline,
          positionMs: 0,
        ),
        isNull,
      );
    });
  });

  group('UnknownWordHeatmapCache', () {
    const emptyHeatmap = UnknownWordHeatmap(
      startMs: 0,
      endMs: 1000,
      bucketMs: 1000,
      lineStats: [],
      buckets: [],
      totalWords: 0,
      unknownWords: 0,
    );

    test('reuses the same future for a cached key', () async {
      final cache = UnknownWordHeatmapCache();
      var calls = 0;
      Future<UnknownWordHeatmap> compute() async {
        calls++;
        return emptyHeatmap;
      }

      final first = cache.load(key: 'episode.srt', compute: compute);
      final second = cache.load(key: 'episode.srt', compute: compute);

      expect(identical(first, second), isTrue);
      expect(await first, same(emptyHeatmap));
      expect(calls, 1);
      expect(cache.length, 1);
    });

    test('drops failed entries so they can be retried', () async {
      final cache = UnknownWordHeatmapCache();
      final failed = cache.load(
        key: 'broken.srt',
        compute: () =>
            Future<UnknownWordHeatmap>.error(StateError('annotation failed')),
      );

      await expectLater(failed, throwsStateError);
      await Future<void>.delayed(Duration.zero);

      expect(cache.contains('broken.srt'), isFalse);
    });
  });
}
