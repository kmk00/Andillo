import 'package:andillo/core/database/tables/library_shows.dart';
import 'package:drift/drift.dart';

@DataClassName('JlptShowStatsRow')
class JlptShowStats extends Table {
  TextColumn get showId =>
      text().references(LibraryShows, #id, onDelete: KeyAction.cascade)();

  IntColumn get computedAt => integer()();

  RealColumn get difficultyScore => real()();

  TextColumn get difficultyLabel => text()();

  IntColumn get totalUnique => integer()();

  IntColumn get knownUnique => integer()();

  IntColumn get totalOccurrences => integer()();

  IntColumn get episodeCount => integer()();

  TextColumn get levelsJson => text()();

  @override
  Set<Column<Object>> get primaryKey => {showId};
}
