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
    'known_words',
    'deck_options',
    'decks',
    'tags',
    'notes',
    'note_tags',
    'cards',
    'reviews',
    'media_assets',
    'note_media',
    'media_jobs',
    'saved_filters',
    'ai_profiles',
    'ai_threads',
    'ai_messages',
    'ai_cache',
    'word_notes'
  )
ORDER BY name
''').get();

    expect(rows.map((row) => row.read<String>('name')), [
      'ai_cache',
      'ai_messages',
      'ai_profiles',
      'ai_threads',
      'cards',
      'deck_options',
      'decks',
      'dict_kanji',
      'dict_terms',
      'dictionary_sources',
      'known_words',
      'library_episodes',
      'library_shows',
      'media_assets',
      'media_jobs',
      'note_media',
      'note_tags',
      'notes',
      'reviews',
      'saved_filters',
      'subtitle_lines',
      'subtitle_tracks',
      'tags',
      'word_notes',
    ]);
  });
}
