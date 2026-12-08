import 'dart:convert';

import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/dictionary/models.dart';
import 'package:andillo/core/media/media_models.dart';
import 'package:andillo/core/media/media_repository.dart';
import 'package:andillo/core/settings/settings_repository.dart';
import 'package:andillo/core/srs/fsrs_adapter.dart';
import 'package:andillo/features/mining/domain/mining_models.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

final Provider<ReviewRepository> reviewRepositoryProvider =
    Provider<ReviewRepository>(
      (ref) => ReviewRepository(
        ref.watch(appDatabaseProvider),
        ref.watch(mediaRepositoryProvider),
      ),
    );

final FutureProvider<ReviewStats> reviewStatsProvider =
    FutureProvider.autoDispose<ReviewStats>(
      (ref) => ref.watch(reviewRepositoryProvider).getStats(),
    );

DateTime dayStart(DateTime now, {int cutoverHour = 4}) {
  final local = now.toLocal();
  var start = DateTime(local.year, local.month, local.day, cutoverHour);
  if (local.isBefore(start)) {
    start = start.subtract(const Duration(days: 1));
  }
  return start;
}

class ReviewItem {
  const ReviewItem({
    required this.card,
    required this.note,
    required this.tags,
    required this.media,
    required this.definitions,
  });

  final CardRow card;
  final NoteRow note;
  final List<String> tags;
  final Map<String, MediaAsset> media;
  final List<MiningDefinition> definitions;
}

class ReviewQueue {
  const ReviewQueue({
    required this.items,
    required this.options,
    required this.newAvailable,
    required this.dueAvailable,
  });

  final List<ReviewItem> items;
  final SrsOptions options;
  final int newAvailable;
  final int dueAvailable;
}

class BuriedSibling {
  const BuriedSibling({
    required this.cardId,
    required this.previousBuriedUntil,
  });

  final String cardId;
  final int? previousBuriedUntil;
}

class ReviewAnswer {
  const ReviewAnswer({
    required this.reviewId,
    required this.previousCard,
    required this.card,
    required this.interval,
    required this.buriedSiblings,
  });

  final String reviewId;
  final CardRow previousCard;
  final CardRow card;
  final Duration interval;
  final List<BuriedSibling> buriedSiblings;
}

class ReviewStats {
  const ReviewStats({
    required this.cardsTotal,
    required this.newCards,
    required this.dueNow,
    required this.reviewsToday,
    required this.retention,
    required this.averageDurationMs,
    required this.forecast,
    required this.heatmap,
  });

  final int cardsTotal;
  final int newCards;
  final int dueNow;
  final int reviewsToday;
  final double retention;
  final int averageDurationMs;
  final Map<DateTime, int> forecast;
  final Map<DateTime, int> heatmap;
}

class ReviewRepository {
  ReviewRepository(
    this._db,
    this._mediaRepository, {
    this.adapter = const FsrsAdapter(),
    Uuid? uuid,
  }) : _uuid = uuid ?? const Uuid();

  final AppDatabase _db;
  final MediaRepository _mediaRepository;
  final FsrsAdapter adapter;
  final Uuid _uuid;
  final _glossaryCache = <String, String?>{};

  Future<SrsOptions> optionsForDeck(String? deckId) async {
    DeckOptionsRow? options;
    if (deckId != null) {
      final deck = await (_db.select(
        _db.decks,
      )..where((table) => table.id.equals(deckId))).getSingleOrNull();
      if (deck != null) {
        options = await (_db.select(
          _db.deckOptions,
        )..where((table) => table.id.equals(deck.optionsId))).getSingleOrNull();
      }
    }
    options ??= await _db.select(_db.deckOptions).getSingleOrNull();
    return options == null ? const SrsOptions() : SrsOptions.fromRow(options);
  }

  Future<ReviewQueue> buildQueue({
    String? deckId,
    DateTime? now,
    bool studyAhead = false,
  }) async {
    final current = now ?? DateTime.now();
    final options = await optionsForDeck(deckId);
    final start = dayStart(current).millisecondsSinceEpoch;
    final introduced = await _countReviews(
      stateNew: true,
      since: start,
      deckId: deckId,
    );
    final reviewed = await _countReviews(
      stateNew: false,
      since: start,
      deckId: deckId,
    );
    final newLimit = studyAhead
        ? 10000
        : (options.newPerDay - introduced).clamp(0, 10000);
    final reviewLimit = studyAhead
        ? 10000
        : (options.reviewsPerDay - reviewed).clamp(0, 10000);
    final nowMs = current.millisecondsSinceEpoch;

    final dueIds = await _cardIds(
      deckId: deckId,
      sql: '''
c.suspended = 0
AND c.state != 'new'
AND c.due_at IS NOT NULL
AND c.due_at <= ?
AND (c.buried_until IS NULL OR c.buried_until <= ?)
''',
      variables: [Variable.withInt(nowMs), Variable.withInt(nowMs)],
      orderBy: 'c.due_at ASC',
      limit: reviewLimit,
    );
    final newOrder = switch (options.newOrder) {
      'random' => 'RANDOM()',
      'created' => 'n.created_at DESC',
      _ => 'COALESCE(n.source_timestamp_ms, n.created_at) ASC',
    };
    final newIds = await _cardIds(
      deckId: deckId,
      sql:
          "c.suspended = 0 AND c.state = 'new' "
          'AND (c.buried_until IS NULL OR c.buried_until <= ?)',
      variables: [Variable.withInt(nowMs)],
      orderBy: newOrder,
      limit: newLimit,
    );

    final items = <ReviewItem>[];
    for (final id in [...dueIds, ...newIds]) {
      final item = await getItem(id);
      if (item != null) {
        items.add(item);
      }
    }
    return ReviewQueue(
      items: items,
      options: options,
      newAvailable: newIds.length,
      dueAvailable: dueIds.length,
    );
  }

  Future<List<ReviewItem>> browseCards({
    String? deckId,
    int limit = 500,
  }) async {
    final ids = await _cardIds(
      deckId: deckId,
      sql: '1 = 1',
      variables: <Variable<Object>>[],
      orderBy:
          'COALESCE(n.source_timestamp_ms, n.created_at) ASC, c.created_at ASC',
      limit: limit,
    );
    final items = <ReviewItem>[];
    for (final id in ids) {
      final item = await getItem(id);
      if (item != null) {
        items.add(item);
      }
    }
    return items;
  }

  Future<List<String>> _cardIds({
    required String? deckId,
    required String sql,
    required List<Variable<Object>> variables,
    required String orderBy,
    required int limit,
  }) async {
    var deckFilter = '';
    final allVariables = <Variable<Object>>[...variables];
    if (deckId != null) {
      final deck = await (_db.select(
        _db.decks,
      )..where((table) => table.id.equals(deckId))).getSingleOrNull();
      if (deck != null) {
        deckFilter = 'AND (n.deck_id = ? OR d.path LIKE ?)';
        allVariables
          ..add(Variable.withString(deckId))
          ..add(Variable.withString('${deck.path}::%'));
      }
    }
    allVariables.add(Variable.withInt(limit));
    final rows = await _db.customSelect('''
SELECT c.id
FROM cards c
JOIN notes n ON n.id = c.note_id
JOIN decks d ON d.id = n.deck_id
WHERE $sql
$deckFilter
ORDER BY $orderBy
LIMIT ?
''', variables: allVariables).get();
    return rows.map((row) => row.read<String>('id')).toList(growable: false);
  }

  Future<int> _countReviews({
    required bool stateNew,
    required int since,
    required String? deckId,
  }) async {
    var deckFilter = '';
    final variables = <Variable<Object>>[
      Variable.withInt(since),
      Variable.withString(stateNew ? 'new' : 'not_new'),
    ];
    if (deckId != null) {
      final deck = await (_db.select(
        _db.decks,
      )..where((table) => table.id.equals(deckId))).getSingleOrNull();
      if (deck != null) {
        deckFilter = 'AND (n.deck_id = ? OR d.path LIKE ?)';
        variables
          ..add(Variable.withString(deckId))
          ..add(Variable.withString('${deck.path}::%'));
      }
    }
    final row = await _db
        .customSelect(
          '''
SELECT COUNT(*) AS count
FROM reviews r
JOIN cards c ON c.id = r.card_id
JOIN notes n ON n.id = c.note_id
JOIN decks d ON d.id = n.deck_id
WHERE r.reviewed_at >= ?
  AND (
    (? = 'new' AND r.state_before = 'new')
    OR (? = 'not_new' AND r.state_before != 'new')
  )
$deckFilter
''',
          variables: [
            variables[0],
            variables[1],
            variables[1],
            ...variables.skip(2),
          ],
        )
        .getSingle();
    return row.read<int>('count');
  }

  Future<ReviewItem?> getItem(String cardId) async {
    final card = await (_db.select(
      _db.cards,
    )..where((table) => table.id.equals(cardId))).getSingleOrNull();
    if (card == null) {
      return null;
    }
    final note = await (_db.select(
      _db.notes,
    )..where((table) => table.id.equals(card.noteId))).getSingleOrNull();
    if (note == null) {
      return null;
    }
    final tagRows = await _db
        .customSelect(
          'SELECT t.name FROM tags t JOIN note_tags nt ON nt.tag_id = t.id '
          'WHERE nt.note_id = ? ORDER BY t.name',
          variables: [Variable.withString(note.id)],
        )
        .get();
    final media = await _mediaRepository.mediaForNote(note.id);
    final definitions = await _definitionsForNote(note);
    return ReviewItem(
      card: card,
      note: note,
      tags: tagRows.map((row) => row.read<String>('name')).toList(),
      media: media,
      definitions: definitions,
    );
  }

  Future<List<MiningDefinition>> _definitionsForNote(NoteRow note) async {
    final parsed = miningDefinitionsFromJson(note.definitionJson);
    if (parsed.isEmpty) {
      return const [];
    }
    final enriched = <MiningDefinition>[];
    for (final definition in parsed) {
      if (definition.nodes.isNotEmpty) {
        enriched.add(definition);
        continue;
      }
      final raw =
          definition.glossaryJson ??
          await _glossaryJsonFor(
            source: definition.source,
            expression: definition.expression,
          );
      if (raw == null || raw.isEmpty) {
        enriched.add(definition);
        continue;
      }
      enriched.add(definition.withNodes(parseGlossaryJson(raw)));
    }
    return enriched;
  }

  Future<String?> _glossaryJsonFor({
    required String source,
    required String expression,
  }) async {
    final key = '$source\u0000$expression';
    if (_glossaryCache.containsKey(key)) {
      return _glossaryCache[key];
    }
    final namePrefix = source.split(' [').first.trim();
    final row = await _db
        .customSelect(
          '''
SELECT t.glossary_json AS glossary_json
FROM dict_terms t
JOIN dictionary_sources s ON s.id = t.source_id
WHERE (s.name = ? OR s.name LIKE ?) AND t.expression = ?
ORDER BY t.score DESC
LIMIT 1
''',
          variables: [
            Variable.withString(source),
            Variable.withString('$namePrefix%'),
            Variable.withString(expression),
          ],
        )
        .getSingleOrNull();
    final raw = row?.read<String>('glossary_json');
    _glossaryCache[key] = raw;
    return raw;
  }

  Future<ReviewAnswer> answer(
    ReviewItem item,
    SrsRating rating, {
    DateTime? now,
    int? durationMs,
  }) async {
    final current = now ?? DateTime.now();
    final options = await optionsForDeck(item.note.deckId);
    final result = adapter.review(
      item.card,
      rating,
      now: current,
      options: options,
      durationMs: durationMs,
    );
    final reviewId = _uuid.v4();
    final buried = <BuriedSibling>[];
    await _db.transaction(() async {
      await (_db.update(
        _db.cards,
      )..where((table) => table.id.equals(item.card.id))).write(
        CardsCompanion(
          state: Value(result.card.state),
          dueAt: Value(result.card.dueAt),
          stability: Value(result.card.stability),
          difficulty: Value(result.card.difficulty),
          elapsedDays: Value(result.card.elapsedDays),
          scheduledDays: Value(result.card.scheduledDays),
          stepIndex: Value(result.card.stepIndex),
          reps: Value(result.card.reps),
          lapses: Value(result.card.lapses),
          lastReviewAt: Value(result.card.lastReviewAt),
          updatedAt: Value(result.card.updatedAt),
        ),
      );
      await _db
          .into(_db.reviews)
          .insert(
            ReviewsCompanion.insert(
              id: reviewId,
              cardId: item.card.id,
              rating: rating.value,
              stateBefore: result.stateBefore,
              stateAfter: result.stateAfter,
              dueBefore: Value(result.dueBefore),
              dueAfter: result.dueAfter,
              reviewedAt: current.millisecondsSinceEpoch,
              durationMs: Value(durationMs),
              scheduledDays: Value(result.scheduledDays),
              elapsedDays: Value(result.elapsedDays),
              stability: Value(result.stability),
              difficulty: Value(result.difficulty),
              fsrsJson: Value(
                jsonEncode({
                  'state': result.stateAfter,
                  'step': result.stepIndex,
                  'stability': result.stability,
                  'difficulty': result.difficulty,
                }),
              ),
            ),
          );
      if (options.burySiblings) {
        final siblings =
            await (_db.select(_db.cards)..where(
                  (table) =>
                      table.noteId.equals(item.note.id) &
                      table.id.equals(item.card.id).not(),
                ))
                .get();
        final until = current
            .add(const Duration(days: 1))
            .millisecondsSinceEpoch;
        for (final sibling in siblings) {
          buried.add(
            BuriedSibling(
              cardId: sibling.id,
              previousBuriedUntil: sibling.buriedUntil,
            ),
          );
          await (_db.update(_db.cards)
                ..where((table) => table.id.equals(sibling.id)))
              .write(CardsCompanion(buriedUntil: Value(until)));
        }
      }
    });
    return ReviewAnswer(
      reviewId: reviewId,
      previousCard: item.card,
      card: result.card,
      interval: result.interval,
      buriedSiblings: buried,
    );
  }

  Future<void> undo(ReviewAnswer answer) async {
    await _db.transaction(() async {
      await (_db.delete(
        _db.reviews,
      )..where((table) => table.id.equals(answer.reviewId))).go();
      final card = answer.previousCard;
      await (_db.update(
        _db.cards,
      )..where((table) => table.id.equals(card.id))).write(
        CardsCompanion(
          state: Value(card.state),
          dueAt: Value(card.dueAt),
          stability: Value(card.stability),
          difficulty: Value(card.difficulty),
          elapsedDays: Value(card.elapsedDays),
          scheduledDays: Value(card.scheduledDays),
          stepIndex: Value(card.stepIndex),
          reps: Value(card.reps),
          lapses: Value(card.lapses),
          lastReviewAt: Value(card.lastReviewAt),
          suspended: Value(card.suspended),
          buriedUntil: Value(card.buriedUntil),
          updatedAt: Value(card.updatedAt),
        ),
      );
      for (final sibling in answer.buriedSiblings) {
        await (_db.update(
          _db.cards,
        )..where((table) => table.id.equals(sibling.cardId))).write(
          CardsCompanion(buriedUntil: Value(sibling.previousBuriedUntil)),
        );
      }
    });
  }

  Future<void> suspend(String cardId, {required bool suspended}) async {
    await (_db.update(
      _db.cards,
    )..where((table) => table.id.equals(cardId))).write(
      CardsCompanion(
        suspended: Value(suspended),
        updatedAt: Value(DateTime.now().millisecondsSinceEpoch),
      ),
    );
  }

  Future<void> bury(String cardId, {DateTime? until}) async {
    final target = until ?? DateTime.now().add(const Duration(days: 1));
    await (_db.update(
      _db.cards,
    )..where((table) => table.id.equals(cardId))).write(
      CardsCompanion(
        buriedUntil: Value(target.millisecondsSinceEpoch),
        updatedAt: Value(DateTime.now().millisecondsSinceEpoch),
      ),
    );
  }

  Future<void> reset(String cardId) async {
    await (_db.update(
      _db.cards,
    )..where((table) => table.id.equals(cardId))).write(
      CardsCompanion(
        state: const Value('new'),
        dueAt: const Value(null),
        stability: const Value(null),
        difficulty: const Value(null),
        elapsedDays: const Value(0),
        scheduledDays: const Value(0),
        stepIndex: const Value(0),
        reps: const Value(0),
        lapses: const Value(0),
        lastReviewAt: const Value(null),
        buriedUntil: const Value(null),
        updatedAt: Value(DateTime.now().millisecondsSinceEpoch),
      ),
    );
  }

  Future<void> setDue(String cardId, DateTime due) async {
    await (_db.update(
      _db.cards,
    )..where((table) => table.id.equals(cardId))).write(
      CardsCompanion(
        dueAt: Value(due.millisecondsSinceEpoch),
        state: const Value('review'),
        updatedAt: Value(DateTime.now().millisecondsSinceEpoch),
      ),
    );
  }

  Future<Map<SrsRating, Duration>> previewIntervals(
    ReviewItem item, {
    DateTime? now,
  }) async {
    final options = await optionsForDeck(item.note.deckId);
    return adapter.preview(
      item.card,
      now: now ?? DateTime.now(),
      options: options,
    );
  }

  Future<void> saveOptions(String deckId, SrsOptions options) async {
    final deck = await (_db.select(
      _db.decks,
    )..where((table) => table.id.equals(deckId))).getSingleOrNull();
    if (deck == null) {
      return;
    }
    await (_db.update(
      _db.deckOptions,
    )..where((table) => table.id.equals(deck.optionsId))).write(
      DeckOptionsCompanion(
        newPerDay: Value(options.newPerDay),
        reviewsPerDay: Value(options.reviewsPerDay),
        learningSteps: Value(_serializeSteps(options.learningSteps)),
        relearningSteps: Value(_serializeSteps(options.relearningSteps)),
        desiredRetention: Value(options.desiredRetention),
        maximumIntervalDays: Value(options.maximumIntervalDays),
        burySiblings: Value(options.burySiblings),
        newOrder: Value(options.newOrder),
        fsrsParamsJson: Value(
          options.fsrsParameters == null
              ? null
              : jsonEncode(options.fsrsParameters),
        ),
        updatedAt: Value(DateTime.now().millisecondsSinceEpoch),
      ),
    );
  }

  Future<ReviewStats> getStats({DateTime? now, int forecastDays = 30}) async {
    final current = now ?? DateTime.now();
    final start = dayStart(current);
    final cards = await _db.select(_db.cards).get();
    final dueNow = cards.where((card) {
      return !card.suspended &&
          (card.buriedUntil == null ||
              card.buriedUntil! <= current.millisecondsSinceEpoch) &&
          ((card.state == 'new') ||
              (card.dueAt != null &&
                  card.dueAt! <= current.millisecondsSinceEpoch));
    }).length;
    final newCards = cards.where((card) => card.state == 'new').length;

    final reviewRows =
        await (_db.select(_db.reviews)..where(
              (table) => table.reviewedAt.isBiggerOrEqualValue(
                start.millisecondsSinceEpoch,
              ),
            ))
            .get();
    final retention = reviewRows.isEmpty
        ? 0.0
        : reviewRows.where((review) => review.rating >= 3).length /
              reviewRows.length;
    final duration = reviewRows.isEmpty
        ? 0
        : reviewRows
                  .where((review) => review.durationMs != null)
                  .map((review) => review.durationMs!)
                  .fold<int>(0, (sum, value) => sum + value) ~/
              reviewRows
                  .where((review) => review.durationMs != null)
                  .length
                  .clamp(1, 1000000);

    final forecast = <DateTime, int>{};
    for (var index = 0; index < forecastDays; index++) {
      final day = DateTime(
        start.year,
        start.month,
        start.day,
      ).add(Duration(days: index));
      forecast[day] = 0;
    }
    for (final card in cards) {
      if (card.state == 'new' || card.suspended || card.dueAt == null) {
        continue;
      }
      final due = DateTime.fromMillisecondsSinceEpoch(card.dueAt!);
      final day = DateTime(due.year, due.month, due.day);
      if (forecast.containsKey(day)) {
        forecast[day] = forecast[day]! + 1;
      }
    }

    final heatmap = <DateTime, int>{};
    final historyRows =
        await (_db.select(_db.reviews)..where(
              (table) => table.reviewedAt.isBiggerOrEqualValue(
                current
                    .subtract(const Duration(days: 365))
                    .millisecondsSinceEpoch,
              ),
            ))
            .get();
    for (final review in historyRows) {
      final date = DateTime.fromMillisecondsSinceEpoch(review.reviewedAt);
      final day = DateTime(date.year, date.month, date.day);
      heatmap[day] = (heatmap[day] ?? 0) + 1;
    }

    return ReviewStats(
      cardsTotal: cards.length,
      newCards: newCards,
      dueNow: dueNow,
      reviewsToday: reviewRows.length,
      retention: retention,
      averageDurationMs: duration,
      forecast: forecast,
      heatmap: heatmap,
    );
  }

  static String _serializeSteps(List<Duration> steps) {
    return steps
        .map((step) {
          if (step.inSeconds < 60) {
            return '${step.inSeconds}s';
          }
          if (step.inMinutes < 60) {
            return '${step.inMinutes}m';
          }
          if (step.inHours < 24) {
            return '${step.inHours}h';
          }
          return '${step.inDays}d';
        })
        .join(',');
  }
}
