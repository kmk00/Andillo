import 'dart:io';

import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/features/gamification/data/gamification_award_service.dart';
import 'package:andillo/features/gamification/data/gamification_repository.dart';
import 'package:andillo/features/gamification/domain/gamification_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';

void main() {
  late AppDatabase database;
  late GamificationRepository repository;
  late GamificationAwardService awards;
  final now = DateTime(2026, 5, 10, 12);

  setUp(() {
    database = AppDatabase.memory();
    repository = GamificationRepository(database);
    awards = GamificationAwardService(repository, database);
  });

  tearDown(() async {
    await database.close();
  });

  Future<AchievementProgress> achievement(String key) async {
    final items = await repository.listAchievements();
    return items.firstWhere((item) => item.definition.key == key);
  }

  Future<ShopItemState> shopItem(String key) async {
    final items = await repository.listShopItems();
    return items.firstWhere((item) => item.definition.key == key);
  }

  test('seeds achievements, shop and a free equipped mascot', () async {
    final achievements = await repository.listAchievements();
    final shop = await repository.listShopItems();
    final equipped = await repository.equippedItem(ShopItemKind.mascot);

    expect(achievements, hasLength(builtInAchievements.length));
    expect(shop, hasLength(builtInShopItems.length));
    expect(equipped, isNotNull);
    expect(equipped!.definition.key, ShopItemKeys.defaultMascot);
    expect(
      achievements.every((item) => !item.unlocked),
      isTrue,
      reason: 'seeding must not unlock paid achievements',
    );
  });

  test('daily goal awards once per day key and unlocks milestones', () async {
    expect(await awards.recordDailyGoal('2026-05-10', now: now), isTrue);
    expect(await repository.coinBalance(), 20);
    final unlocked = await achievement(AchievementKeys.dailyGoal1);
    final weekly = await achievement(AchievementKeys.dailyGoal7);
    expect(unlocked.unlocked, isTrue);
    expect(unlocked.unlockedAt, now);
    expect(weekly.unlocked, isFalse);
    expect(weekly.progress, 1);

    expect(await awards.recordDailyGoal('2026-05-10', now: now), isFalse);
    expect(await repository.coinBalance(), 20);
  });

  test('review awards are idempotent and capped per day', () async {
    await awards.recordReviews(100, now: now);
    expect(await repository.coinEventCount(CoinReason.review), 10);
    expect(await repository.coinBalance(), 35);
    expect(await repository.reviewAwardHighWaterMark(), 100);
    expect((await achievement(AchievementKeys.reviews100)).unlocked, isTrue);
    expect((await achievement(AchievementKeys.reviews1000)).progress, 100);

    await awards.recordReviews(100, now: now);
    expect(await repository.coinEventCount(CoinReason.review), 10);
    expect(await repository.coinBalance(), 35);

    // Opening the screen on a new day must not re-pay untouched milestones.
    await awards.recordReviews(100, now: now.add(const Duration(days: 1)));
    expect(await repository.coinEventCount(CoinReason.review), 10);
    expect(await repository.coinBalance(), 35);

    final fresh = AppDatabase.memory();
    addTearDown(fresh.close);
    final freshRepository = GamificationRepository(fresh);
    final freshAwards = GamificationAwardService(
      freshRepository,
      fresh,
      dailyReviewCoinCap: 3,
    );
    await freshAwards.recordReviews(100, now: now);
    expect(await freshRepository.coinEventCount(CoinReason.review), 3);
  });

  test('mining progress unlocks only reached milestones', () async {
    await awards.recordMinedCards(50, now: now);
    expect((await achievement(AchievementKeys.firstSteps)).unlocked, isTrue);
    expect((await achievement(AchievementKeys.miner1)).unlocked, isTrue);
    final hundred = await achievement(AchievementKeys.miner100);
    expect(hundred.unlocked, isFalse);
    expect(hundred.progress, 50);
  });

  test('buying spends coins once and equipping is per kind', () async {
    await repository.appendCoin(
      amount: 200,
      reason: CoinReason.bonus,
      refId: 'test:seed',
      now: now,
    );

    final buy = await repository.buy(ShopItemKeys.crocBuddy, now: now);
    expect(buy, PurchaseResult.purchased);
    expect(await repository.coinBalance(), 160);
    expect((await shopItem(ShopItemKeys.crocBuddy)).owned, isTrue);
    expect((await shopItem(ShopItemKeys.crocBuddy)).equipped, isFalse);

    expect(
      await repository.buy(ShopItemKeys.crocBuddy, now: now),
      PurchaseResult.alreadyOwned,
    );
    expect(await repository.coinBalance(), 160);

    expect(await repository.equip(ShopItemKeys.crocBuddy), isTrue);
    final equipped = await repository.equippedItem(ShopItemKind.mascot);
    expect(equipped!.definition.key, ShopItemKeys.crocBuddy);
    expect((await shopItem(ShopItemKeys.defaultMascot)).equipped, isFalse);

    expect(
      await repository.equip(ShopItemKeys.lovePlush),
      isFalse,
      reason: 'unowned items cannot be equipped',
    );
  });

  test('rejects a purchase when the balance is too low', () async {
    expect(
      await repository.buy(ShopItemKeys.crocFrame),
      PurchaseResult.insufficientCoins,
    );
    expect(await repository.coinBalance(), 0);
    expect((await shopItem(ShopItemKeys.crocFrame)).owned, isFalse);
  });

  test('syncs review stats into daily and review achievements', () async {
    await awards.syncFromReviewStats(
      reviewsToday: 50,
      dailyGoal: 50,
      retention: 0.95,
      now: now,
    );

    expect((await achievement(AchievementKeys.dailyGoal1)).unlocked, isTrue);
    expect(
      (await achievement(AchievementKeys.perfectSession)).unlocked,
      isTrue,
    );
    expect(await repository.coinBalance(), 35);
  });

  test('achievements, coins and inventory survive a restart', () async {
    final directory = await Directory.systemTemp.createTemp('andillo-gam-p-');
    final file = File(p.join(directory.path, 'gamification.sqlite'));
    addTearDown(() async {
      if (directory.existsSync()) {
        await directory.delete(recursive: true);
      }
    });

    var persisted = AppDatabase.open(file.path);
    var persistedRepository = GamificationRepository(persisted);
    await persistedRepository.appendCoin(
      amount: 120,
      reason: CoinReason.bonus,
      refId: 'persist:bonus',
    );
    await GamificationAwardService(
      persistedRepository,
      persisted,
    ).recordMinedCards(1, now: now);
    expect(
      await persistedRepository.buy(ShopItemKeys.sleepyYawn, now: now),
      PurchaseResult.purchased,
    );
    expect(await persistedRepository.coinBalance(), 40);
    await persisted.close();

    persisted = AppDatabase.open(file.path);
    persistedRepository = GamificationRepository(persisted);
    addTearDown(persisted.close);
    expect(await persistedRepository.coinBalance(), 40);
    expect(
      (await persistedRepository.listAchievements())
          .firstWhere(
            (item) => item.definition.key == AchievementKeys.firstSteps,
          )
          .unlocked,
      isTrue,
    );
    expect(
      (await persistedRepository.listShopItems())
          .firstWhere((item) => item.definition.key == ShopItemKeys.sleepyYawn)
          .owned,
      isTrue,
    );
  });

  test('migrates a v9 database and keeps gamification data', () async {
    final directory = await Directory.systemTemp.createTemp('andillo-gam-');
    final file = File(p.join(directory.path, 'v9.sqlite'));

    sqlite3.open(file.path)
      ..execute('''
        CREATE TABLE app_settings (
          key TEXT PRIMARY KEY,
          value TEXT NOT NULL,
          updated_at INTEGER NOT NULL
        )
      ''')
      ..execute('PRAGMA user_version = 9')
      ..close();

    final migrated = AppDatabase.open(file.path);
    addTearDown(() async {
      await migrated.close();
      if (directory.existsSync()) {
        await directory.delete(recursive: true);
      }
    });

    expect(migrated.schemaVersion, 11);
    final tables = await migrated.customSelect('''
SELECT name FROM sqlite_master
WHERE type = 'table' AND name IN (
  'achievements',
  'user_achievements',
  'coin_ledger',
  'shop_items',
  'inventory'
)
''').get();
    expect(
      tables.map((row) => row.read<String>('name')),
      containsAll([
        'achievements',
        'user_achievements',
        'coin_ledger',
        'shop_items',
        'inventory',
      ]),
    );

    final migratedRepository = GamificationRepository(migrated);
    await migratedRepository.ensureSeeded();
    await migratedRepository.appendCoin(
      amount: 5,
      reason: CoinReason.bonus,
      refId: 'migration:test',
    );
    expect(await migratedRepository.coinBalance(), 5);
  });
}
