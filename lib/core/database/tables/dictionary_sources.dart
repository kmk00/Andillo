import 'package:drift/drift.dart';

@DataClassName('DictionarySourceRow')
@TableIndex(
  name: 'idx_dictionary_sources_enabled_priority',
  columns: {#enabled, #priority},
)
class DictionarySources extends Table {
  TextColumn get id => text()();

  TextColumn get name => text()();

  IntColumn get formatVersion => integer()();

  TextColumn get revision => text().nullable()();

  IntColumn get priority => integer().withDefault(const Constant(0))();

  BoolColumn get enabled => boolean().withDefault(const Constant(true))();

  IntColumn get termCount => integer().withDefault(const Constant(0))();

  IntColumn get kanjiCount => integer().withDefault(const Constant(0))();

  IntColumn get importedAt => integer()();

  TextColumn get metaJson => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
