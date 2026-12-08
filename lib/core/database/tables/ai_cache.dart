import 'package:drift/drift.dart';

@DataClassName('AiCacheRow')
@TableIndex(name: 'idx_ai_cache_expires', columns: {#expiresAt})
class AiCache extends Table {
  TextColumn get cacheKey => text()();

  TextColumn get response => text()();

  IntColumn get createdAt => integer()();

  IntColumn get expiresAt => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {cacheKey};
}
