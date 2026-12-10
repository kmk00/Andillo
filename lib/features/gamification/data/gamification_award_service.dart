import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/settings/settings_repository.dart';
import 'package:andillo/features/gamification/data/gamification_repository.dart';
import 'package:andillo/features/gamification/domain/gamification_models.dart';
import 'package:andillo/features/review/data/review_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final Provider<GamificationAwardService> gamificationAwardServiceProvider =
    Provider<GamificationAwardService>(
      (ref) => GamificationAwardService(
        ref.watch(gamificationRepositoryProvider),
        ref.watch(appDatabaseProvider),
      ),
    );

/// Turns study events into idempotent achievements and coin awards.
///
/// This class is intentionally independent from the review screen so it can be
/// wired into review completion later without changing study code now.
class GamificationAwardService {
  const GamificationAwardService(
    this._repository,
    this._db, {
    this.reviewCoinsPerStep = 10,
    this.dailyReviewCoinCap = 10,
    this.dailyGoalCoins = 10,
  });

  final GamificationRepository _repository;
  final AppDatabase _db;
  final int reviewCoinsPerStep;
  final int dailyReviewCoinCap;
  final int dailyGoalCoins;

  /// Awards the daily goal once per [dayKey] (usually `yyyy-MM-dd`).
  ///
  /// Returns `true` when this call wrote the daily bonus for the first time.
  Future<bool> recordDailyGoal(String dayKey, {DateTime? now}) async {
    await _repository.ensureSeeded();
    final at = now ?? DateTime.now();
    final inserted = await _repository.appendCoin(
      amount: dailyGoalCoins,
      reason: CoinReason.dailyGoal,
      refId: 'daily-goal:$dayKey',
      now: at,
    );
    final days = await _repository.coinEventCount(CoinReason.dailyGoal);
    await _repository.setAchievementProgress(
      AchievementKeys.dailyGoal1,
      days,
      now: at,
    );
    await _repository.setAchievementProgress(
      AchievementKeys.dailyGoal7,
      days,
      now: at,
    );
    await _repository.setAchievementProgress(
      AchievementKeys.dailyGoal30,
      days,
      now: at,
    );
    return inserted;
  }

  /// Records the lifetime number of answered reviews.
  ///
  /// Review coins are paid once per [reviewCoinsPerStep] reviews, are stored
  /// with a stable `review:<tier>` event key and respect [dailyReviewCoinCap].
  Future<int> recordReviews(
    int count, {
    DateTime? now,
    int cutoverHour = 4,
  }) async {
    await _repository.ensureSeeded();
    final at = now ?? DateTime.now();
    await _repository.setAchievementProgress(
      AchievementKeys.reviews100,
      count,
      now: at,
    );
    await _repository.setAchievementProgress(
      AchievementKeys.reviews1000,
      count,
      now: at,
    );
    await _repository.setAchievementProgress(
      AchievementKeys.reviews5000,
      count,
      now: at,
    );
    if (reviewCoinsPerStep <= 0) {
      return 0;
    }

    final step = reviewCoinsPerStep;
    final highestTier = count ~/ step;
    final previousCount = await _repository.reviewAwardHighWaterMark();
    final firstTier = previousCount ~/ step + 1;
    final existing = await _repository.coinRefIds(CoinReason.review);
    final start = dayStart(at, cutoverHour: cutoverHour);
    var awardedToday = await _repository.coinTotalForDay(
      CoinReason.review,
      start,
      start.add(const Duration(days: 1)),
    );
    var awarded = 0;
    for (var tier = firstTier; tier <= highestTier; tier++) {
      final key = 'review:$tier';
      if (existing.contains(key)) {
        continue;
      }
      if (awardedToday >= dailyReviewCoinCap) {
        break;
      }
      final inserted = await _repository.appendCoin(
        amount: 1,
        reason: CoinReason.review,
        refId: key,
        now: at,
      );
      if (inserted) {
        awarded++;
        awardedToday++;
      }
    }
    if (count > previousCount) {
      await _repository.setReviewAwardHighWaterMark(count);
    }
    return awarded;
  }

  Future<void> recordStreak(int days, {DateTime? now}) async {
    await _repository.ensureSeeded();
    final at = now ?? DateTime.now();
    await _repository.setAchievementProgress(
      AchievementKeys.streak7,
      days,
      now: at,
    );
    await _repository.setAchievementProgress(
      AchievementKeys.streak30,
      days,
      now: at,
    );
  }

  Future<void> recordMinedCards(int count, {DateTime? now}) async {
    await _repository.ensureSeeded();
    final at = now ?? DateTime.now();
    await _repository.setAchievementProgress(
      AchievementKeys.firstSteps,
      count,
      now: at,
    );
    await _repository.setAchievementProgress(
      AchievementKeys.miner1,
      count,
      now: at,
    );
    await _repository.setAchievementProgress(
      AchievementKeys.miner100,
      count,
      now: at,
    );
    await _repository.setAchievementProgress(
      AchievementKeys.miner500,
      count,
      now: at,
    );
  }

  Future<void> recordKnownWords(int count, {DateTime? now}) async {
    await _repository.ensureSeeded();
    final at = now ?? DateTime.now();
    await _repository.setAchievementProgress(
      AchievementKeys.lexicon100,
      count,
      now: at,
    );
    await _repository.setAchievementProgress(
      AchievementKeys.lexicon500,
      count,
      now: at,
    );
  }

  Future<void> recordFinishedEpisodes(int count, {DateTime? now}) async {
    await _repository.ensureSeeded();
    final at = now ?? DateTime.now();
    await _repository.setAchievementProgress(
      AchievementKeys.immersion1,
      count,
      now: at,
    );
    await _repository.setAchievementProgress(
      AchievementKeys.immersion10,
      count,
      now: at,
    );
  }

  Future<void> recordComeback({DateTime? now}) async {
    await _repository.ensureSeeded();
    await _repository.setAchievementProgress(
      AchievementKeys.comeback,
      1,
      now: now,
    );
  }

  Future<void> recordPerfectSession({DateTime? now}) async {
    await _repository.ensureSeeded();
    await _repository.setAchievementProgress(
      AchievementKeys.perfectSession,
      1,
      now: now,
    );
  }

  /// Reconciles achievements with data already in the database.
  ///
  /// Call this when the progress screen opens (or after a review session) so
  /// existing users see retroactive progress without any review-screen edits.
  Future<void> syncFromReviewStats({
    required int reviewsToday,
    required int dailyGoal,
    double retention = 0,
    int cutoverHour = 4,
    DateTime? now,
  }) async {
    final at = now ?? DateTime.now();
    final lifetimeReviews = await _count(
      'SELECT COUNT(*) AS count FROM reviews',
    );
    await recordReviews(lifetimeReviews, now: at, cutoverHour: cutoverHour);

    final minedCards = await _count('SELECT COUNT(*) AS count FROM cards');
    await recordMinedCards(minedCards, now: at);

    final knownWords = await _count(
      'SELECT COUNT(*) AS count FROM known_words',
    );
    await recordKnownWords(knownWords, now: at);

    final finishedEpisodes = await _count(
      'SELECT COUNT(*) AS count FROM library_episodes WHERE finished = 1',
    );
    await recordFinishedEpisodes(finishedEpisodes, now: at);

    if (dailyGoal > 0 && reviewsToday >= dailyGoal) {
      final start = dayStart(at, cutoverHour: cutoverHour);
      await recordDailyGoal(_dayKey(start), now: at);
    }
    if (reviewsToday >= 20 && retention >= 0.9) {
      await recordPerfectSession(now: at);
    }
    await _repository.refreshCollectionProgress(now: at);
  }

  Future<int> _count(String sql) async {
    final row = await _db.customSelect(sql).getSingle();
    return row.read<int>('count');
  }

  static String _dayKey(DateTime start) {
    final month = start.month.toString().padLeft(2, '0');
    final day = start.day.toString().padLeft(2, '0');
    return '${start.year}-$month-$day';
  }
}
