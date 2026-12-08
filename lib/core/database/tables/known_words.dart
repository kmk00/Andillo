import 'package:drift/drift.dart';

@DataClassName('KnownWordRow')
@TableIndex(
  name: 'idx_known_words_expression_reading',
  columns: {#expression, #reading},
  unique: true,
)
class KnownWords extends Table {
  TextColumn get id => text()();

  TextColumn get expression => text()();

  TextColumn get reading => text().nullable()();

  TextColumn get source => text().withDefault(const Constant('manual'))();

  IntColumn get createdAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
