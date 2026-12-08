import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/srs/fsrs_adapter.dart';
import 'package:flutter_test/flutter_test.dart';

CardRow card({
  String state = 'new',
  int? dueAt,
  int? lastReviewAt,
  int lapses = 0,
  int step = 0,
  double? stability,
  double? difficulty,
}) {
  return CardRow(
    id: 'card',
    noteId: 'note',
    cardType: 'sentence_recognition',
    state: state,
    dueAt: dueAt,
    lastReviewAt: lastReviewAt,
    lapses: lapses,
    stepIndex: step,
    stability: stability,
    difficulty: difficulty,
    elapsedDays: 0,
    scheduledDays: 0,
    reps: 0,
    suspended: false,
    createdAt: 1,
    updatedAt: 1,
  );
}

void main() {
  const adapter = FsrsAdapter();
  const options = SrsOptions();
  final start = DateTime.utc(2026, 1, 1, 12);

  test('new card goes through learning and review', () {
    final first = adapter.review(
      card(),
      SrsRating.good,
      now: start,
      options: options,
    );
    expect(first.stateBefore, 'new');
    expect(first.stateAfter, 'learning');
    expect(first.stepIndex, 1);
    expect(first.interval, const Duration(minutes: 10));

    final second = adapter.review(
      first.card,
      SrsRating.good,
      now: start.add(const Duration(minutes: 10)),
      options: options,
    );
    expect(second.stateAfter, 'review');
    expect(second.interval.inDays, greaterThanOrEqualTo(1));

    final third = adapter.review(
      second.card,
      SrsRating.good,
      now: start.add(const Duration(days: 5)),
      options: options,
    );
    expect(third.stateAfter, 'review');
    expect(third.interval, greaterThanOrEqualTo(second.interval));
    expect(third.card.reps, 3);
  });

  test('again steps back to the first learning step', () {
    final first = adapter.review(
      card(),
      SrsRating.good,
      now: start,
      options: options,
    );
    final again = adapter.review(
      first.card,
      SrsRating.again,
      now: start.add(const Duration(minutes: 1)),
      options: options,
    );
    expect(again.stateAfter, 'learning');
    expect(again.stepIndex, 0);
    expect(again.interval, const Duration(minutes: 1));
  });

  test('review again enters relearning and increments lapses', () {
    final reviewed = card(
      state: 'review',
      dueAt: start.millisecondsSinceEpoch,
      lastReviewAt: start
          .subtract(const Duration(days: 10))
          .millisecondsSinceEpoch,
      stability: 4,
      difficulty: 5,
    );
    final again = adapter.review(
      reviewed,
      SrsRating.again,
      now: start,
      options: options,
    );
    expect(again.stateAfter, 'relearning');
    expect(again.lapses, 1);
    expect(again.interval, const Duration(minutes: 10));
  });

  test('preview intervals are ordered and formatted', () {
    final preview = adapter.preview(card(), now: start, options: options);
    expect(preview[SrsRating.again], const Duration(minutes: 1));
    expect(
      preview[SrsRating.good]!.inMinutes,
      greaterThan(preview[SrsRating.hard]!.inMinutes),
    );
    expect(
      preview[SrsRating.easy],
      greaterThanOrEqualTo(preview[SrsRating.good]!),
    );
    expect(formatInterval(const Duration(seconds: 30)), '<1m');
    expect(formatInterval(const Duration(minutes: 10)), '10m');
    expect(formatInterval(const Duration(days: 3)), '3d');
    expect(formatInterval(const Duration(days: 45)), '1.5mo');
  });

  test('parses learning steps', () {
    expect(parseSteps('1m,10m'), [
      const Duration(minutes: 1),
      const Duration(minutes: 10),
    ]);
    expect(parseSteps('30s,2h,1d'), [
      const Duration(seconds: 30),
      const Duration(hours: 2),
      const Duration(days: 1),
    ]);
    expect(parseSteps('bogus'), isEmpty);
  });
}
