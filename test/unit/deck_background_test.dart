import 'dart:io';

import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/features/mining/data/mining_repository.dart';
import 'package:drift/drift.dart' show Variable;
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';

void main() {
  test('migrates v8 databases with a nullable deck background path', () async {
    final directory = await Directory.systemTemp.createTemp(
      'andillo-deck-mig-',
    );
    final file = File(p.join(directory.path, 'v8.sqlite'));

    sqlite3.open(file.path)
      ..execute('''
        CREATE TABLE decks (
          id TEXT PRIMARY KEY,
          parent_id TEXT,
          name TEXT NOT NULL,
          path TEXT NOT NULL,
          options_id TEXT NOT NULL,
          sort_order INTEGER NOT NULL DEFAULT 0,
          created_at INTEGER NOT NULL,
          updated_at INTEGER NOT NULL
        )
      ''')
      ..execute('''
        INSERT INTO decks (id, name, path, options_id, created_at, updated_at)
        VALUES ('deck-1', 'K-on', 'K-on', 'options-1', 1, 1)
      ''')
      ..execute('PRAGMA user_version = 8')
      ..close();

    final database = AppDatabase.open(file.path);
    addTearDown(() async {
      await database.close();
      if (directory.existsSync()) {
        await directory.delete(recursive: true);
      }
    });

    final columns = await database
        .customSelect('PRAGMA table_info(decks)')
        .get();
    expect(
      columns.map((row) => row.read<String>('name')),
      contains('background_path'),
    );

    final repository = MiningRepository(database);
    await repository.setDeckBackground('deck-1', '/tmp/k-on.png');

    final row = await database
        .customSelect(
          'SELECT background_path FROM decks WHERE id = ?',
          variables: [Variable.withString('deck-1')],
        )
        .getSingle();
    expect(row.read<String?>('background_path'), '/tmp/k-on.png');
  });

  test('setDeckBackground stores, normalizes and clears the path', () async {
    final database = AppDatabase.memory();
    addTearDown(database.close);
    final repository = MiningRepository(database);

    final deckId = await repository.createDeck('K-on');
    expect((await repository.getDeck(deckId))!.backgroundPath, isNull);

    await repository.setDeckBackground(deckId, '  /tmp/k-on.png  ');
    expect((await repository.getDeck(deckId))!.backgroundPath, '/tmp/k-on.png');

    await repository.setDeckBackground(deckId, '   ');
    expect((await repository.getDeck(deckId))!.backgroundPath, isNull);
  });
}
