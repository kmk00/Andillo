import 'package:andillo/core/database/tables/library_episodes.dart';
import 'package:andillo/core/database/tables/library_shows.dart';
import 'package:drift/drift.dart';

@DataClassName('QuizRow')
@TableIndex(name: 'idx_quizzes_episode', columns: {#episodeId})
@TableIndex(name: 'idx_quizzes_created', columns: {#createdAt})
class Quizzes extends Table {
  TextColumn get id => text()();

  TextColumn get showId =>
      text().references(LibraryShows, #id, onDelete: KeyAction.cascade)();

  TextColumn get episodeId =>
      text().references(LibraryEpisodes, #id, onDelete: KeyAction.cascade)();

  IntColumn get createdAt => integer()();

  /// JSON list of selected JLPT level names.
  TextColumn get levelsJson => text()();

  /// JSON list of enabled question type names.
  TextColumn get typesJson => text()();

  IntColumn get questionCount => integer()();

  /// Subtitle/clip offset in milliseconds used while generating this quiz.
  IntColumn get subtitleOffsetMs => integer().withDefault(const Constant(0))();

  /// Zero-based ordinal of the source audio stream used for clips.
  IntColumn get audioTrack => integer().withDefault(const Constant(0))();

  /// Full JSON snapshot of the generated questions, including clip paths.
  TextColumn get questionsJson => text()();

  TextColumn get sourceTrackId => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
