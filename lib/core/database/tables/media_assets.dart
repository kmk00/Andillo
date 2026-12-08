import 'package:drift/drift.dart';

@DataClassName('MediaAssetRow')
@TableIndex(name: 'idx_media_kind', columns: {#kind})
class MediaAssets extends Table {
  TextColumn get id => text()();

  TextColumn get sha256 => text().unique()();

  TextColumn get kind => text()();

  TextColumn get mime => text()();

  TextColumn get relativePath => text()();

  IntColumn get bytes => integer()();

  IntColumn get width => integer().nullable()();

  IntColumn get height => integer().nullable()();

  IntColumn get durationMs => integer().nullable()();

  IntColumn get refCount => integer().withDefault(const Constant(0))();

  IntColumn get createdAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
