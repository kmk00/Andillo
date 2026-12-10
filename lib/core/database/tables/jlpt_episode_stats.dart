import 'package:andillo/core/database/tables/library_episodes.dart';
import 'package:andillo/core/database/tables/library_shows.dart';
import 'package:drift/drift.dart';

@DataClassName('JlptEpisodeStatsRow')
class JlptEpisodeStats extends Table {
  TextColumn get episodeId =>
      text().references(LibraryEpisodes, #id, onDelete: KeyAction.cascade)();

  TextColumn get showId =>
      text().references(LibraryShows, #id, onDelete: KeyAction.cascade)();

  TextColumn get trackId => text().nullable()();

  IntColumn get computedAt => integer()();

  RealColumn get difficultyScore => real()();

  TextColumn get difficultyLabel => text()();

  IntColumn get totalUnique => integer()();

  IntColumn get knownUnique => integer()();

  IntColumn get totalOccurrences => integer()();

  TextColumn get levelsJson => text()();

  @override
  Set<Column<Object>> get primaryKey => {episodeId};
}
