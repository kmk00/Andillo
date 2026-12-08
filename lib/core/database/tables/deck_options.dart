import 'package:drift/drift.dart';

@DataClassName('DeckOptionsRow')
class DeckOptions extends Table {
  TextColumn get id => text()();

  TextColumn get name => text()();

  IntColumn get newPerDay => integer().withDefault(const Constant(20))();

  IntColumn get reviewsPerDay => integer().withDefault(const Constant(200))();

  TextColumn get learningSteps =>
      text().withDefault(const Constant('1m,10m'))();

  TextColumn get relearningSteps => text().withDefault(const Constant('10m'))();

  RealColumn get desiredRetention => real().withDefault(const Constant(0.90))();

  IntColumn get maximumIntervalDays =>
      integer().withDefault(const Constant(36500))();

  TextColumn get fsrsParamsJson => text().nullable()();

  IntColumn get leechThreshold => integer().withDefault(const Constant(8))();

  BoolColumn get burySiblings => boolean().withDefault(const Constant(false))();

  TextColumn get newOrder => text().withDefault(const Constant('source'))();

  IntColumn get createdAt => integer()();

  IntColumn get updatedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
