import 'dart:convert';

import 'package:andillo/core/database/app_database.dart';
import 'package:drift/drift.dart' show Value;
import 'package:fsrs/fsrs.dart' as fsrs;

enum SrsRating {
  again(1, 'Again'),
  hard(2, 'Hard'),
  good(3, 'Good'),
  easy(4, 'Easy');

  SrsRating(this.value, this.label);

  final int value;
  final String label;

  fsrs.Rating get fsrsRating => fsrs.Rating.fromValue(value);
}

class SrsOptions {
  const SrsOptions({
    this.newPerDay = 20,
    this.reviewsPerDay = 200,
    this.learningSteps = const [Duration(minutes: 1), Duration(minutes: 10)],
    this.relearningSteps = const [Duration(minutes: 10)],
    this.desiredRetention = 0.9,
    this.maximumIntervalDays = 36500,
    this.leechThreshold = 8,
    this.burySiblings = false,
    this.newOrder = 'source',
    this.fsrsParameters,
  });

  factory SrsOptions.fromRow(DeckOptionsRow row) {
    return SrsOptions(
      newPerDay: row.newPerDay,
      reviewsPerDay: row.reviewsPerDay,
      learningSteps: parseSteps(row.learningSteps),
      relearningSteps: parseSteps(row.relearningSteps),
      desiredRetention: row.desiredRetention,
      maximumIntervalDays: row.maximumIntervalDays,
      leechThreshold: row.leechThreshold,
      burySiblings: row.burySiblings,
      newOrder: row.newOrder,
      fsrsParameters: _parameters(row.fsrsParamsJson),
    );
  }

  final int newPerDay;
  final int reviewsPerDay;
  final List<Duration> learningSteps;
  final List<Duration> relearningSteps;
  final double desiredRetention;
  final int maximumIntervalDays;
  final int leechThreshold;
  final bool burySiblings;
  final String newOrder;
  final List<double>? fsrsParameters;

  static List<double>? _parameters(String? raw) {
    if (raw == null || raw.isEmpty) {
      return null;
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded
            .whereType<num>()
            .map((value) => value.toDouble())
            .toList();
      }
    } on FormatException {
      // Ignore malformed parameters and use the package defaults.
    }
    return null;
  }
}

class FsrsReview {
  const FsrsReview({
    required this.card,
    required this.stateBefore,
    required this.stateAfter,
    required this.dueBefore,
    required this.dueAfter,
    required this.interval,
    required this.scheduledDays,
    required this.elapsedDays,
    required this.lapses,
    required this.stepIndex,
    required this.stability,
    required this.difficulty,
  });

  final CardRow card;
  final String stateBefore;
  final String stateAfter;
  final int? dueBefore;
  final int dueAfter;
  final Duration interval;
  final int scheduledDays;
  final int elapsedDays;
  final int lapses;
  final int stepIndex;
  final double? stability;
  final double? difficulty;
}

class FsrsAdapter {
  const FsrsAdapter();

  fsrs.Scheduler _scheduler(SrsOptions options) {
    return fsrs.Scheduler(
      parameters: options.fsrsParameters ?? fsrs.defaultParameters,
      desiredRetention: options.desiredRetention,
      learningSteps: options.learningSteps,
      relearningSteps: options.relearningSteps,
      maximumInterval: options.maximumIntervalDays,
      enableFuzzing: false,
    );
  }

  FsrsReview review(
    CardRow card,
    SrsRating rating, {
    required DateTime now,
    required SrsOptions options,
    int? durationMs,
  }) {
    final scheduler = _scheduler(options);
    final before = _toFsrsCard(card, now);
    final result = scheduler.reviewCard(
      before,
      rating.fsrsRating,
      reviewDateTime: now.toUtc(),
      reviewDuration: durationMs,
    );
    final after = result.card;
    final dueAfter = after.due.millisecondsSinceEpoch;
    final stateAfter = _stateName(after.state);
    final scheduledDays = after.state == fsrs.State.review
        ? after.due.difference(now.toUtc()).inDays
        : 0;
    final elapsedDays = card.lastReviewAt == null
        ? 0
        : now
              .difference(
                DateTime.fromMillisecondsSinceEpoch(card.lastReviewAt!),
              )
              .inDays;
    final lapses =
        card.lapses +
        (rating == SrsRating.again &&
                (card.state == 'review' || card.state == 'relearning')
            ? 1
            : 0);
    final updated = card.copyWith(
      state: stateAfter,
      dueAt: Value(dueAfter),
      stability: Value(after.stability ?? card.stability),
      difficulty: Value(after.difficulty ?? card.difficulty),
      elapsedDays: elapsedDays,
      scheduledDays: scheduledDays,
      stepIndex: after.step ?? 0,
      reps: card.reps + 1,
      lapses: lapses,
      lastReviewAt: Value(now.millisecondsSinceEpoch),
      updatedAt: now.millisecondsSinceEpoch,
    );
    return FsrsReview(
      card: updated,
      stateBefore: card.state,
      stateAfter: stateAfter,
      dueBefore: card.dueAt,
      dueAfter: dueAfter,
      interval: after.due.difference(now.toUtc()),
      scheduledDays: scheduledDays,
      elapsedDays: elapsedDays,
      lapses: lapses,
      stepIndex: after.step ?? 0,
      stability: updated.stability,
      difficulty: updated.difficulty,
    );
  }

  Map<SrsRating, Duration> preview(
    CardRow card, {
    required DateTime now,
    required SrsOptions options,
  }) {
    final latest = card.lastReviewAt == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(card.lastReviewAt!);
    final previewCard = latest == null
        ? card
        : card.copyWith(lastReviewAt: Value(now.millisecondsSinceEpoch));
    return {
      for (final rating in SrsRating.values)
        rating: review(
          previewCard,
          rating,
          now: now,
          options: options,
        ).interval,
    };
  }

  fsrs.Card _toFsrsCard(CardRow card, DateTime now) {
    final state = switch (card.state) {
      'review' => fsrs.State.review,
      'relearning' => fsrs.State.relearning,
      _ => fsrs.State.learning,
    };
    final step = state == fsrs.State.review ? null : card.stepIndex;
    return fsrs.Card(
      cardId: card.createdAt,
      state: state,
      step: step,
      stability: card.stability,
      difficulty: card.difficulty,
      due: card.dueAt == null
          ? now.toUtc()
          : DateTime.fromMillisecondsSinceEpoch(card.dueAt!, isUtc: true),
      lastReview: card.lastReviewAt == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(
              card.lastReviewAt!,
              isUtc: true,
            ),
    );
  }

  static String _stateName(fsrs.State state) {
    return switch (state) {
      fsrs.State.learning => 'learning',
      fsrs.State.review => 'review',
      fsrs.State.relearning => 'relearning',
    };
  }
}

List<Duration> parseSteps(String raw) {
  final steps = <Duration>[];
  for (final part in raw.split(',')) {
    final parsed = _parseStep(part.trim());
    if (parsed != null) {
      steps.add(parsed);
    }
  }
  return steps;
}

Duration? _parseStep(String value) {
  if (value.isEmpty) {
    return null;
  }
  final match = RegExp(r'^(\d+(?:\.\d+)?)([smhd])$').firstMatch(value);
  if (match == null) {
    return null;
  }
  final amount = double.tryParse(match.group(1)!);
  if (amount == null) {
    return null;
  }
  return switch (match.group(2)) {
    's' => Duration(milliseconds: (amount * 1000).round()),
    'm' => Duration(minutes: amount.round()),
    'h' => Duration(hours: amount.round()),
    'd' => Duration(days: amount.round()),
    _ => null,
  };
}

String formatInterval(Duration interval) {
  if (interval.inSeconds < 60) {
    return '<1m';
  }
  if (interval.inMinutes < 60) {
    return '${interval.inMinutes}m';
  }
  if (interval.inHours < 24) {
    return '${interval.inHours}h';
  }
  final days = interval.inDays;
  if (days < 30) {
    return '${days}d';
  }
  final months = days / 30;
  if (months < 12) {
    return '${months.toStringAsFixed(1)}mo';
  }
  return '${(days / 365).toStringAsFixed(1)}y';
}
