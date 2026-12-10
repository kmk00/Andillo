import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/features/mining/data/mining_repository.dart';
import 'package:andillo/features/mining/domain/mining_models.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase database;
  late MiningRepository repository;

  setUp(() {
    database = AppDatabase.memory();
    repository = MiningRepository(database);
  });

  tearDown(() async {
    await database.close();
  });

  NoteInput noteInput(String deckId) {
    return NoteInput(
      deckId: deckId,
      draft: const MiningDraft(
        expression: '映画',
        reading: 'えいが',
        sentence: '昨日は友達と新しい映画を見ました。',
        definitions: [
          MiningDefinition(
            source: 'Mini Test Dictionary',
            expression: '映画',
            reading: 'えいが',
            definitions: ['movie', 'film'],
          ),
        ],
      ),
      tags: const ['source::frieren', 'jlpt::n4'],
      cardTypes: const [CardType.sentenceRecognition, CardType.listening],
    );
  }

  test('ensureDefaultDeck still resolves when child decks exist', () async {
    final root = await repository.ensureDefaultDeck();
    await repository.createDeck('Frieren', parentId: root);

    expect(await repository.ensureDefaultDeck(), root);
  });

  test('creates decks, renames paths and moves subtrees', () async {
    final root = await repository.ensureDefaultDeck();
    final child = await repository.createDeck('Frieren', parentId: root);
    final grandchild = await repository.createDeck('S1', parentId: child);

    var decks = await repository.getDecks();
    expect(decks.map((deck) => deck.path), [
      'Anime',
      'Anime::Frieren',
      'Anime::Frieren::S1',
    ]);

    await repository.renameDeck(child, 'Sousou no Frieren');
    decks = await repository.getDecks();
    expect(
      decks.map((deck) => deck.path),
      contains('Anime::Sousou no Frieren'),
    );
    expect(
      decks.map((deck) => deck.path),
      contains('Anime::Sousou no Frieren::S1'),
    );

    final other = await repository.createDeck('Other', parentId: root);
    await repository.moveDeck(grandchild, newParentId: other);
    decks = await repository.getDecks();
    expect(decks.map((deck) => deck.path), contains('Anime::Other::S1'));
  });

  test('creates notes with cards and tags and lists them by filters', () async {
    final deck = await repository.ensureDefaultDeck();
    final noteId = await repository.createNote(noteInput(deck));

    final notes = await repository.getNotes();
    expect(notes, hasLength(1));
    expect(notes.single.id, noteId);
    expect(notes.single.expression, '映画');
    expect(
      notes.single.cardTypes,
      containsAll(['sentence_recognition', 'listening']),
    );
    expect(notes.single.tags, containsAll(['source::frieren', 'jlpt::n4']));

    expect(await repository.getNotes(search: '友達'), hasLength(1));
    expect(await repository.getNotes(search: '存在しない'), isEmpty);
    expect(await repository.getNotes(tag: 'source::frieren'), hasLength(1));
    expect(await repository.getNotes(tag: 'missing'), isEmpty);

    final decks = await repository.getDecks();
    expect(decks.single.noteCount, 1);
    expect(decks.single.newCount, 2);

    await repository.deleteNote(noteId);
    expect(await repository.getNotes(), isEmpty);
    final afterDelete = await repository.getDecks();
    expect(afterDelete.single.noteCount, 0);
  });

  test('ensureDeckPath creates nested decks', () async {
    final id = await repository.ensureDeckPath('Anime::Frieren::S1');
    final deck = await repository.getDeck(id);
    expect(deck, isNotNull);
    expect(deck!.path, 'Anime::Frieren::S1');

    final again = await repository.ensureDeckPath('Anime::Frieren::S1');
    expect(again, id);
    expect(await repository.getDecks(), hasLength(3));
  });

  test('saved filters round-trip', () async {
    final id = await repository.saveFilter('Frieren — new', {
      'deckIds': ['deck'],
      'tagsAll': ['source::frieren'],
      'state': ['new'],
    });
    final filters = await repository.getSavedFilters();
    expect(filters.single.id, id);
    expect(filters.single.name, 'Frieren — new');
    expect(filters.single.query['tagsAll'], ['source::frieren']);

    await repository.deleteFilter(id);
    expect(await repository.getSavedFilters(), isEmpty);
  });

  test('bulk note actions update cards, tags and delete safely', () async {
    final deck = await repository.ensureDefaultDeck();
    final first = await repository.createNote(noteInput(deck));
    final second = await repository.createNote(noteInput(deck));
    final ids = [first, second];

    await repository.addTagsToNotes(ids, const ['bulk::tag']);
    var notes = await repository.getNotes();
    expect(notes.every((note) => note.tags.contains('bulk::tag')), isTrue);

    await repository.setNotesSuspended(ids, suspended: true);
    var rows = await database.select(database.cards).get();
    expect(rows.every((card) => card.suspended), isTrue);

    await repository.resetNotes(ids);
    rows = await database.select(database.cards).get();
    expect(
      rows.every((card) => card.state == 'new' && !card.suspended),
      isTrue,
    );

    await repository.removeTagsFromNotes(ids, const ['bulk::tag']);
    notes = await repository.getNotes();
    expect(notes.every((note) => !note.tags.contains('bulk::tag')), isTrue);

    await repository.deleteNotes(ids);
    expect(await repository.getNotes(), isEmpty);
    expect(await database.select(database.cards).get(), isEmpty);
  });

  test(
    'moveNotes moves notes and preserves cards, tags and SRS state',
    () async {
      final root = await repository.ensureDefaultDeck();
      final target = await repository.createDeck('Target');
      final noteId = await repository.createNote(noteInput(root));
      final before = (await repository.getNotes()).single;

      await (database.update(
        database.cards,
      )..where((table) => table.noteId.equals(noteId))).write(
        CardsCompanion(
          state: const Value('review'),
          dueAt: Value(DateTime(2030).millisecondsSinceEpoch),
          reps: const Value(7),
          stability: const Value(3.5),
        ),
      );
      final cardsBefore = await database.select(database.cards).get();

      expect(await repository.moveNotes(const [], target), 0);
      expect(await repository.moveNotes([noteId], target), 1);

      final moved = await repository.getNote(noteId);
      expect(moved, isNotNull);
      expect(moved!.deckId, target);
      expect(
        moved.updatedAt,
        greaterThanOrEqualTo(before.createdAt.millisecondsSinceEpoch),
      );

      final note = (await repository.getNotes()).single;
      expect(note.deckId, target);
      expect(note.tags, before.tags);
      expect(note.cardTypes, before.cardTypes);

      final cardsAfter = await database.select(database.cards).get();
      expect(cardsAfter, hasLength(cardsBefore.length));
      for (var index = 0; index < cardsAfter.length; index++) {
        final beforeCard = cardsBefore[index];
        final afterCard = cardsAfter[index];
        expect(afterCard.id, beforeCard.id);
        expect(afterCard.noteId, beforeCard.noteId);
        expect(afterCard.state, beforeCard.state);
        expect(afterCard.dueAt, beforeCard.dueAt);
        expect(afterCard.reps, beforeCard.reps);
        expect(afterCard.stability, beforeCard.stability);
        expect(afterCard.suspended, beforeCard.suspended);
      }

      final decks = await repository.getDecks();
      expect(decks.firstWhere((deck) => deck.id == target).noteCount, 1);
      expect(decks.firstWhere((deck) => deck.id == root).noteCount, 0);

      // Moving to the same deck again is a safe no-op.
      expect(await repository.moveNotes([noteId], target), 0);
    },
  );

  test('moveNotes rejects an unknown target without modifying notes', () async {
    final deck = await repository.ensureDefaultDeck();
    final noteId = await repository.createNote(noteInput(deck));

    await expectLater(
      repository.moveNotes([noteId], 'missing-deck'),
      throwsStateError,
    );
    final note = await repository.getNote(noteId);
    expect(note, isNotNull);
    expect(note!.deckId, deck);
  });

  test('card filters match state, media and due range', () async {
    final deck = await repository.ensureDefaultDeck();
    await repository.createNote(noteInput(deck));
    expect(await repository.getNotes(states: const {'new'}), hasLength(1));
    expect(await repository.getNotes(states: const {'review'}), isEmpty);
    expect(await repository.getNotes(hasMedia: false), hasLength(1));
    expect(await repository.getNotes(hasMedia: true), isEmpty);
    expect(
      await repository.getNotes(
        dueBefore: DateTime.now().add(const Duration(days: 1)),
      ),
      isEmpty,
    );
  });
}
