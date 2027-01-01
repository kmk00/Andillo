import 'dart:io';

import 'package:andillo/core/database/tables/achievements.dart';
import 'package:andillo/core/database/tables/ai_cache.dart';
import 'package:andillo/core/database/tables/ai_messages.dart';
import 'package:andillo/core/database/tables/ai_profiles.dart';
import 'package:andillo/core/database/tables/ai_threads.dart';
import 'package:andillo/core/database/tables/app_settings.dart';
import 'package:andillo/core/database/tables/cards.dart';
import 'package:andillo/core/database/tables/coin_ledger.dart';
import 'package:andillo/core/database/tables/deck_options.dart';
import 'package:andillo/core/database/tables/decks.dart';
import 'package:andillo/core/database/tables/dict_kanji.dart';
import 'package:andillo/core/database/tables/dict_terms.dart';
import 'package:andillo/core/database/tables/dictionary_sources.dart';
import 'package:andillo/core/database/tables/inventory.dart';
import 'package:andillo/core/database/tables/jlpt_episode_stats.dart';
import 'package:andillo/core/database/tables/jlpt_episode_words.dart';
import 'package:andillo/core/database/tables/jlpt_show_stats.dart';
import 'package:andillo/core/database/tables/known_words.dart';
import 'package:andillo/core/database/tables/library_episodes.dart';
import 'package:andillo/core/database/tables/library_shows.dart';
import 'package:andillo/core/database/tables/media_assets.dart';
import 'package:andillo/core/database/tables/media_jobs.dart';
import 'package:andillo/core/database/tables/note_media.dart';
import 'package:andillo/core/database/tables/note_tags.dart';
import 'package:andillo/core/database/tables/notes.dart';
import 'package:andillo/core/database/tables/quiz_attempts.dart';
import 'package:andillo/core/database/tables/quizzes.dart';
import 'package:andillo/core/database/tables/reviews.dart';
import 'package:andillo/core/database/tables/saved_filters.dart';
import 'package:andillo/core/database/tables/shop_items.dart';
import 'package:andillo/core/database/tables/subtitle_lines.dart';
import 'package:andillo/core/database/tables/subtitle_tracks.dart';
import 'package:andillo/core/database/tables/tags.dart';
import 'package:andillo/core/database/tables/user_achievements.dart';
import 'package:andillo/core/database/tables/word_notes.dart';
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
    DeckOptions,
    Decks,
    Tags,
    Notes,
    NoteTags,
    Cards,
    Reviews,
    MediaAssets,
    NoteMedia,
    MediaJobs,
    SavedFilters,
    AiProfiles,
    AiThreads,
    AiMessages,
    AiCache,
    WordNotes,
    Achievements,
    UserAchievements,
    CoinLedger,
    ShopItems,
    Inventory,
    JlptEpisodeStats,
    JlptEpisodeWords,
    JlptShowStats,
    Quizzes,
    QuizAttempts,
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
  int get schemaVersion => 15;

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
        if (from < 4) {
          await migrator.createTable(deckOptions);
          await migrator.createTable(decks);
          await migrator.createTable(tags);
          await migrator.createTable(notes);
          await migrator.createTable(noteTags);
          await migrator.createTable(cards);
          await migrator.createTable(reviews);
          await migrator.createTable(mediaAssets);
          await migrator.createTable(noteMedia);
          await migrator.createTable(mediaJobs);
          await migrator.createTable(savedFilters);
          for (final statement in _v4Indexes) {
            await customStatement(statement);
          }
        }
        if (from < 5) {
          await migrator.createTable(aiProfiles);
          await migrator.createTable(aiThreads);
          await migrator.createTable(aiMessages);
          await migrator.createTable(aiCache);
          for (final statement in _v5Indexes) {
            await customStatement(statement);
          }
        }
        if (from < 6) {
          final columns = await customSelect(
            'PRAGMA table_info(library_episodes)',
          ).get();
          final hasThumbnail = columns.any(
            (row) => row.read<String>('name') == 'thumbnail_path',
          );
          if (!hasThumbnail) {
            await customStatement(
              'ALTER TABLE library_episodes ADD COLUMN thumbnail_path TEXT',
            );
          }
        }
        if (from < 7) {
          final columns = await customSelect(
            'PRAGMA table_info(subtitle_tracks)',
          ).get();
          final hasMeta = columns.any(
            (row) => row.read<String>('name') == 'meta_json',
          );
          if (!hasMeta) {
            await customStatement(
              'ALTER TABLE subtitle_tracks ADD COLUMN meta_json TEXT',
            );
          }
        }
        if (from < 8) {
          await migrator.createTable(wordNotes);
          for (final statement in _v8Indexes) {
            await customStatement(statement);
          }
        }
        if (from < 9) {
          final columns = await customSelect('PRAGMA table_info(decks)').get();
          final hasBackground = columns.any(
            (row) => row.read<String>('name') == 'background_path',
          );
          // Very old or hand-built fixtures may not have the decks table yet.
          if (columns.isNotEmpty && !hasBackground) {
            await customStatement(
              'ALTER TABLE decks ADD COLUMN background_path TEXT',
            );
          }
        }
        if (from < 10) {
          final columns = await customSelect(
            'PRAGMA table_info(library_episodes)',
          ).get();
          final hasMetadata = columns.any(
            (row) => row.read<String>('name') == 'metadata_json',
          );
          if (columns.isNotEmpty && !hasMetadata) {
            await customStatement(
              'ALTER TABLE library_episodes ADD COLUMN metadata_json TEXT',
            );
          }
        }
        if (from < 11) {
          await migrator.createTable(achievements);
          await migrator.createTable(userAchievements);
          await migrator.createTable(coinLedger);
          await migrator.createTable(shopItems);
          await migrator.createTable(inventory);
          for (final statement in _v11Indexes) {
            await customStatement(statement);
          }
        }
        if (from < 12) {
          await migrator.createTable(jlptEpisodeStats);
          await migrator.createTable(jlptEpisodeWords);
          await migrator.createTable(jlptShowStats);
          for (final statement in _v12Indexes) {
            await customStatement(statement);
          }
        }
        if (from < 13) {
          await migrator.createTable(quizzes);
          await migrator.createTable(quizAttempts);
          for (final statement in _v13Indexes) {
            await customStatement(statement);
          }
        }
        if (from < 14) {
          final columns = await customSelect('PRAGMA table_info(quizzes)')
              .get();
          final hasOffset = columns.any(
            (row) => row.read<String>('name') == 'subtitle_offset_ms',
          );
          if (columns.isNotEmpty && !hasOffset) {
            await customStatement(
              'ALTER TABLE quizzes ADD COLUMN subtitle_offset_ms INTEGER NOT NULL DEFAULT 0',
            );
          }
        }
        if (from < 15) {
          final columns = await customSelect('PRAGMA table_info(quizzes)')
              .get();
          final hasAudioTrack = columns.any(
            (row) => row.read<String>('name') == 'audio_track',
          );
          if (columns.isNotEmpty && !hasAudioTrack) {
            await customStatement(
              'ALTER TABLE quizzes ADD COLUMN audio_track INTEGER NOT NULL DEFAULT 0',
            );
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

  static const _v4Indexes = <String>[
    'CREATE UNIQUE INDEX IF NOT EXISTS idx_decks_path ON decks (path)',
    'CREATE INDEX IF NOT EXISTS idx_decks_parent ON decks (parent_id)',
    'CREATE INDEX IF NOT EXISTS idx_notes_deck ON notes (deck_id)',
    'CREATE INDEX IF NOT EXISTS idx_notes_source_show ON notes (source_show_id)',
    'CREATE INDEX IF NOT EXISTS idx_notes_expression ON notes (expression)',
    'CREATE INDEX IF NOT EXISTS idx_notes_created ON notes (created_at)',
    'CREATE INDEX IF NOT EXISTS idx_note_tags_tag ON note_tags (tag_id)',
    'CREATE INDEX IF NOT EXISTS idx_cards_due ON cards (due_at)',
    'CREATE INDEX IF NOT EXISTS idx_cards_note ON cards (note_id)',
    'CREATE INDEX IF NOT EXISTS idx_cards_state ON cards (state)',
    'CREATE INDEX IF NOT EXISTS idx_cards_type ON cards (card_type)',
    'CREATE INDEX IF NOT EXISTS idx_reviews_card ON reviews (card_id)',
    'CREATE INDEX IF NOT EXISTS idx_reviews_reviewed ON reviews (reviewed_at)',
    'CREATE INDEX IF NOT EXISTS idx_media_kind ON media_assets (kind)',
    'CREATE INDEX IF NOT EXISTS idx_note_media_media ON note_media (media_id)',
    'CREATE INDEX IF NOT EXISTS idx_media_jobs_status ON media_jobs (status)',
  ];

  static const _v5Indexes = <String>[
    'CREATE INDEX IF NOT EXISTS idx_ai_threads_line ON ai_threads (line_id)',
    'CREATE INDEX IF NOT EXISTS idx_ai_messages_thread ON ai_messages (thread_id, created_at)',
    'CREATE INDEX IF NOT EXISTS idx_ai_cache_expires ON ai_cache (expires_at)',
  ];

  static const _v8Indexes = <String>[
    'CREATE INDEX IF NOT EXISTS idx_word_notes_expression ON word_notes (expression)',
    'CREATE INDEX IF NOT EXISTS idx_word_notes_lookup ON word_notes (expression, reading)',
  ];

  static const _v11Indexes = <String>[
    'CREATE INDEX IF NOT EXISTS idx_user_achievements_unlocked ON user_achievements (unlocked_at)',
    'CREATE INDEX IF NOT EXISTS idx_coin_ledger_created ON coin_ledger (created_at)',
    'CREATE UNIQUE INDEX IF NOT EXISTS idx_coin_ledger_ref ON coin_ledger (ref_id)',
    'CREATE INDEX IF NOT EXISTS idx_inventory_equipped ON inventory (equipped)',
  ];

  static const _v12Indexes = <String>[
    'CREATE INDEX IF NOT EXISTS idx_jlpt_words_episode ON jlpt_episode_words (episode_id)',
    'CREATE INDEX IF NOT EXISTS idx_jlpt_words_level ON jlpt_episode_words (level)',
    'CREATE UNIQUE INDEX IF NOT EXISTS idx_jlpt_words_episode_expression ON jlpt_episode_words (episode_id, expression)',
  ];

  static const _v13Indexes = <String>[
    'CREATE INDEX IF NOT EXISTS idx_quizzes_episode ON quizzes (episode_id)',
    'CREATE INDEX IF NOT EXISTS idx_quizzes_created ON quizzes (created_at)',
    'CREATE INDEX IF NOT EXISTS idx_quiz_attempts_quiz ON quiz_attempts (quiz_id)',
    'CREATE INDEX IF NOT EXISTS idx_quiz_attempts_completed ON quiz_attempts (completed_at)',
  ];
}
