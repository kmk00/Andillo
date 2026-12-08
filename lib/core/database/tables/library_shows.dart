import 'package:drift/drift.dart';

@DataClassName('LibraryShowRow')
@TableIndex(
  name: 'idx_library_shows_anilist',
  columns: {#anilistId},
  unique: true,
)
class LibraryShows extends Table {
  TextColumn get id => text()();

  TextColumn get title => text()();

  TextColumn get titleRomaji => text().nullable()();

  TextColumn get titleNative => text().nullable()();

  IntColumn get anilistId => integer().nullable()();

  TextColumn get coverPath => text().nullable()();

  TextColumn get bannerPath => text().nullable()();

  TextColumn get description => text().nullable()();

  TextColumn get genresJson => text().withDefault(const Constant('[]'))();

  IntColumn get totalEpisodes => integer().nullable()();

  IntColumn get seasonYear => integer().nullable()();

  TextColumn get format => text().nullable()();

  TextColumn get status => text().nullable()();

  TextColumn get metadataJson => text().nullable()();

  IntColumn get createdAt => integer()();

  IntColumn get updatedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
