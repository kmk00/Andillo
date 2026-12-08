import 'package:andillo/core/database/tables/notes.dart';
import 'package:drift/drift.dart';

@DataClassName('MediaJobRow')
@TableIndex(name: 'idx_media_jobs_status', columns: {#status})
class MediaJobs extends Table {
  TextColumn get id => text()();

  TextColumn get noteId =>
      text().nullable().references(Notes, #id, onDelete: KeyAction.cascade)();

  TextColumn get kind => text()();

  TextColumn get status => text().withDefault(const Constant('pending'))();

  RealColumn get progress => real().withDefault(const Constant(0))();

  IntColumn get attempts => integer().withDefault(const Constant(0))();

  TextColumn get error => text().nullable()();

  TextColumn get payloadJson => text()();

  IntColumn get createdAt => integer()();

  IntColumn get startedAt => integer().nullable()();

  IntColumn get finishedAt => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
