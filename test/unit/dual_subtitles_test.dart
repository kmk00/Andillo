import 'package:andillo/core/subtitles/dual_subtitles.dart';
import 'package:andillo/core/subtitles/models.dart';
import 'package:andillo/core/subtitles/subtitle_timeline.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  SubtitleLine line(int index, int startMs, int endMs, String text) {
    return SubtitleLine(
      index: index,
      startMs: startMs,
      endMs: endMs,
      text: text,
      rawText: text,
    );
  }

  final primary = SubtitleTimeline([
    line(0, 0, 2000, 'おはよう'),
    line(1, 2000, 4000, 'これはテストです。'),
  ]);
  final translation = SubtitleTimeline([
    line(0, 0, 2000, 'Good morning.'),
    line(1, 2000, 4000, 'This is a test.'),
  ]);

  test('returns both active lines and their translation text', () {
    final dual = DualSubtitleTimeline(
      primary: primary,
      translation: translation,
    );

    final active = dual.activeAt(1500);

    expect(active.primary?.text, 'おはよう');
    expect(active.translation?.text, 'Good morning.');
    expect(active.translationText, 'Good morning.');
    expect(active.isEmpty, isFalse);
  });

  test('applies independent offsets to each track', () {
    final dual = DualSubtitleTimeline(
      primary: primary,
      translation: translation,
      primaryOffsetMs: 250,
      translationOffsetMs: -250,
    );

    final active = dual.activeAt(2000);

    expect(active.primary?.text, 'これはテストです。');
    expect(active.translation?.text, 'Good morning.');
  });

  test('supports gaps on the translation track without breaking timing', () {
    final sparseTranslation = SubtitleTimeline([
      line(0, 0, 500, 'Good morning.'),
    ]);
    final dual = DualSubtitleTimeline(
      primary: primary,
      translation: sparseTranslation,
    );

    final active = dual.activeAt(1500);

    expect(active.primary?.text, 'おはよう');
    expect(active.translation, isNull);
    expect(active.translationText, isNull);
  });

  test('works without a translation track', () {
    final dual = DualSubtitleTimeline(primary: primary);

    final active = dual.activeAt(500);

    expect(dual.hasTranslation, isFalse);
    expect(active.primary?.text, 'おはよう');
    expect(active.translation, isNull);
    expect(active.isEmpty, isFalse);
  });

  test('returns an empty pair outside both timelines', () {
    final dual = DualSubtitleTimeline(
      primary: primary,
      translation: translation,
    );

    final active = dual.activeAt(9000);

    expect(active.primary, isNull);
    expect(active.translation, isNull);
    expect(active.isEmpty, isTrue);
  });
}
