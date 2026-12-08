import 'package:drift/drift.dart';

@DataClassName('SavedFilterRow')
class SavedFilters extends Table {
  TextColumn get id => text()();

  TextColumn get name => text()();

  TextColumn get queryJson => text()();

  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  IntColumn get createdAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
