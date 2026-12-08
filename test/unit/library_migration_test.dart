import 'dart:io';

import 'package:andillo/core/database/app_database.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';

void main() {
  test('migrates a v1 database to the current schema', () async {
    final directory = await Directory.systemTemp.createTemp('andillo-mig-');
    final file = File(p.join(directory.path, 'v1.sqlite'));

    sqlite3.open(file.path)
      ..execute('''
        CREATE TABLE app_settings (
          key TEXT PRIMARY KEY,
          value TEXT NOT NULL,
          updated_at INTEGER NOT NULL
        )
      ''')
      ..execute('PRAGMA user_version = 1')
      ..close();

    final database = AppDatabase.open(file.path);
    addTearDown(() async {
      await database.close();
      if (directory.existsSync()) {
        await directory.delete(recursive: true);
      }
    });

    final rows = await database.customSelect('''
SELECT name FROM sqlite_master
WHERE type = 'table'
  AND name IN (
    'library_shows',
    'library_episodes',
    'subtitle_tracks',
    'subtitle_lines',
    'dictionary_sources',
    'dict_terms',
    'dict_kanji',
    'known_words'
  )
ORDER BY name
''').get();

    expect(rows.map((row) => row.read<String>('name')), [
      'dict_kanji',
      'dict_terms',
      'dictionary_sources',
      'known_words',
      'library_episodes',
      'library_shows',
      'subtitle_lines',
      'subtitle_tracks',
    ]);
  });
}
