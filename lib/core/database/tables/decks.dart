import 'package:andillo/core/database/tables/deck_options.dart';
import 'package:drift/drift.dart';

@DataClassName('DeckRow')
@TableIndex(name: 'idx_decks_parent', columns: {#parentId})
@TableIndex(name: 'idx_decks_path', columns: {#path}, unique: true)
class Decks extends Table {
  TextColumn get id => text()();

  TextColumn get parentId =>
      text().nullable().references(Decks, #id, onDelete: KeyAction.cascade)();

  TextColumn get name => text()();

  TextColumn get path => text()();

  TextColumn get optionsId => text().references(DeckOptions, #id)();

  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  TextColumn get backgroundPath => text().nullable()();

  IntColumn get createdAt => integer()();

  IntColumn get updatedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
