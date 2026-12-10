import 'package:drift/drift.dart';

/// Catalogue of achievement definitions shown in the progress screen.
///
/// Rows are seeded from `lib/features/gamification/domain/`. Progress and the
/// unlock timestamp live in the `user_achievements` table.
@DataClassName('AchievementRow')
class Achievements extends Table {
  TextColumn get id => text()();

  TextColumn get key => text().unique()();

  TextColumn get titleKey => text()();

  TextColumn get descriptionKey => text()();

  TextColumn get category => text()();

  IntColumn get target => integer()();

  TextColumn get icon => text().nullable()();

  IntColumn get coinReward => integer().withDefault(const Constant(0))();

  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
