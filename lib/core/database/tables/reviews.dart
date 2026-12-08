import 'package:andillo/core/database/tables/cards.dart';
import 'package:drift/drift.dart';

@DataClassName('ReviewRow')
@TableIndex(name: 'idx_reviews_card', columns: {#cardId})
@TableIndex(name: 'idx_reviews_reviewed', columns: {#reviewedAt})
class Reviews extends Table {
  TextColumn get id => text()();

  TextColumn get cardId =>
      text().references(Cards, #id, onDelete: KeyAction.cascade)();

  IntColumn get rating => integer()();

  TextColumn get stateBefore => text()();

  TextColumn get stateAfter => text()();

  IntColumn get dueBefore => integer().nullable()();

  IntColumn get dueAfter => integer()();

  IntColumn get reviewedAt => integer()();

  IntColumn get durationMs => integer().nullable()();

  IntColumn get scheduledDays => integer().withDefault(const Constant(0))();

  IntColumn get elapsedDays => integer().withDefault(const Constant(0))();

  RealColumn get stability => real().nullable()();

  RealColumn get difficulty => real().nullable()();

  TextColumn get fsrsJson => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
