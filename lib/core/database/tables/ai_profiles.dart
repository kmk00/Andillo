import 'package:drift/drift.dart';

@DataClassName('AiProfileRow')
class AiProfiles extends Table {
  TextColumn get id => text()();

  TextColumn get name => text()();

  TextColumn get provider => text()();

  TextColumn get baseUrl => text()();

  TextColumn get model => text()();

  TextColumn get keyRef => text().nullable()();

  TextColumn get paramsJson => text().nullable()();

  BoolColumn get enabled => boolean().withDefault(const Constant(true))();

  IntColumn get createdAt => integer()();

  IntColumn get updatedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
