/// Domain models and the built-in content for the gamification layer.
///
/// Content is seeded into the database so achievements and shop items can be
/// extended later without code changes to the UI.
library;

/// Coins are only ever spent on cosmetics.
enum CoinReason { dailyGoal, review, achievement, purchase, bonus }

enum AchievementCategory {
  start,
  discipline,
  review,
  mining,
  lexicon,
  immersion,
  comeback,
  collection;

  static AchievementCategory fromKey(String key) {
    return values.firstWhere(
      (category) => category.name == key,
      orElse: () => AchievementCategory.start,
    );
  }
}

class AchievementDefinition {
  const AchievementDefinition({
    required this.key,
    required this.category,
    required this.target,
    required this.titleKey,
    required this.descriptionKey,
    required this.sortOrder,
    this.coinReward = 0,
    this.icon,
  });

  final String key;
  final AchievementCategory category;
  final int target;
  final String titleKey;
  final String descriptionKey;
  final int coinReward;
  final String? icon;
  final int sortOrder;

  String get id => key;
}

class AchievementProgress {
  const AchievementProgress({
    required this.definition,
    required this.progress,
    this.unlockedAt,
    this.seen = false,
  });

  final AchievementDefinition definition;
  final int progress;
  final DateTime? unlockedAt;
  final bool seen;

  bool get unlocked => unlockedAt != null;

  int get clampedProgress => progress.clamp(0, definition.target);

  double get ratio {
    if (definition.target <= 0) {
      return 1;
    }
    return (progress / definition.target).clamp(0.0, 1.0);
  }
}

enum ShopItemKind {
  mascot,
  background,
  frame;

  static ShopItemKind fromKey(String key) {
    return values.firstWhere(
      (kind) => kind.name == key,
      orElse: () => ShopItemKind.mascot,
    );
  }
}

class ShopItemDefinition {
  const ShopItemDefinition({
    required this.key,
    required this.kind,
    required this.price,
    required this.assetPath,
    required this.titleKey,
    required this.descriptionKey,
    required this.sortOrder,
    this.metadataJson = '{}',
  });

  final String key;
  final ShopItemKind kind;
  final int price;
  final String assetPath;
  final String titleKey;
  final String descriptionKey;
  final int sortOrder;
  final String metadataJson;

  String get id => key;

  bool get isFree => price <= 0;
}

class ShopItemState {
  const ShopItemState({
    required this.definition,
    required this.owned,
    required this.equipped,
    this.acquiredAt,
  });

  final ShopItemDefinition definition;
  final bool owned;
  final bool equipped;
  final DateTime? acquiredAt;
}

enum PurchaseResult { purchased, alreadyOwned, insufficientCoins, notFound }

/// Stable keys shared by the award service and the UI.
abstract final class AchievementKeys {
  static const firstSteps = 'first_steps';
  static const dailyGoal1 = 'daily_goal_1';
  static const dailyGoal7 = 'daily_goal_7';
  static const dailyGoal30 = 'daily_goal_30';
  static const streak7 = 'streak_7';
  static const streak30 = 'streak_30';
  static const reviews100 = 'reviews_100';
  static const reviews1000 = 'reviews_1000';
  static const reviews5000 = 'reviews_5000';
  static const miner1 = 'miner_1';
  static const miner100 = 'miner_100';
  static const miner500 = 'miner_500';
  static const lexicon100 = 'lexicon_100';
  static const lexicon500 = 'lexicon_500';
  static const immersion1 = 'immersion_1';
  static const immersion10 = 'immersion_10';
  static const comeback = 'comeback';
  static const collector3 = 'collector_3';
  static const perfectSession = 'perfect_session';
}

abstract final class ShopItemKeys {
  static const defaultMascot = 'mascot_croc_default';
  static const crocFrame = 'frame_croc_gold';
  static const crocBuddy = 'mascot_croc_buddy';
  static const happyStar = 'mascot_happy_star';
  static const lovePlush = 'mascot_love_plush';
  static const approvalShades = 'mascot_approval_shades';
  static const shyPeek = 'mascot_shy_peek';
  static const sleepyYawn = 'mascot_sleepy_yawn';
}

const builtInAchievements = <AchievementDefinition>[
  AchievementDefinition(
    key: AchievementKeys.firstSteps,
    category: AchievementCategory.start,
    target: 1,
    titleKey: 'achievementFirstStepsTitle',
    descriptionKey: 'achievementFirstStepsDesc',
    coinReward: 10,
    icon: 'sparkles',
    sortOrder: 0,
  ),
  AchievementDefinition(
    key: AchievementKeys.dailyGoal1,
    category: AchievementCategory.discipline,
    target: 1,
    titleKey: 'achievementDailyGoalOneTitle',
    descriptionKey: 'achievementDailyGoalOneDesc',
    coinReward: 10,
    icon: 'calendar',
    sortOrder: 10,
  ),
  AchievementDefinition(
    key: AchievementKeys.dailyGoal7,
    category: AchievementCategory.discipline,
    target: 7,
    titleKey: 'achievementDailyGoalSevenTitle',
    descriptionKey: 'achievementDailyGoalSevenDesc',
    coinReward: 30,
    icon: 'calendar',
    sortOrder: 11,
  ),
  AchievementDefinition(
    key: AchievementKeys.dailyGoal30,
    category: AchievementCategory.discipline,
    target: 30,
    titleKey: 'achievementDailyGoalThirtyTitle',
    descriptionKey: 'achievementDailyGoalThirtyDesc',
    coinReward: 100,
    icon: 'calendar',
    sortOrder: 12,
  ),
  AchievementDefinition(
    key: AchievementKeys.streak7,
    category: AchievementCategory.discipline,
    target: 7,
    titleKey: 'achievementStreakSevenTitle',
    descriptionKey: 'achievementStreakSevenDesc',
    coinReward: 50,
    icon: 'flame',
    sortOrder: 13,
  ),
  AchievementDefinition(
    key: AchievementKeys.streak30,
    category: AchievementCategory.discipline,
    target: 30,
    titleKey: 'achievementStreakThirtyTitle',
    descriptionKey: 'achievementStreakThirtyDesc',
    coinReward: 150,
    icon: 'flame',
    sortOrder: 14,
  ),
  AchievementDefinition(
    key: AchievementKeys.reviews100,
    category: AchievementCategory.review,
    target: 100,
    titleKey: 'achievementReviewsHundredTitle',
    descriptionKey: 'achievementReviewsHundredDesc',
    coinReward: 25,
    icon: 'refresh',
    sortOrder: 20,
  ),
  AchievementDefinition(
    key: AchievementKeys.reviews1000,
    category: AchievementCategory.review,
    target: 1000,
    titleKey: 'achievementReviewsThousandTitle',
    descriptionKey: 'achievementReviewsThousandDesc',
    coinReward: 75,
    icon: 'refresh',
    sortOrder: 21,
  ),
  AchievementDefinition(
    key: AchievementKeys.reviews5000,
    category: AchievementCategory.review,
    target: 5000,
    titleKey: 'achievementReviewsFiveThousandTitle',
    descriptionKey: 'achievementReviewsFiveThousandDesc',
    coinReward: 200,
    icon: 'refresh',
    sortOrder: 22,
  ),
  AchievementDefinition(
    key: AchievementKeys.miner1,
    category: AchievementCategory.mining,
    target: 1,
    titleKey: 'achievementMinerOneTitle',
    descriptionKey: 'achievementMinerOneDesc',
    coinReward: 10,
    icon: 'pickaxe',
    sortOrder: 30,
  ),
  AchievementDefinition(
    key: AchievementKeys.miner100,
    category: AchievementCategory.mining,
    target: 100,
    titleKey: 'achievementMinerHundredTitle',
    descriptionKey: 'achievementMinerHundredDesc',
    coinReward: 50,
    icon: 'pickaxe',
    sortOrder: 31,
  ),
  AchievementDefinition(
    key: AchievementKeys.miner500,
    category: AchievementCategory.mining,
    target: 500,
    titleKey: 'achievementMinerFiveHundredTitle',
    descriptionKey: 'achievementMinerFiveHundredDesc',
    coinReward: 100,
    icon: 'pickaxe',
    sortOrder: 32,
  ),
  AchievementDefinition(
    key: AchievementKeys.lexicon100,
    category: AchievementCategory.lexicon,
    target: 100,
    titleKey: 'achievementLexiconHundredTitle',
    descriptionKey: 'achievementLexiconHundredDesc',
    coinReward: 25,
    icon: 'book',
    sortOrder: 40,
  ),
  AchievementDefinition(
    key: AchievementKeys.lexicon500,
    category: AchievementCategory.lexicon,
    target: 500,
    titleKey: 'achievementLexiconFiveHundredTitle',
    descriptionKey: 'achievementLexiconFiveHundredDesc',
    coinReward: 75,
    icon: 'book',
    sortOrder: 41,
  ),
  AchievementDefinition(
    key: AchievementKeys.immersion1,
    category: AchievementCategory.immersion,
    target: 1,
    titleKey: 'achievementImmersionOneTitle',
    descriptionKey: 'achievementImmersionOneDesc',
    coinReward: 15,
    icon: 'tv',
    sortOrder: 50,
  ),
  AchievementDefinition(
    key: AchievementKeys.immersion10,
    category: AchievementCategory.immersion,
    target: 10,
    titleKey: 'achievementImmersionTenTitle',
    descriptionKey: 'achievementImmersionTenDesc',
    coinReward: 50,
    icon: 'tv',
    sortOrder: 51,
  ),
  AchievementDefinition(
    key: AchievementKeys.comeback,
    category: AchievementCategory.comeback,
    target: 1,
    titleKey: 'achievementComebackTitle',
    descriptionKey: 'achievementComebackDesc',
    coinReward: 25,
    icon: 'heart',
    sortOrder: 60,
  ),
  AchievementDefinition(
    key: AchievementKeys.collector3,
    category: AchievementCategory.collection,
    target: 3,
    titleKey: 'achievementCollectorThreeTitle',
    descriptionKey: 'achievementCollectorThreeDesc',
    coinReward: 30,
    icon: 'images',
    sortOrder: 70,
  ),
  AchievementDefinition(
    key: AchievementKeys.perfectSession,
    category: AchievementCategory.review,
    target: 1,
    titleKey: 'achievementPerfectSessionTitle',
    descriptionKey: 'achievementPerfectSessionDesc',
    coinReward: 15,
    icon: 'star',
    sortOrder: 23,
  ),
];

const builtInShopItems = <ShopItemDefinition>[
  ShopItemDefinition(
    key: ShopItemKeys.defaultMascot,
    kind: ShopItemKind.mascot,
    price: 0,
    assetPath: 'assets/images/croc_mascot.png',
    titleKey: 'shopItemDefaultMascotTitle',
    descriptionKey: 'shopItemDefaultMascotDesc',
    sortOrder: 0,
  ),
  ShopItemDefinition(
    key: ShopItemKeys.crocBuddy,
    kind: ShopItemKind.mascot,
    price: 40,
    assetPath: 'assets/images/croc_buddy.png',
    titleKey: 'shopItemCrocBuddyTitle',
    descriptionKey: 'shopItemCrocBuddyDesc',
    sortOrder: 10,
  ),
  ShopItemDefinition(
    key: ShopItemKeys.happyStar,
    kind: ShopItemKind.mascot,
    price: 50,
    assetPath: 'assets/images/stickers/02_happy/19.png',
    titleKey: 'shopItemHappyStarTitle',
    descriptionKey: 'shopItemHappyStarDesc',
    sortOrder: 20,
  ),
  ShopItemDefinition(
    key: ShopItemKeys.lovePlush,
    kind: ShopItemKind.mascot,
    price: 60,
    assetPath: 'assets/images/stickers/03_love/13.png',
    titleKey: 'shopItemLovePlushTitle',
    descriptionKey: 'shopItemLovePlushDesc',
    sortOrder: 30,
  ),
  ShopItemDefinition(
    key: ShopItemKeys.approvalShades,
    kind: ShopItemKind.mascot,
    price: 80,
    assetPath: 'assets/images/stickers/04_approval/40.png',
    titleKey: 'shopItemApprovalShadesTitle',
    descriptionKey: 'shopItemApprovalShadesDesc',
    sortOrder: 40,
  ),
  ShopItemDefinition(
    key: ShopItemKeys.shyPeek,
    kind: ShopItemKind.mascot,
    price: 70,
    assetPath: 'assets/images/stickers/06_shy/16.png',
    titleKey: 'shopItemShyPeekTitle',
    descriptionKey: 'shopItemShyPeekDesc',
    sortOrder: 50,
  ),
  ShopItemDefinition(
    key: ShopItemKeys.sleepyYawn,
    kind: ShopItemKind.mascot,
    price: 100,
    assetPath: 'assets/images/stickers/10_sleepy/18.png',
    titleKey: 'shopItemSleepyYawnTitle',
    descriptionKey: 'shopItemSleepyYawnDesc',
    sortOrder: 60,
  ),
  ShopItemDefinition(
    key: ShopItemKeys.crocFrame,
    kind: ShopItemKind.frame,
    price: 120,
    assetPath: 'assets/images/croc_frame.png',
    titleKey: 'shopItemCrocFrameTitle',
    descriptionKey: 'shopItemCrocFrameDesc',
    sortOrder: 70,
  ),
];
