import 'package:andillo/core/database/tables/library_shows.dart';
import 'package:drift/drift.dart';

@DataClassName('LibraryEpisodeRow')
@TableIndex(name: 'idx_library_episodes_show', columns: {#showId})
@TableIndex(
  name: 'idx_library_episodes_show_number',
  columns: {#showId, #number},
  unique: true,
)
class LibraryEpisodes extends Table {
  TextColumn get id => text()();

  TextColumn get showId =>
      text().references(LibraryShows, #id, onDelete: KeyAction.cascade)();

  RealColumn get number => real().nullable()();

  TextColumn get title => text().nullable()();

  TextColumn get videoPath => text()();

  TextColumn get videoHash => text().nullable()();

  TextColumn get thumbnailPath => text().nullable()();

  IntColumn get durationMs => integer().nullable()();

  IntColumn get lastPositionMs => integer().withDefault(const Constant(0))();

  IntColumn get watchedMs => integer().withDefault(const Constant(0))();

  BoolColumn get finished => boolean().withDefault(const Constant(false))();

  IntColumn get addedAt => integer()();

  IntColumn get updatedAt => integer()();

  TextColumn get metadataJson => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
