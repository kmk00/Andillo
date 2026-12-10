import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/theme/theme_extensions.dart';
import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/features/gamification/data/gamification_award_service.dart';
import 'package:andillo/features/gamification/data/gamification_repository.dart';
import 'package:andillo/features/gamification/domain/gamification_models.dart';
import 'package:andillo/features/gamification/presentation/unlock_toast.dart';
import 'package:andillo/features/review/data/review_repository.dart';
import 'package:andillo/features/settings/data/preferences_repository.dart';
import 'package:andillo/features/settings/domain/app_preferences.dart';
import 'package:andillo/shared/background/banner_backdrop.dart';
import 'package:andillo/shared/widgets/glass_surface.dart';
import 'package:andillo/shared/widgets/home_button.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class ProgressScreen extends ConsumerStatefulWidget {
  const ProgressScreen({super.key});

  static const screenKey = ValueKey<String>('progress-screen');
  static const balanceKey = ValueKey<String>('progress-balance');

  @override
  ConsumerState<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends ConsumerState<ProgressScreen> {
  var _loading = true;
  var _balance = 0;
  var _achievements = <AchievementProgress>[];
  var _coins = <CoinLedgerRow>[];
  var _shop = <ShopItemState>[];
  ShopItemState? _equippedMascot;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load({bool sync = true, bool showToasts = true}) async {
    final repository = ref.read(gamificationRepositoryProvider);
    if (sync) {
      final stats = await ref.read(reviewRepositoryProvider).getStats();
      final preferences = await ref
          .read(appPreferencesProvider.future)
          .catchError((Object _) => const AppPreferences());
      await ref
          .read(gamificationAwardServiceProvider)
          .syncFromReviewStats(
            reviewsToday: stats.reviewsToday,
            dailyGoal: preferences.dailyGoal,
            retention: stats.retention,
            cutoverHour: preferences.dayCutoverHour,
          );
    }

    final achievements = await repository.listAchievements();
    final balance = await repository.coinBalance();
    final coins = await repository.recentCoins();
    final shop = await repository.listShopItems();
    final equipped = await repository.equippedItem(ShopItemKind.mascot);
    final unseen = showToasts
        ? await repository.unseenUnlocked()
        : const <AchievementProgress>[];
    if (unseen.isNotEmpty) {
      await repository.markAchievementsSeen(
        unseen.map((item) => item.definition.key),
      );
    }
    if (!mounted) {
      return;
    }
    setState(() {
      _achievements = achievements;
      _balance = balance;
      _coins = coins;
      _shop = shop;
      _equippedMascot = equipped;
      _loading = false;
    });
    if (unseen.isNotEmpty) {
      final l10n = AppLocalizations.of(context);
      final first = unseen.first;
      showAchievementUnlockedToast(
        context,
        title: l10n.progressUnlockToastTitle,
        message: l10n.progressUnlockToastBody(
          _achievementTitle(l10n, first.definition.titleKey),
          first.definition.coinReward,
        ),
        coins: first.definition.coinReward,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BannerScaffold(
      key: ProgressScreen.screenKey,
      appBar: AppBar(
        title: Text(l10n.progressTitle),
        actions: const [HomeButton()],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : DefaultTabController(
              length: 4,
              child: Column(
                children: [
                  _Header(
                    balance: _balance,
                    equipped: _equippedMascot,
                    achievements: _achievements,
                  ),
                  TabBar(
                    isScrollable: true,
                    tabAlignment: TabAlignment.center,
                    tabs: [
                      Tab(
                        icon: const Icon(Icons.emoji_events_outlined),
                        text: l10n.progressTabAchievements,
                      ),
                      Tab(
                        icon: const Icon(Icons.account_balance_wallet_outlined),
                        text: l10n.progressTabWallet,
                      ),
                      Tab(
                        icon: const Icon(Icons.photo_library_outlined),
                        text: l10n.progressTabGallery,
                      ),
                      Tab(
                        icon: const Icon(Icons.storefront_outlined),
                        text: l10n.progressTabShop,
                      ),
                    ],
                  ),
                  Expanded(
                    child: TabBarView(
                      children: [
                        _AchievementsTab(achievements: _achievements),
                        _WalletTab(coins: _coins, balance: _balance),
                        _GalleryTab(items: _shop, onEquip: _equip),
                        _ShopTab(
                          items: _shop,
                          balance: _balance,
                          onBuy: _buy,
                          onEquip: _equip,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Future<void> _buy(ShopItemState item) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.progressShopConfirmTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _ShopArt(assetPath: item.definition.assetPath, height: 160),
            const SizedBox(height: 16),
            Text(
              l10n.progressShopConfirmBody(
                _shopItemTitle(l10n, item.definition.titleKey),
                item.definition.price,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.progressShopCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.progressShopConfirmBuy),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) {
      return;
    }
    final result = await ref
        .read(gamificationRepositoryProvider)
        .buy(item.definition.key);
    if (!mounted) {
      return;
    }
    final message = switch (result) {
      PurchaseResult.purchased => l10n.progressShopPurchased,
      PurchaseResult.alreadyOwned => l10n.progressShopAlreadyOwned,
      PurchaseResult.insufficientCoins => l10n.progressShopInsufficient,
      PurchaseResult.notFound => l10n.progressShopNotFound,
    };
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
    if (result == PurchaseResult.purchased) {
      await _load(sync: false, showToasts: false);
    }
  }

  Future<void> _equip(ShopItemState item) async {
    final l10n = AppLocalizations.of(context);
    final equipped = await ref
        .read(gamificationRepositoryProvider)
        .equip(item.definition.key);
    if (!equipped || !mounted) {
      return;
    }
    showAchievementUnlockedToast(
      context,
      title: l10n.progressShopEquippedToast(
        _shopItemTitle(l10n, item.definition.titleKey),
      ),
      coins: 0,
    );
    await _load(sync: false, showToasts: false);
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.balance,
    required this.equipped,
    required this.achievements,
  });

  final int balance;
  final ShopItemState? equipped;
  final List<AchievementProgress> achievements;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.andillo;
    final theme = Theme.of(context);
    final unlocked = achievements.where((item) => item.unlocked).length;

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1040),
          child: GlassSurface(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                if (equipped != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AndilloRadii.md),
                    child: Image.asset(
                      equipped!.definition.assetPath,
                      width: 72,
                      height: 72,
                      fit: BoxFit.contain,
                    ),
                  )
                else
                  const Icon(Icons.photo_library_outlined, size: 48),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.progressCoinsBalance(balance),
                        key: ProgressScreen.balanceKey,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: colors.amber,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.progressUnlockedCount(
                          unlocked,
                          achievements.length,
                        ),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.monetization_on_outlined, color: colors.amber),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AchievementsTab extends StatelessWidget {
  const _AchievementsTab({required this.achievements});

  final List<AchievementProgress> achievements;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.andillo;
    final theme = Theme.of(context);
    if (achievements.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(l10n.progressEmptyAchievements),
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(24),
      itemCount: achievements.length,
      separatorBuilder: (context, index) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final item = achievements[index];
        final definition = item.definition;
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1040),
            child: GlassSurface(
              padding: const EdgeInsets.all(14),
              borderColor: item.unlocked
                  ? colors.amber.withValues(alpha: 0.5)
                  : null,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: item.unlocked
                          ? colors.amber.withValues(alpha: 0.16)
                          : colors.surfaceAlt,
                      borderRadius: BorderRadius.circular(AndilloRadii.md),
                    ),
                    child: Icon(
                      _achievementIcon(definition.icon),
                      color: item.unlocked ? colors.amber : colors.textFaint,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                _achievementTitle(l10n, definition.titleKey),
                                style: theme.textTheme.titleSmall,
                              ),
                            ),
                            _Badge(
                              label: item.unlocked
                                  ? l10n.progressUnlocked
                                  : l10n.progressLocked,
                              color: item.unlocked ? colors.amber : null,
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _achievementDescription(
                            l10n,
                            definition.descriptionKey,
                          ),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.textMuted,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: item.ratio,
                            minHeight: 6,
                            backgroundColor: colors.surfaceAlt,
                            color: item.unlocked
                                ? colors.amber
                                : colors.primary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Text(
                              l10n.progressAchievementProgress(
                                item.clampedProgress,
                                definition.target,
                              ),
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: colors.textFaint,
                              ),
                            ),
                            const Spacer(),
                            if (definition.coinReward > 0)
                              Text(
                                '+${definition.coinReward}',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: colors.amber,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _WalletTab extends StatelessWidget {
  const _WalletTab({required this.coins, required this.balance});

  final List<CoinLedgerRow> coins;
  final int balance;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.andillo;
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1040),
            child: GlassSurface(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Icon(
                    Icons.account_balance_wallet_outlined,
                    size: 40,
                    color: colors.amber,
                  ),
                  const SizedBox(width: 16),
                  Text(
                    l10n.progressCoinsBalance(balance),
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: colors.amber,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(l10n.progressWalletRecent, style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        if (coins.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Text(
              l10n.progressWalletEmpty,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.textMuted,
              ),
            ),
          )
        else
          for (final entry in coins)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: GlassSurface(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _reasonLabel(l10n, entry.reason),
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                    Text(
                      entry.amount >= 0
                          ? '+${entry.amount}'
                          : '${entry.amount}',
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: entry.amount >= 0
                            ? colors.primary
                            : colors.coral,
                      ),
                    ),
                  ],
                ),
              ),
            ),
      ],
    );
  }
}

class _GalleryTab extends StatelessWidget {
  const _GalleryTab({required this.items, required this.onEquip});

  final List<ShopItemState> items;
  final Future<void> Function(ShopItemState item) onEquip;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.andillo;
    final theme = Theme.of(context);
    return GridView.builder(
      padding: const EdgeInsets.all(24),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 240,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.82,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        final definition = item.definition;
        return GlassSurface(
          padding: const EdgeInsets.all(12),
          borderColor: item.equipped
              ? colors.amber.withValues(alpha: 0.6)
              : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Opacity(
                      opacity: item.owned ? 1 : 0.35,
                      child: _ShopArt(
                        assetPath: definition.assetPath,
                        height: 140,
                      ),
                    ),
                    if (!item.owned)
                      Center(
                        child: Icon(
                          Icons.lock_outline,
                          size: 36,
                          color: colors.textMuted,
                        ),
                      ),
                    if (item.equipped)
                      Align(
                        alignment: Alignment.topRight,
                        child: _Badge(
                          label: l10n.progressGalleryEquipped,
                          color: colors.amber,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _shopItemTitle(l10n, definition.titleKey),
                style: theme.textTheme.titleSmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                item.owned
                    ? _shopItemDescription(l10n, definition.descriptionKey)
                    : l10n.progressGalleryLockedCondition(definition.price),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colors.textMuted,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (item.owned && !item.equipped)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => onEquip(item),
                    child: Text(l10n.progressShopEquip),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _ShopTab extends StatelessWidget {
  const _ShopTab({
    required this.items,
    required this.balance,
    required this.onBuy,
    required this.onEquip,
  });

  final List<ShopItemState> items;
  final int balance;
  final Future<void> Function(ShopItemState item) onBuy;
  final Future<void> Function(ShopItemState item) onEquip;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.andillo;
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1040),
            child: Text(
              l10n.progressShopSupportNote,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.textMuted,
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        for (final item in items)
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1040),
              child: Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: GlassSurface(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 72,
                        height: 72,
                        child: _ShopArt(
                          assetPath: item.definition.assetPath,
                          height: 72,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    _shopItemTitle(
                                      l10n,
                                      item.definition.titleKey,
                                    ),
                                    style: theme.textTheme.titleSmall,
                                  ),
                                ),
                                _Badge(
                                  label: _kindLabel(l10n, item.definition.kind),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _shopItemDescription(
                                l10n,
                                item.definition.descriptionKey,
                              ),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.textMuted,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              item.definition.isFree
                                  ? l10n.progressShopFree
                                  : l10n.progressShopPrice(
                                      item.definition.price,
                                    ),
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: colors.amber,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      if (!item.owned)
                        FilledButton(
                          onPressed: balance >= item.definition.price
                              ? () => onBuy(item)
                              : null,
                          child: Text(
                            l10n.progressShopBuyFor(item.definition.price),
                          ),
                        )
                      else if (item.equipped)
                        Text(
                          l10n.progressShopEquipped,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: colors.amber,
                          ),
                        )
                      else
                        OutlinedButton(
                          onPressed: () => onEquip(item),
                          child: Text(l10n.progressShopEquip),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _ShopArt extends StatelessWidget {
  const _ShopArt({required this.assetPath, this.height});

  final String assetPath;
  final double? height;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      assetPath,
      height: height,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) =>
          const Icon(Icons.image_not_supported_outlined),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label, this.color});

  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;
    final accent = color ?? colors.primary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AndilloRadii.pill),
        border: Border.all(color: accent.withValues(alpha: 0.35)),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(color: accent),
      ),
    );
  }
}

IconData _achievementIcon(String? icon) {
  return switch (icon) {
    'calendar' => Icons.calendar_month_outlined,
    'flame' => Icons.local_fire_department_outlined,
    'refresh' => Icons.refresh,
    'pickaxe' => Icons.construction_outlined,
    'book' => Icons.menu_book_outlined,
    'tv' => Icons.tv_outlined,
    'heart' => Icons.favorite_outline,
    'images' => Icons.photo_library_outlined,
    'star' => Icons.star_outline,
    _ => Icons.spa_outlined,
  };
}

String _achievementTitle(AppLocalizations l10n, String key) {
  return switch (key) {
    'achievementFirstStepsTitle' => l10n.achievementFirstStepsTitle,
    'achievementDailyGoalOneTitle' => l10n.achievementDailyGoalOneTitle,
    'achievementDailyGoalSevenTitle' => l10n.achievementDailyGoalSevenTitle,
    'achievementDailyGoalThirtyTitle' => l10n.achievementDailyGoalThirtyTitle,
    'achievementStreakSevenTitle' => l10n.achievementStreakSevenTitle,
    'achievementStreakThirtyTitle' => l10n.achievementStreakThirtyTitle,
    'achievementReviewsHundredTitle' => l10n.achievementReviewsHundredTitle,
    'achievementReviewsThousandTitle' => l10n.achievementReviewsThousandTitle,
    'achievementReviewsFiveThousandTitle' =>
      l10n.achievementReviewsFiveThousandTitle,
    'achievementMinerOneTitle' => l10n.achievementMinerOneTitle,
    'achievementMinerHundredTitle' => l10n.achievementMinerHundredTitle,
    'achievementMinerFiveHundredTitle' => l10n.achievementMinerFiveHundredTitle,
    'achievementLexiconHundredTitle' => l10n.achievementLexiconHundredTitle,
    'achievementLexiconFiveHundredTitle' =>
      l10n.achievementLexiconFiveHundredTitle,
    'achievementImmersionOneTitle' => l10n.achievementImmersionOneTitle,
    'achievementImmersionTenTitle' => l10n.achievementImmersionTenTitle,
    'achievementComebackTitle' => l10n.achievementComebackTitle,
    'achievementCollectorThreeTitle' => l10n.achievementCollectorThreeTitle,
    'achievementPerfectSessionTitle' => l10n.achievementPerfectSessionTitle,
    _ => key,
  };
}

String _achievementDescription(AppLocalizations l10n, String key) {
  return switch (key) {
    'achievementFirstStepsDesc' => l10n.achievementFirstStepsDesc,
    'achievementDailyGoalOneDesc' => l10n.achievementDailyGoalOneDesc,
    'achievementDailyGoalSevenDesc' => l10n.achievementDailyGoalSevenDesc,
    'achievementDailyGoalThirtyDesc' => l10n.achievementDailyGoalThirtyDesc,
    'achievementStreakSevenDesc' => l10n.achievementStreakSevenDesc,
    'achievementStreakThirtyDesc' => l10n.achievementStreakThirtyDesc,
    'achievementReviewsHundredDesc' => l10n.achievementReviewsHundredDesc,
    'achievementReviewsThousandDesc' => l10n.achievementReviewsThousandDesc,
    'achievementReviewsFiveThousandDesc' =>
      l10n.achievementReviewsFiveThousandDesc,
    'achievementMinerOneDesc' => l10n.achievementMinerOneDesc,
    'achievementMinerHundredDesc' => l10n.achievementMinerHundredDesc,
    'achievementMinerFiveHundredDesc' => l10n.achievementMinerFiveHundredDesc,
    'achievementLexiconHundredDesc' => l10n.achievementLexiconHundredDesc,
    'achievementLexiconFiveHundredDesc' =>
      l10n.achievementLexiconFiveHundredDesc,
    'achievementImmersionOneDesc' => l10n.achievementImmersionOneDesc,
    'achievementImmersionTenDesc' => l10n.achievementImmersionTenDesc,
    'achievementComebackDesc' => l10n.achievementComebackDesc,
    'achievementCollectorThreeDesc' => l10n.achievementCollectorThreeDesc,
    'achievementPerfectSessionDesc' => l10n.achievementPerfectSessionDesc,
    _ => key,
  };
}

String _shopItemTitle(AppLocalizations l10n, String key) {
  return switch (key) {
    'shopItemDefaultMascotTitle' => l10n.shopItemDefaultMascotTitle,
    'shopItemCrocBuddyTitle' => l10n.shopItemCrocBuddyTitle,
    'shopItemHappyStarTitle' => l10n.shopItemHappyStarTitle,
    'shopItemLovePlushTitle' => l10n.shopItemLovePlushTitle,
    'shopItemApprovalShadesTitle' => l10n.shopItemApprovalShadesTitle,
    'shopItemShyPeekTitle' => l10n.shopItemShyPeekTitle,
    'shopItemSleepyYawnTitle' => l10n.shopItemSleepyYawnTitle,
    'shopItemCrocFrameTitle' => l10n.shopItemCrocFrameTitle,
    _ => key,
  };
}

String _shopItemDescription(AppLocalizations l10n, String key) {
  return switch (key) {
    'shopItemDefaultMascotDesc' => l10n.shopItemDefaultMascotDesc,
    'shopItemCrocBuddyDesc' => l10n.shopItemCrocBuddyDesc,
    'shopItemHappyStarDesc' => l10n.shopItemHappyStarDesc,
    'shopItemLovePlushDesc' => l10n.shopItemLovePlushDesc,
    'shopItemApprovalShadesDesc' => l10n.shopItemApprovalShadesDesc,
    'shopItemShyPeekDesc' => l10n.shopItemShyPeekDesc,
    'shopItemSleepyYawnDesc' => l10n.shopItemSleepyYawnDesc,
    'shopItemCrocFrameDesc' => l10n.shopItemCrocFrameDesc,
    _ => key,
  };
}

String _kindLabel(AppLocalizations l10n, ShopItemKind kind) {
  return switch (kind) {
    ShopItemKind.mascot => l10n.progressKindMascot,
    ShopItemKind.background => l10n.progressKindBackground,
    ShopItemKind.frame => l10n.progressKindFrame,
  };
}

String _reasonLabel(AppLocalizations l10n, String reason) {
  return switch (reason) {
    'dailyGoal' => l10n.progressWalletReasonDailyGoal,
    'review' => l10n.progressWalletReasonReview,
    'achievement' => l10n.progressWalletReasonAchievement,
    'purchase' => l10n.progressWalletReasonPurchase,
    _ => l10n.progressWalletReasonBonus,
  };
}
