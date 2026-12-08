import 'package:andillo/core/database/app_database.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('creates P0, P1, P2 and P3 tables', () async {
    final database = AppDatabase.memory();
    addTearDown(database.close);

    final rows = await database.customSelect('''
SELECT name FROM sqlite_master
WHERE type = 'table'
  AND name IN (
    'app_settings',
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
    'saved_filters'
  )
ORDER BY name
''').get();

    expect(database.schemaVersion, 4);
    expect(rows.map((row) => row.read<String>('name')), [
      'app_settings',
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
    ]);
  });
}
