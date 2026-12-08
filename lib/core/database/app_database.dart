import 'dart:io';

import 'package:andillo/core/database/tables/app_settings.dart';
import 'package:andillo/core/database/tables/dict_kanji.dart';
import 'package:andillo/core/database/tables/dict_terms.dart';
import 'package:andillo/core/database/tables/dictionary_sources.dart';
import 'package:andillo/core/database/tables/known_words.dart';
import 'package:andillo/core/database/tables/library_episodes.dart';
import 'package:andillo/core/database/tables/library_shows.dart';
import 'package:andillo/core/database/tables/subtitle_lines.dart';
import 'package:andillo/core/database/tables/subtitle_tracks.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    AppSettings,
    LibraryShows,
    LibraryEpisodes,
    SubtitleTracks,
    SubtitleLines,
    DictionarySources,
    DictTerms,
    DictKanji,
    KnownWords,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  factory AppDatabase.open(String path) {
    return AppDatabase(NativeDatabase.createInBackground(File(path)));
  }

  factory AppDatabase.memory() {
    return AppDatabase(NativeDatabase.memory());
  }

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (migrator) => migrator.createAll(),
      onUpgrade: (migrator, from, to) async {
        if (from < 2) {
          await migrator.createTable(libraryShows);
          await migrator.createTable(libraryEpisodes);
          await migrator.createTable(subtitleTracks);
          await migrator.createTable(subtitleLines);
          for (final statement in _v2Indexes) {
            await customStatement(statement);
          }
        }
        if (from < 3) {
          await migrator.createTable(dictionarySources);
          await migrator.createTable(dictTerms);
          await migrator.createTable(dictKanji);
          await migrator.createTable(knownWords);
          for (final statement in _v3Indexes) {
            await customStatement(statement);
          }
        }
      },
      beforeOpen: (details) async {
        await customStatement('PRAGMA foreign_keys = ON');
        await customStatement('PRAGMA busy_timeout = 5000');
      },
    );
  }

  static const _v2Indexes = <String>[
    'CREATE UNIQUE INDEX IF NOT EXISTS idx_library_shows_anilist ON library_shows (anilist_id)',
    'CREATE INDEX IF NOT EXISTS idx_library_episodes_show ON library_episodes (show_id)',
    'CREATE UNIQUE INDEX IF NOT EXISTS idx_library_episodes_show_number ON library_episodes (show_id, number)',
    'CREATE INDEX IF NOT EXISTS idx_subtitle_tracks_episode ON subtitle_tracks (episode_id)',
    'CREATE INDEX IF NOT EXISTS idx_subtitle_lines_track_start ON subtitle_lines (track_id, start_ms)',
    'CREATE UNIQUE INDEX IF NOT EXISTS idx_subtitle_lines_track_line ON subtitle_lines (track_id, line_index)',
  ];

  static const _v3Indexes = <String>[
    'CREATE INDEX IF NOT EXISTS idx_dictionary_sources_enabled_priority ON dictionary_sources (enabled, priority)',
    'CREATE INDEX IF NOT EXISTS idx_dict_terms_expression ON dict_terms (expression)',
    'CREATE INDEX IF NOT EXISTS idx_dict_terms_reading ON dict_terms (reading)',
    'CREATE INDEX IF NOT EXISTS idx_dict_terms_expr_source ON dict_terms (expression, source_id)',
    'CREATE INDEX IF NOT EXISTS idx_dict_kanji_character ON dict_kanji (character)',
    'CREATE UNIQUE INDEX IF NOT EXISTS idx_dict_kanji_source_character ON dict_kanji (source_id, character)',
    'CREATE UNIQUE INDEX IF NOT EXISTS idx_known_words_expression_reading ON known_words (expression, reading)',
  ];
}
