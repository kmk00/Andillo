import 'package:andillo/core/database/tables/achievements.dart';
import 'package:drift/drift.dart';

/// Per-user progress for an achievement. `unlockedAt` is null while locked.
@DataClassName('UserAchievementRow')
@TableIndex(name: 'idx_user_achievements_unlocked', columns: {#unlockedAt})
class UserAchievements extends Table {
  TextColumn get achievementId =>
      text().references(Achievements, #id, onDelete: KeyAction.cascade)();

  IntColumn get progress => integer().withDefault(const Constant(0))();

  IntColumn get unlockedAt => integer().nullable()();

  BoolColumn get seen => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {achievementId};
}
