import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/media/media_repository.dart';
import 'package:andillo/core/srs/fsrs_adapter.dart';
import 'package:andillo/features/mining/data/mining_repository.dart';
import 'package:andillo/features/mining/domain/mining_models.dart';
import 'package:andillo/features/review/application/review_session.dart';
import 'package:andillo/features/review/data/review_repository.dart';
import 'package:drift/drift.dart' show Variable;
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase database;
  late MiningRepository mining;
  late ReviewRepository reviews;
  final now = DateTime(2026, 1, 2, 12);

  setUp(() {
    database = AppDatabase.memory();
    mining = MiningRepository(database);
    reviews = ReviewRepository(database, MediaRepository(database));
  });

  tearDown(() async {
    await database.close();
  });

  Future<String> createDeckWithNote({
    List<CardType> cardTypes = const [
      CardType.sentenceRecognition,
      CardType.listening,
    ],
  }) async {
    final deckId = await mining.ensureDefaultDeck();
    await mining.createNote(
      NoteInput(
        deckId: deckId,
        draft: const MiningDraft(
          expression: '映画',
          reading: 'えいが',
          sentence: '昨日は友達と新しい映画を見ました。',
        ),
        cardTypes: cardTypes,
      ),
    );
    return deckId;
  }

  test('builds a new-card queue and previews intervals', () async {
    final deckId = await createDeckWithNote();
    final queue = await reviews.buildQueue(deckId: deckId, now: now);
    expect(queue.items, hasLength(2));
    expect(queue.newAvailable, 2);
    expect(queue.dueAvailable, 0);
    expect(queue.items.first.card.state, 'new');

    final preview = await reviews.previewIntervals(queue.items.first, now: now);
    expect(preview.keys, containsAll(SrsRating.values));
    expect(preview[SrsRating.good], const Duration(minutes: 10));
  });

  test('browseCards returns all cards regardless of schedule', () async {
    final deckId = await createDeckWithNote();
    final queue = await reviews.buildQueue(deckId: deckId, now: now);
    expect(queue.items, hasLength(2));

    await reviews.answer(queue.items.first, SrsRating.good, now: now);
    await reviews.suspend(queue.items.last.card.id, suspended: true);

    final items = await reviews.browseCards(deckId: deckId);
    expect(items, hasLength(2));
    expect(
      items.map((item) => item.card.id),
      containsAll(queue.items.map((item) => item.card.id)),
    );
  });

  test('session reveals, answers, undoes and updates stats', () async {
    final deckId = await createDeckWithNote();
    final queue = await reviews.buildQueue(deckId: deckId, now: now);
    final session = ReviewSession(
      repository: reviews,
      queue: queue,
      clock: () => now,
    );

    expect(session.current, isNotNull);
    expect(session.revealed, isFalse);
    expect(await session.answer(SrsRating.good), isNull);

    session.reveal();
    final answer = await session.answer(SrsRating.good);
    expect(answer, isNotNull);
    expect(session.index, 1);
    expect(session.revealed, isFalse);
    expect(session.summary.reviewed, 1);
    expect(session.summary.good, 1);

    final reviewsCount = await database
        .customSelect('SELECT COUNT(*) AS count FROM reviews')
        .getSingle();
    expect(reviewsCount.read<int>('count'), 1);
    var card = (await reviews.getItem(queue.items.first.card.id))!.card;
    expect(card.state, 'learning');

    expect(await session.undo(), isTrue);
    expect(session.index, 0);
    expect(session.summary.reviewed, 0);
    final afterUndo = await database
        .customSelect('SELECT COUNT(*) AS count FROM reviews')
        .getSingle();
    expect(afterUndo.read<int>('count'), 0);
    card = (await reviews.getItem(queue.items.first.card.id))!.card;
    expect(card.state, 'new');

    session.reveal();
    await session.answer(SrsRating.easy);
    final stats = await reviews.getStats(now: now);
    expect(stats.reviewsToday, 1);
    expect(stats.retention, 1);
    expect(stats.cardsTotal, 2);
  });

  test('respects daily new limits and sibling bury', () async {
    final deckId = await createDeckWithNote(
      cardTypes: const [
        CardType.sentenceRecognition,
        CardType.listening,
        CardType.wordRecognition,
      ],
    );
    await reviews.saveOptions(
      deckId,
      const SrsOptions(newPerDay: 2, burySiblings: true),
    );
    var queue = await reviews.buildQueue(deckId: deckId, now: now);
    expect(queue.items, hasLength(2));

    final session = ReviewSession(
      repository: reviews,
      queue: queue,
      clock: () => now,
    );
    await session.revealAndAnswer(SrsRating.good);

    queue = await reviews.buildQueue(deckId: deckId, now: now);
    expect(queue.items, isEmpty);
  });

  test(
    'queue limit caps the session at the smaller deck or goal limit',
    () async {
      final deckId = await createDeckWithNote(
        cardTypes: const [
          CardType.sentenceRecognition,
          CardType.listening,
          CardType.wordRecognition,
        ],
      );
      await reviews.saveOptions(
        deckId,
        const SrsOptions(newPerDay: 10, reviewsPerDay: 100),
      );

      var queue = await reviews.buildQueue(deckId: deckId, now: now, limit: 2);
      expect(queue.items, hasLength(2));

      queue = await reviews.buildQueue(deckId: deckId, now: now, limit: 0);
      expect(queue.items, isEmpty);

      queue = await reviews.buildQueue(deckId: deckId, now: now, limit: 50);
      expect(queue.items, hasLength(3));

      await reviews.saveOptions(
        deckId,
        const SrsOptions(newPerDay: 2, reviewsPerDay: 100),
      );
      queue = await reviews.buildQueue(deckId: deckId, now: now, limit: 50);
      expect(queue.items, hasLength(2));
    },
  );

  test(
    'daily goal remaining counts new and review answers with cutover',
    () async {
      final deckId = await createDeckWithNote(
        cardTypes: const [
          CardType.sentenceRecognition,
          CardType.listening,
          CardType.wordRecognition,
        ],
      );
      await reviews.saveOptions(
        deckId,
        const SrsOptions(newPerDay: 10, reviewsPerDay: 100),
      );

      expect(await reviews.reviewedToday(deckId: deckId, now: now), 0);
      var plan = await reviews.studyPlan(deckId: deckId, goal: 2, now: now);
      expect(plan.reviewed, 0);
      expect(plan.remainingGoal, 2);
      expect(plan.remainingNew, 3);

      final session = ReviewSession(
        repository: reviews,
        queue: await reviews.buildQueue(
          deckId: deckId,
          now: now,
          limit: plan.remainingGoal,
        ),
        clock: () => now,
      );
      expect(session.queue.items, hasLength(2));
      await session.revealAndAnswer(SrsRating.good);

      plan = await reviews.studyPlan(deckId: deckId, goal: 2, now: now);
      expect(plan.reviewed, 1);
      expect(plan.remainingGoal, 1);
      // The backlog itself is not reduced by the session cap.
      expect(plan.remainingNew, 2);

      final noGoal = await reviews.studyPlan(deckId: deckId, goal: 0, now: now);
      expect(noGoal.hasGoal, isFalse);
      expect(noGoal.progress, 0);
      expect(noGoal.remainingGoal, 0);
    },
  );

  test('day cutover is 04:00 local time', () {
    expect(dayStart(DateTime(2026, 1, 2, 2)), DateTime(2026, 1, 1, 4));
    expect(dayStart(DateTime(2026, 1, 2, 5)), DateTime(2026, 1, 2, 4));
    expect(dayStart(DateTime(2026, 1, 2, 4)), DateTime(2026, 1, 2, 4));
  });

  test('reset and bury actions persist', () async {
    final deckId = await createDeckWithNote(
      cardTypes: const [CardType.sentenceRecognition],
    );
    final queue = await reviews.buildQueue(deckId: deckId, now: now);
    final cardId = queue.items.single.card.id;

    await reviews.bury(cardId, until: now.add(const Duration(hours: 1)));
    var card = (await reviews.getItem(cardId))!.card;
    expect(card.buriedUntil, isNotNull);

    await reviews.reset(cardId);
    card = (await reviews.getItem(cardId))!.card;
    expect(card.state, 'new');
    expect(card.buriedUntil, isNull);

    await reviews.suspend(cardId, suspended: true);
    card = (await reviews.getItem(cardId))!.card;
    expect(card.suspended, isTrue);
  });

  test('detects leeches from the configured deck threshold', () async {
    final deckId = await createDeckWithNote(
      cardTypes: const [CardType.sentenceRecognition],
    );
    final cardId = (await reviews.browseCards(deckId: deckId)).single.card.id;
    await database.customUpdate(
      'UPDATE cards SET lapses = 5, state = ? WHERE id = ?',
      variables: [Variable.withString('review'), Variable.withString(cardId)],
    );

    expect(await reviews.leeches(deckId: deckId), isEmpty);
    await reviews.saveOptions(deckId, const SrsOptions(leechThreshold: 4));
    final leeches = await reviews.leeches(deckId: deckId);
    expect(leeches, hasLength(1));
    expect(leeches.single.card.lapses, 5);
    expect(await reviews.leechThresholdFor(deckId), 4);
  });

  test('study plan reflects the FSRS queue and today reviews', () async {
    final deckId = await createDeckWithNote(
      cardTypes: const [
        CardType.sentenceRecognition,
        CardType.listening,
        CardType.wordRecognition,
      ],
    );
    await reviews.saveOptions(
      deckId,
      const SrsOptions(newPerDay: 2, reviewsPerDay: 100),
    );
    var plan = await reviews.studyPlan(deckId: deckId, goal: 4, now: now);
    expect(plan.goal, 4);
    expect(plan.reviewed, 0);
    expect(plan.remainingNew, 2);
    expect(plan.remainingDue, 0);

    final session = ReviewSession(
      repository: reviews,
      queue: await reviews.buildQueue(deckId: deckId, now: now),
      clock: () => now,
    );
    await session.revealAndAnswer(SrsRating.good);

    plan = await reviews.studyPlan(deckId: deckId, goal: 4, now: now);
    expect(plan.reviewed, 1);
    expect(plan.remainingNew, 1);
    expect(plan.remaining, greaterThanOrEqualTo(1));
    expect(plan.progress, closeTo(0.25, 0.001));
  });

  test(
    'finds exact duplicate notes and merges cards without data loss',
    () async {
      final deckId = await mining.ensureDefaultDeck();
      const draft = MiningDraft(
        expression: '映画',
        reading: 'えいが',
        sentence: '昨日は友達と新しい映画を見ました。',
      );
      final keepId = await mining.createNote(
        NoteInput(
          deckId: deckId,
          draft: draft,
          cardTypes: const [CardType.sentenceRecognition, CardType.listening],
        ),
      );
      final duplicateId = await mining.createNote(
        NoteInput(deckId: deckId, draft: draft),
      );
      await mining.addTagsToNotes([duplicateId], const ['duplicate']);

      final groups = await reviews.findDuplicateNotes(deckId: deckId);
      expect(groups, hasLength(1));
      expect(groups.single.notes, hasLength(2));

      await reviews.mergeDuplicateNotes(
        keepId: keepId,
        duplicateId: duplicateId,
      );

      final notes = await mining.getNotes(deckId: deckId);
      expect(notes, hasLength(1));
      expect(notes.single.id, keepId);
      expect(
        notes.single.cardTypes,
        containsAll(['sentence_recognition', 'listening']),
      );
      expect(notes.single.tags, contains('duplicate'));
      expect(await reviews.findDuplicateNotes(deckId: deckId), isEmpty);
    },
  );
}
