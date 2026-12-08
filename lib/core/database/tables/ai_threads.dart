import 'package:andillo/core/database/tables/library_episodes.dart';
import 'package:andillo/core/database/tables/subtitle_lines.dart';
import 'package:drift/drift.dart';

@DataClassName('AiThreadRow')
@TableIndex(name: 'idx_ai_threads_line', columns: {#lineId})
class AiThreads extends Table {
  TextColumn get id => text()();

  TextColumn get episodeId => text().nullable().references(
    LibraryEpisodes,
    #id,
    onDelete: KeyAction.setNull,
  )();

  IntColumn get lineId => integer().nullable().references(
    SubtitleLines,
    #id,
    onDelete: KeyAction.setNull,
  )();

  TextColumn get action => text().nullable()();

  TextColumn get title => text().nullable()();

  IntColumn get createdAt => integer()();

  IntColumn get updatedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
