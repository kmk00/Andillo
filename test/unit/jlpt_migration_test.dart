import 'dart:io';

import 'package:andillo/core/database/app_database.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';

void main() {
  test('migrates an older database and creates the JLPT tables', () async {
    final directory = await Directory.systemTemp.createTemp('andillo-jlpt-');
    final file = File(p.join(directory.path, 'v9.sqlite'));

    sqlite3.open(file.path)
      ..execute('''
        CREATE TABLE app_settings (
          key TEXT PRIMARY KEY,
          value TEXT NOT NULL,
          updated_at INTEGER NOT NULL
        )
      ''')
      ..execute('PRAGMA user_version = 9')
      ..close();

    final migrated = AppDatabase.open(file.path);
    addTearDown(() async {
      await migrated.close();
      if (directory.existsSync()) {
        await directory.delete(recursive: true);
      }
    });

    expect(migrated.schemaVersion, 12);
    final tables = await migrated.customSelect('''
SELECT name FROM sqlite_master
WHERE type = 'table' AND name IN (
  'jlpt_episode_stats',
  'jlpt_episode_words',
  'jlpt_show_stats'
)
''').get();
    expect(
      tables.map((row) => row.read<String>('name')),
      containsAll([
        'jlpt_episode_stats',
        'jlpt_episode_words',
        'jlpt_show_stats',
      ]),
    );
  });
}
