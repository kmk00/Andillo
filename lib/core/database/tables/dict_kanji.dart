import 'package:andillo/core/database/tables/dictionary_sources.dart';
import 'package:drift/drift.dart';

@DataClassName('DictKanjiRow')
@TableIndex(name: 'idx_dict_kanji_character', columns: {#character})
@TableIndex(
  name: 'idx_dict_kanji_source_character',
  columns: {#sourceId, #character},
  unique: true,
)
class DictKanji extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get sourceId =>
      text().references(DictionarySources, #id, onDelete: KeyAction.cascade)();

  TextColumn get character => text()();

  TextColumn get onyomiJson => text().nullable()();

  TextColumn get kunyomiJson => text().nullable()();

  TextColumn get tags => text().nullable()();

  TextColumn get meaningsJson => text().nullable()();

  TextColumn get statsJson => text().nullable()();
}
