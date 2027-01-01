import 'dart:io';

import 'package:andillo/core/database/app_database.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';

void main() {
  test(
    'migrates a v12 database and creates the quiz tables and indexes',
    () async {
      final directory = await Directory.systemTemp.createTemp('andillo-quiz-');
      final file = File(p.join(directory.path, 'v12.sqlite'));

      sqlite3.open(file.path)
        ..execute('''
        CREATE TABLE app_settings (
          key TEXT PRIMARY KEY,
          value TEXT NOT NULL,
          updated_at INTEGER NOT NULL
        )
      ''')
        ..execute('PRAGMA user_version = 12')
        ..close();

      final migrated = AppDatabase.open(file.path);
      addTearDown(() async {
        await migrated.close();
        if (directory.existsSync()) {
          await directory.delete(recursive: true);
        }
      });

      expect(migrated.schemaVersion, 15);
      final tables = await migrated.customSelect('''
SELECT name FROM sqlite_master
WHERE type = 'table' AND name IN ('quizzes', 'quiz_attempts')
''').get();
      expect(
        tables.map((row) => row.read<String>('name')),
        unorderedEquals(['quizzes', 'quiz_attempts']),
      );

      final indexes = await migrated.customSelect('''
SELECT name FROM sqlite_master
WHERE type = 'index' AND name IN (
  'idx_quizzes_episode',
  'idx_quizzes_created',
  'idx_quiz_attempts_quiz',
  'idx_quiz_attempts_completed'
)
''').get();
      expect(
        indexes.map((row) => row.read<String>('name')),
        unorderedEquals([
          'idx_quizzes_episode',
          'idx_quizzes_created',
          'idx_quiz_attempts_quiz',
          'idx_quiz_attempts_completed',
        ]),
      );
      final columns = await migrated
          .customSelect('PRAGMA table_info(quizzes)')
          .get();
      expect(
        columns.map((row) => row.read<String>('name')),
        containsAll(['subtitle_offset_ms', 'audio_track']),
      );
    },
  );

  test('migrates a v13 quizzes table by adding subtitle_offset_ms', () async {
    final directory = await Directory.systemTemp.createTemp(
      'andillo-quiz-v13-',
    );
    final file = File(p.join(directory.path, 'v13.sqlite'));

    sqlite3.open(file.path)
      ..execute('''
      CREATE TABLE app_settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL,
        updated_at INTEGER NOT NULL
      )
    ''')
      ..execute('''
      CREATE TABLE quizzes (
        id TEXT PRIMARY KEY,
        show_id TEXT NOT NULL,
        episode_id TEXT NOT NULL,
        created_at INTEGER NOT NULL,
        levels_json TEXT NOT NULL,
        types_json TEXT NOT NULL,
        question_count INTEGER NOT NULL,
        questions_json TEXT NOT NULL,
        source_track_id TEXT
      )
    ''')
      ..execute('PRAGMA user_version = 13')
      ..close();

    final migrated = AppDatabase.open(file.path);
    addTearDown(() async {
      await migrated.close();
      if (directory.existsSync()) {
        await directory.delete(recursive: true);
      }
    });

    expect(migrated.schemaVersion, 15);
    final columns = await migrated
        .customSelect('PRAGMA table_info(quizzes)')
        .get();
    expect(
      columns.map((row) => row.read<String>('name')),
      containsAll(['subtitle_offset_ms', 'audio_track']),
    );
  });

  test('migrates a v14 quizzes table by adding audio_track', () async {
    final directory = await Directory.systemTemp.createTemp(
      'andillo-quiz-v14-',
    );
    final file = File(p.join(directory.path, 'v14.sqlite'));

    sqlite3.open(file.path)
      ..execute('''
      CREATE TABLE app_settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL,
        updated_at INTEGER NOT NULL
      )
    ''')
      ..execute('''
      CREATE TABLE quizzes (
        id TEXT PRIMARY KEY,
        show_id TEXT NOT NULL,
        episode_id TEXT NOT NULL,
        created_at INTEGER NOT NULL,
        levels_json TEXT NOT NULL,
        types_json TEXT NOT NULL,
        question_count INTEGER NOT NULL,
        subtitle_offset_ms INTEGER NOT NULL DEFAULT 0,
        questions_json TEXT NOT NULL,
        source_track_id TEXT
      )
    ''')
      ..execute('PRAGMA user_version = 14')
      ..close();

    final migrated = AppDatabase.open(file.path);
    addTearDown(() async {
      await migrated.close();
      if (directory.existsSync()) {
        await directory.delete(recursive: true);
      }
    });

    expect(migrated.schemaVersion, 15);
    final columns = await migrated
        .customSelect('PRAGMA table_info(quizzes)')
        .get();
    expect(
      columns.map((row) => row.read<String>('name')),
      contains('audio_track'),
    );
  });
}
