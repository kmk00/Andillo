import 'dart:math' as math;

import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/settings/settings_repository.dart';
import 'package:andillo/features/gamification/domain/gamification_models.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

final Provider<GamificationRepository> gamificationRepositoryProvider =
    Provider<GamificationRepository>(
      (ref) => GamificationRepository(ref.watch(appDatabaseProvider)),
    );

/// Local-first store for achievements, coins and cosmetic shop items.
///
/// All awarding methods are idempotent. The coin balance is derived from the
/// append-only `coin_ledger` table, and `ref_id` is a unique event key.
class GamificationRepository {
  GamificationRepository(this._db, {Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  static const _reviewHighWaterKey = 'gamification.reviewHighWaterMark';

  final AppDatabase _db;
  final Uuid _uuid;
  Future<void>? _seedFuture;

  Future<void> ensureSeeded() => _seedFuture ??= _seed();

  Future<void> _seed() async {
    await _db.transaction(() async {
      final now = DateTime.now().millisecondsSinceEpoch;
      for (final definition in builtInAchievements) {
        await _db
            .into(_db.achievements)
            .insertOnConflictUpdate(
              AchievementsCompanion.insert(
                id: definition.id,
                key: definition.key,
                titleKey: definition.titleKey,
                descriptionKey: definition.descriptionKey,
                category: definition.category.name,
                target: definition.target,
                icon: Value(definition.icon),
                coinReward: Value(definition.coinReward),
                sortOrder: Value(definition.sortOrder),
              ),
            );
      }
      for (final item in builtInShopItems) {
        await _db
            .into(_db.shopItems)
            .insertOnConflictUpdate(
              ShopItemsCompanion.insert(
                id: item.id,
                key: item.key,
                titleKey: item.titleKey,
                descriptionKey: item.descriptionKey,
                kind: item.kind.name,
                price: item.price,
                assetPath: item.assetPath,
                sortOrder: Value(item.sortOrder),
                metadataJson: Value(item.metadataJson),
              ),
            );
      }

      // The default mascot is always available; everything else is earned.
      final freeItems = builtInShopItems.where((item) => item.isFree);
      final hasEquippedMascot = await _hasEquippedKindLocked(
        ShopItemKind.mascot,
      );
      for (final item in freeItems) {
        final owned = await (_db.select(
          _db.inventory,
        )..where((table) => table.itemId.equals(item.id))).getSingleOrNull();
        if (owned != null) {
          continue;
        }
        await _db
            .into(_db.inventory)
            .insert(
              InventoryCompanion.insert(
                itemId: item.id,
                acquiredAt: now,
                equipped: Value(!hasEquippedMascot),
              ),
            );
      }
      await _refreshCollectionProgressLocked(now);
    });
  }

  Future<List<AchievementProgress>> listAchievements() async {
    await ensureSeeded();
    final definitions =
        await (_db.select(_db.achievements)..orderBy([
              (table) => OrderingTerm.asc(table.sortOrder),
              (table) => OrderingTerm.asc(table.key),
            ]))
            .get();
    final userRows = await _db.select(_db.userAchievements).get();
    final byId = {for (final row in userRows) row.achievementId: row};
    return definitions
        .map((row) {
          final user = byId[row.id];
          return AchievementProgress(
            definition: _definitionFromRow(row),
            progress: user?.progress ?? 0,
            unlockedAt: user?.unlockedAt == null
                ? null
                : DateTime.fromMillisecondsSinceEpoch(user!.unlockedAt!),
            seen: user?.seen ?? false,
          );
        })
        .toList(growable: false);
  }

  Future<int> coinBalance() async {
    await ensureSeeded();
    return await _coinBalanceLocked();
  }

  Future<List<CoinLedgerRow>> recentCoins({int limit = 20}) async {
    await ensureSeeded();
    return await (_db.select(_db.coinLedger)
          ..orderBy([(table) => OrderingTerm.desc(table.createdAt)])
          ..limit(limit))
        .get();
  }

  Future<List<ShopItemState>> listShopItems() async {
    await ensureSeeded();
    final items =
        await (_db.select(_db.shopItems)..orderBy([
              (table) => OrderingTerm.asc(table.sortOrder),
              (table) => OrderingTerm.asc(table.key),
            ]))
            .get();
    final owned = await _db.select(_db.inventory).get();
    final byId = {for (final row in owned) row.itemId: row};
    return items
        .map((row) {
          final inventory = byId[row.id];
          return ShopItemState(
            definition: _shopItemFromRow(row),
            owned: inventory != null,
            equipped: inventory?.equipped ?? false,
            acquiredAt: inventory == null
                ? null
                : DateTime.fromMillisecondsSinceEpoch(inventory.acquiredAt),
          );
        })
        .toList(growable: false);
  }

  Future<ShopItemState?> equippedItem(ShopItemKind kind) async {
    await ensureSeeded();
    final rows = await _db
        .customSelect(
          '''
SELECT s.*, i.acquired_at, i.equipped
FROM shop_items s
JOIN inventory i ON i.item_id = s.id
WHERE i.equipped = 1 AND s.kind = ?
LIMIT 1
''',
          variables: [Variable.withString(kind.name)],
        )
        .get();
    if (rows.isEmpty) {
      return null;
    }
    final row = rows.single;
    return ShopItemState(
      definition: ShopItemDefinition(
        key: row.read<String>('key'),
        kind: ShopItemKind.fromKey(row.read<String>('kind')),
        price: row.read<int>('price'),
        assetPath: row.read<String>('asset_path'),
        titleKey: row.read<String>('title_key'),
        descriptionKey: row.read<String>('description_key'),
        sortOrder: row.read<int>('sort_order'),
      ),
      owned: true,
      equipped: true,
      acquiredAt: DateTime.fromMillisecondsSinceEpoch(
        row.read<int>('acquired_at'),
      ),
    );
  }

  /// Appends a ledger row unless [refId] was already recorded.
  ///
  /// Returns `true` when a new row was written.
  Future<bool> appendCoin({
    required int amount,
    required CoinReason reason,
    required String refId,
    DateTime? now,
  }) async {
    await ensureSeeded();
    return await _appendCoinLocked(
      amount: amount,
      reason: reason,
      refId: refId,
      createdAt: now ?? DateTime.now(),
    );
  }

  Future<bool> _appendCoinLocked({
    required int amount,
    required CoinReason reason,
    required String refId,
    required DateTime createdAt,
  }) async {
    if (amount == 0) {
      return false;
    }
    final existing = await (_db.select(
      _db.coinLedger,
    )..where((table) => table.refId.equals(refId))).getSingleOrNull();
    if (existing != null) {
      return false;
    }
    await _db
        .into(_db.coinLedger)
        .insert(
          CoinLedgerCompanion.insert(
            id: _uuid.v4(),
            amount: amount,
            reason: reason.name,
            refId: Value(refId),
            createdAt: createdAt.millisecondsSinceEpoch,
          ),
        );
    return true;
  }

  Future<Set<String>> coinRefIds(CoinReason reason) async {
    await ensureSeeded();
    final rows = await (_db.select(
      _db.coinLedger,
    )..where((table) => table.reason.equals(reason.name))).get();
    return rows.map((row) => row.refId).whereType<String>().toSet();
  }

  Future<int> coinTotalForDay(
    CoinReason reason,
    DateTime dayStart,
    DateTime dayEnd,
  ) async {
    await ensureSeeded();
    final row = await _db
        .customSelect(
          'SELECT COALESCE(SUM(amount), 0) AS total FROM coin_ledger '
          'WHERE reason = ? AND created_at >= ? AND created_at < ?',
          variables: [
            Variable.withString(reason.name),
            Variable.withInt(dayStart.millisecondsSinceEpoch),
            Variable.withInt(dayEnd.millisecondsSinceEpoch),
          ],
        )
        .getSingle();
    return row.read<int>('total');
  }

  /// Last lifetime review count that review coins were calculated from.
  ///
  /// Stored in `app_settings` so opening the progress screen with no new
  /// reviews never pays the same milestones again on a later day.
  Future<int> reviewAwardHighWaterMark() async {
    await ensureSeeded();
    final row =
        await (_db.select(_db.appSettings)
              ..where((table) => table.key.equals(_reviewHighWaterKey)))
            .getSingleOrNull();
    return int.tryParse(row?.value ?? '') ?? 0;
  }

  Future<void> setReviewAwardHighWaterMark(int count) async {
    await ensureSeeded();
    await _db
        .into(_db.appSettings)
        .insertOnConflictUpdate(
          AppSettingsCompanion.insert(
            key: _reviewHighWaterKey,
            value: '$count',
            updatedAt: DateTime.now().millisecondsSinceEpoch,
          ),
        );
  }

  Future<int> coinEventCount(CoinReason reason) async {
    await ensureSeeded();
    final row = await _db
        .customSelect(
          'SELECT COUNT(*) AS count FROM coin_ledger WHERE reason = ?',
          variables: [Variable.withString(reason.name)],
        )
        .getSingle();
    return row.read<int>('count');
  }

  /// Updates progress and unlocks the achievement once the target is reached.
  ///
  /// Returns `true` only when this call unlocked the achievement, so callers
  /// can show a celebration toast without repeating it.
  Future<bool> setAchievementProgress(
    String key,
    int progress, {
    DateTime? now,
  }) async {
    await ensureSeeded();
    return await _db.transaction(
      () => _setProgressLocked(key, progress, now: now),
    );
  }

  Future<bool> _setProgressLocked(
    String key,
    int progress, {
    DateTime? now,
  }) async {
    final achievement = await (_db.select(
      _db.achievements,
    )..where((table) => table.key.equals(key))).getSingleOrNull();
    if (achievement == null) {
      return false;
    }
    final existing =
        await (_db.select(_db.userAchievements)
              ..where((table) => table.achievementId.equals(achievement.id)))
            .getSingleOrNull();
    final effective = math.max(existing?.progress ?? 0, progress);
    final milestone = now ?? DateTime.now();
    if (existing?.unlockedAt == null && effective >= achievement.target) {
      await _db
          .into(_db.userAchievements)
          .insertOnConflictUpdate(
            UserAchievementsCompanion.insert(
              achievementId: achievement.id,
              progress: Value(effective),
              unlockedAt: Value(milestone.millisecondsSinceEpoch),
              seen: const Value(false),
            ),
          );
      if (achievement.coinReward > 0) {
        await _appendCoinLocked(
          amount: achievement.coinReward,
          reason: CoinReason.achievement,
          refId: 'achievement:${achievement.key}',
          createdAt: milestone,
        );
      }
      return true;
    }
    if (existing == null) {
      await _db
          .into(_db.userAchievements)
          .insert(
            UserAchievementsCompanion.insert(
              achievementId: achievement.id,
              progress: Value(effective),
            ),
          );
    } else if (effective != existing.progress) {
      await (_db.update(_db.userAchievements)
            ..where((table) => table.achievementId.equals(achievement.id)))
          .write(UserAchievementsCompanion(progress: Value(effective)));
    }
    return false;
  }

  Future<List<AchievementProgress>> unseenUnlocked() async {
    await ensureSeeded();
    final rows =
        await (_db.select(_db.userAchievements)..where(
              (table) =>
                  table.unlockedAt.isNotNull() & table.seen.equals(false),
            ))
            .get();
    if (rows.isEmpty) {
      return const [];
    }
    final achievementRows = await _db.select(_db.achievements).get();
    final byId = {for (final row in achievementRows) row.id: row};
    return rows
        .where((row) => byId.containsKey(row.achievementId))
        .map((row) {
          final achievement = byId[row.achievementId]!;
          return AchievementProgress(
            definition: _definitionFromRow(achievement),
            progress: row.progress,
            unlockedAt: DateTime.fromMillisecondsSinceEpoch(row.unlockedAt!),
          );
        })
        .toList(growable: false);
  }

  Future<void> markAchievementsSeen(Iterable<String> keys) async {
    await ensureSeeded();
    final ids = builtInAchievements
        .where((definition) => keys.contains(definition.key))
        .map((definition) => definition.id)
        .toList(growable: false);
    if (ids.isEmpty) {
      return;
    }
    await (_db.update(_db.userAchievements)
          ..where((table) => table.achievementId.isIn(ids)))
        .write(const UserAchievementsCompanion(seen: Value(true)));
  }

  Future<PurchaseResult> buy(String itemKey, {DateTime? now}) async {
    await ensureSeeded();
    return await _db.transaction(() => _buyLocked(itemKey, now: now));
  }

  Future<PurchaseResult> _buyLocked(String itemKey, {DateTime? now}) async {
    final item = await (_db.select(
      _db.shopItems,
    )..where((table) => table.key.equals(itemKey))).getSingleOrNull();
    if (item == null) {
      return PurchaseResult.notFound;
    }
    final existing = await (_db.select(
      _db.inventory,
    )..where((table) => table.itemId.equals(item.id))).getSingleOrNull();
    if (existing != null) {
      return PurchaseResult.alreadyOwned;
    }
    final balance = await _coinBalanceLocked();
    if (balance < item.price) {
      return PurchaseResult.insufficientCoins;
    }
    final milestone = now ?? DateTime.now();
    if (item.price > 0) {
      await _appendCoinLocked(
        amount: -item.price,
        reason: CoinReason.purchase,
        refId: 'purchase:${item.key}',
        createdAt: milestone,
      );
    }
    await _db
        .into(_db.inventory)
        .insert(
          InventoryCompanion.insert(
            itemId: item.id,
            acquiredAt: milestone.millisecondsSinceEpoch,
          ),
        );
    await _refreshCollectionProgressLocked(milestone.millisecondsSinceEpoch);
    return PurchaseResult.purchased;
  }

  Future<bool> equip(String itemKey, {DateTime? now}) async {
    await ensureSeeded();
    return await _db.transaction(() async {
      final item = await (_db.select(
        _db.shopItems,
      )..where((table) => table.key.equals(itemKey))).getSingleOrNull();
      if (item == null) {
        return false;
      }
      final existing = await (_db.select(
        _db.inventory,
      )..where((table) => table.itemId.equals(item.id))).getSingleOrNull();
      if (existing == null) {
        return false;
      }
      final sameKind = await _db
          .customSelect(
            'SELECT id FROM shop_items WHERE kind = ?',
            variables: [Variable.withString(item.kind)],
          )
          .get();
      final ids = sameKind.map((row) => row.read<String>('id')).toList();
      if (ids.isNotEmpty) {
        await (_db.update(_db.inventory)
              ..where((table) => table.itemId.isIn(ids)))
            .write(const InventoryCompanion(equipped: Value(false)));
      }
      await (_db.update(_db.inventory)
            ..where((table) => table.itemId.equals(item.id)))
          .write(const InventoryCompanion(equipped: Value(true)));
      return true;
    });
  }

  Future<void> refreshCollectionProgress({DateTime? now}) async {
    await ensureSeeded();
    await _refreshCollectionProgressLocked(
      (now ?? DateTime.now()).millisecondsSinceEpoch,
    );
  }

  Future<void> _refreshCollectionProgressLocked(int nowMs) async {
    final row = await _db
        .customSelect(
          'SELECT COUNT(*) AS count FROM inventory i '
          'JOIN shop_items s ON s.id = i.item_id '
          "WHERE s.kind = '${ShopItemKind.mascot.name}'",
        )
        .getSingle();
    await _setProgressLocked(
      AchievementKeys.collector3,
      row.read<int>('count'),
      now: DateTime.fromMillisecondsSinceEpoch(nowMs),
    );
  }

  Future<int> _coinBalanceLocked() async {
    final row = await _db
        .customSelect(
          'SELECT COALESCE(SUM(amount), 0) AS total FROM coin_ledger',
        )
        .getSingle();
    return row.read<int>('total');
  }

  Future<bool> _hasEquippedKindLocked(ShopItemKind kind) async {
    final row = await _db
        .customSelect(
          'SELECT COUNT(*) AS count FROM inventory i '
          'JOIN shop_items s ON s.id = i.item_id '
          'WHERE i.equipped = 1 AND s.kind = ?',
          variables: [Variable.withString(kind.name)],
        )
        .getSingle();
    return row.read<int>('count') > 0;
  }

  AchievementDefinition _definitionFromRow(AchievementRow row) {
    return AchievementDefinition(
      key: row.key,
      category: AchievementCategory.fromKey(row.category),
      target: row.target,
      titleKey: row.titleKey,
      descriptionKey: row.descriptionKey,
      coinReward: row.coinReward,
      icon: row.icon,
      sortOrder: row.sortOrder,
    );
  }

  ShopItemDefinition _shopItemFromRow(ShopItemRow row) {
    return ShopItemDefinition(
      key: row.key,
      kind: ShopItemKind.fromKey(row.kind),
      price: row.price,
      assetPath: row.assetPath,
      titleKey: row.titleKey,
      descriptionKey: row.descriptionKey,
      sortOrder: row.sortOrder,
      metadataJson: row.metadataJson,
    );
  }
}
