import 'package:andillo/core/database/tables/dictionary_sources.dart';
import 'package:drift/drift.dart';

@DataClassName('DictTermRow')
@TableIndex(name: 'idx_dict_terms_expression', columns: {#expression})
@TableIndex(name: 'idx_dict_terms_reading', columns: {#reading})
@TableIndex(
  name: 'idx_dict_terms_expr_source',
  columns: {#expression, #sourceId},
)
class DictTerms extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get sourceId =>
      text().references(DictionarySources, #id, onDelete: KeyAction.cascade)();

  TextColumn get expression => text()();

  TextColumn get reading => text().nullable()();

  TextColumn get definitionTags => text().nullable()();

  TextColumn get rules => text().nullable()();

  IntColumn get score => integer().withDefault(const Constant(0))();

  TextColumn get glossaryJson => text()();

  IntColumn get sequence => integer().nullable()();

  TextColumn get termTags => text().nullable()();

  TextColumn get frequencyJson => text().nullable()();

  TextColumn get pitchJson => text().nullable()();
}
