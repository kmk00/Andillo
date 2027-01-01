import 'package:andillo/core/database/app_database.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('creates P0-P5 tables', () async {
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
    'saved_filters',
    'ai_profiles',
    'ai_threads',
    'ai_messages',
    'ai_cache',
    'word_notes',
    'achievements',
    'user_achievements',
    'coin_ledger',
    'shop_items',
    'inventory',
    'jlpt_episode_stats',
    'jlpt_episode_words',
    'jlpt_show_stats',
    'quiz_attempts',
    'quizzes'
  )
ORDER BY name
''').get();

    expect(database.schemaVersion, 15);
    expect(rows.map((row) => row.read<String>('name')), [
      'achievements',
      'ai_cache',
      'ai_messages',
      'ai_profiles',
      'ai_threads',
      'app_settings',
      'cards',
      'coin_ledger',
      'deck_options',
      'decks',
      'dict_kanji',
      'dict_terms',
      'dictionary_sources',
      'inventory',
      'jlpt_episode_stats',
      'jlpt_episode_words',
      'jlpt_show_stats',
      'known_words',
      'library_episodes',
      'library_shows',
      'media_assets',
      'media_jobs',
      'note_media',
      'note_tags',
      'notes',
      'quiz_attempts',
      'quizzes',
      'reviews',
      'saved_filters',
      'shop_items',
      'subtitle_lines',
      'subtitle_tracks',
      'tags',
      'user_achievements',
      'word_notes',
    ]);
  });
}
