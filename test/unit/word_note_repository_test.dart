import 'dart:io';

import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/features/word_notes/data/word_note_repository.dart';
import 'package:andillo/features/word_notes/domain/word_note_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';

void main() {
  late AppDatabase database;
  late WordNoteRepository repository;

  setUp(() {
    database = AppDatabase.memory();
    repository = WordNoteRepository(database);
  });

  tearDown(() async {
    await database.close();
  });

  test('creates, looks up, edits and deletes a word note', () async {
    final id = await repository.create(
      const WordNoteInput(
        expression: '映画',
        reading: 'えいが',
        dictionarySource: 'Jitendex',
        title: 'Mnemonic',
        body: '**Movie.** Think of a moving picture.',
      ),
    );

    var notes = await repository.listForExpression('映画');
    expect(notes, hasLength(1));
    expect(notes.single.id, id);
    expect(notes.single.title, 'Mnemonic');
    expect(notes.single.origin, WordNoteOrigin.manual);
    expect(await repository.countForExpression('映画'), 1);
    expect(await repository.countForExpression('映画館'), 0);
    expect(await repository.listForExpression('映画館'), isEmpty);

    await repository.update(
      id,
      const WordNoteInput(
        expression: '映画',
        reading: 'えいが',
        title: 'Updated',
        body: '# Updated body',
      ),
    );
    notes = await repository.listForExpression('映画');
    expect(notes.single.title, 'Updated');
    expect(notes.single.body, '# Updated body');

    await repository.delete(id);
    expect(await repository.listForExpression('映画'), isEmpty);
  });

  test('finds AI duplicates by expression and action', () async {
    await repository.create(
      const WordNoteInput(
        expression: '走る',
        body: 'AI explanation',
        origin: WordNoteOrigin.ai,
        aiAction: 'examples',
        aiProfileId: 'profile-1',
        aiContext: '走っている',
      ),
    );

    final duplicate = await repository.findAiDuplicate(
      expression: '走る',
      aiAction: 'examples',
    );
    expect(duplicate, isNotNull);
    expect(duplicate!.isAi, isTrue);
    expect(duplicate.aiAction, 'examples');
    expect(duplicate.aiProfileId, 'profile-1');

    expect(
      await repository.findAiDuplicate(expression: '走る', aiAction: 'quiz'),
      isNull,
    );
    expect(
      await repository.findAiDuplicate(expression: '歩く', aiAction: 'examples'),
      isNull,
    );
  });

  test('append and replace update the same note body', () async {
    final id = await repository.create(
      const WordNoteInput(
        expression: '静か',
        body: 'first',
        origin: WordNoteOrigin.ai,
        aiAction: 'explain_word',
      ),
    );

    await repository.appendBody(id, 'second');
    var note = await repository.getById(id);
    expect(note!.body, contains('first'));
    expect(note.body, contains('second'));

    await repository.replaceBody(id, 'replacement');
    note = await repository.getById(id);
    expect(note!.body, 'replacement');
  });

  test('searchExpressions matches expression, reading and body', () async {
    await repository.create(
      const WordNoteInput(expression: '美味しい', reading: 'おいしい', body: 'tasty'),
    );
    await repository.create(
      const WordNoteInput(expression: '高い', body: 'expensive'),
    );

    expect(await repository.searchExpressions(query: '美味'), ['美味しい']);
    expect(await repository.searchExpressions(query: 'おいし'), ['美味しい']);
    expect(await repository.searchExpressions(query: 'expen'), ['高い']);
    expect(await repository.searchExpressions(query: 'zzz'), isEmpty);
  });

  test(
    'migrates a v7 database and persists word notes across restart',
    () async {
      final directory = await Directory.systemTemp.createTemp('andillo-notes-');
      final file = File(p.join(directory.path, 'v7.sqlite'));

      sqlite3.open(file.path)
        ..execute('''
        CREATE TABLE app_settings (
          key TEXT PRIMARY KEY,
          value TEXT NOT NULL,
          updated_at INTEGER NOT NULL
        )
      ''')
        ..execute('PRAGMA user_version = 7')
        ..close();

      var database = AppDatabase.open(file.path);
      addTearDown(() async {
        await database.close();
        if (directory.existsSync()) {
          await directory.delete(recursive: true);
        }
      });

      expect(database.schemaVersion, 12);
      final repository = WordNoteRepository(database);
      final id = await repository.create(
        const WordNoteInput(expression: '本', body: 'book'),
      );
      await database.close();

      database = AppDatabase.open(file.path);
      final reopened = WordNoteRepository(database);
      final notes = await reopened.listForExpression('本');
      expect(notes, hasLength(1));
      expect(notes.single.id, id);
      expect(notes.single.body, 'book');
    },
  );
}
