import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/media/media_repository.dart';
import 'package:andillo/core/srs/fsrs_adapter.dart';
import 'package:andillo/features/mining/data/mining_repository.dart';
import 'package:andillo/features/mining/domain/mining_models.dart';
import 'package:andillo/features/review/application/review_session.dart';
import 'package:andillo/features/review/data/review_repository.dart';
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
}
