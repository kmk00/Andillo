import 'dart:async';

import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/theme/theme_extensions.dart';
import 'package:andillo/core/media/media_repository.dart';
import 'package:andillo/core/media/media_store.dart';
import 'package:andillo/core/srs/fsrs_adapter.dart';
import 'package:andillo/features/mining/data/mining_repository.dart';
import 'package:andillo/features/review/application/review_session.dart';
import 'package:andillo/features/review/data/review_repository.dart';
import 'package:andillo/features/review/presentation/deck_options_dialog.dart';
import 'package:andillo/features/review/presentation/review_card_view.dart';
import 'package:andillo/features/settings/data/preferences_repository.dart';
import 'package:andillo/features/settings/domain/shortcuts.dart';
import 'package:andillo/shared/background/banner_backdrop.dart';
import 'package:andillo/shared/widgets/home_button.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class ReviewScreen extends ConsumerStatefulWidget {
  const ReviewScreen({required this.scope, super.key});

  final String scope;

  @override
  ConsumerState<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends ConsumerState<ReviewScreen> {
  ReviewSession? _session;
  Map<SrsRating, Duration> _previews = const {};
  MediaStore? _store;
  String? _deckName;
  var _loading = true;
  String? _error;
  var _dailyGoal = 0;
  var _reviewedToday = 0;
  var _enforceDailyGoal = false;
  var _autoPlayAudio = true;
  late final ActiveDeckBackground _deckBackground;

  String? get _deckId {
    if (widget.scope.startsWith('deck-')) {
      return widget.scope.substring('deck-'.length);
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    _deckBackground = ref.read(activeDeckBackgroundProvider.notifier);
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    final controller = _deckBackground;
    unawaited(
      Future.microtask(() {
        try {
          controller.path = null;
        } on Object {
          // The provider container may already be disposed with the app.
        }
      }),
    );
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final repository = ref.read(reviewRepositoryProvider);
      final preferences = await ref.read(appPreferencesProvider.future);
      final goal = preferences.dailyGoal;
      final reviewedToday = await repository.reviewedToday(deckId: _deckId);
      final remainingGoal = goal > 0
          ? (goal - reviewedToday).clamp(0, goal)
          : null;
      final queue = await repository.buildQueue(
        deckId: _deckId,
        limit: preferences.enforceDailyGoal ? remainingGoal : null,
      );
      final deckId = _deckId;
      String? deckName;
      String? backgroundPath;
      if (deckId != null) {
        final deck = await ref.read(miningRepositoryProvider).getDeck(deckId);
        deckName = deck?.displayPath;
        backgroundPath = deck?.backgroundPath;
      }
      if (!mounted) {
        return;
      }
      ref.read(activeDeckBackgroundProvider.notifier).path = backgroundPath;
      setState(() {
        _session = ReviewSession(repository: repository, queue: queue);
        _deckName = deckName;
        _store = ref.read(mediaStoreProvider);
        _dailyGoal = goal;
        _reviewedToday = reviewedToday;
        _enforceDailyGoal = preferences.enforceDailyGoal;
        _autoPlayAudio = preferences.autoPlayAudio;
        _loading = false;
        _error = null;
      });
      await _loadPreviews();
    } on Object catch (error) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = '$error';
        });
      }
    }
  }

  Future<void> _loadPreviews() async {
    final session = _session;
    if (session == null || session.current == null) {
      return;
    }
    final previews = await session.previewIntervals();
    if (mounted) {
      setState(() => _previews = previews);
    }
  }

  Future<void> _reveal() async {
    final session = _session;
    if (session == null) {
      return;
    }
    session.reveal();
    setState(() {});
    await _loadPreviews();
  }

  Future<void> _answer(SrsRating rating) async {
    final session = _session;
    if (session == null || !session.revealed) {
      return;
    }
    await session.answer(rating);
    if (!mounted) {
      return;
    }
    ref.invalidate(reviewStatsProvider);
    await _refreshDailyProgress();
    setState(() {});
    await _loadPreviews();
  }

  Future<void> _refreshDailyProgress() async {
    final reviewed = await ref
        .read(reviewRepositoryProvider)
        .reviewedToday(deckId: _deckId);
    if (mounted) {
      setState(() => _reviewedToday = reviewed);
    }
  }

  Future<void> _undo() async {
    final session = _session;
    if (session == null) {
      return;
    }
    final undone = await session.undo();
    if (undone && mounted) {
      ref.invalidate(reviewStatsProvider);
      await _refreshDailyProgress();
      setState(() {});
      await _loadPreviews();
    }
  }

  Future<void> _action(String action) async {
    final session = _session;
    final item = session?.current;
    if (session == null || item == null) {
      return;
    }
    final repository = ref.read(reviewRepositoryProvider);
    final l10n = AppLocalizations.of(context);
    switch (action) {
      case 'suspend':
        await repository.suspend(item.card.id, suspended: true);
        _showMessage(l10n.reviewSuspended);
      case 'bury':
        await repository.bury(item.card.id);
        _showMessage(l10n.reviewBuried);
      case 'reset':
        await repository.reset(item.card.id);
        _showMessage(l10n.reviewResetDone);
      case 'due':
        await repository.setDue(item.card.id, DateTime.now());
        _showMessage(l10n.reviewSetDue);
      case 'options':
        final deckId = item.note.deckId;
        await showDialog<bool>(
          context: context,
          builder: (context) => DeckOptionsDialog(
            deckId: deckId,
            onBackgroundChanged: (path) {
              if (_deckId == deckId) {
                ref.read(activeDeckBackgroundProvider.notifier).path = path;
              }
            },
          ),
        );
        return;
    }
    session.skip();
    if (mounted) {
      ref.invalidate(reviewStatsProvider);
      setState(() {});
      await _loadPreviews();
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 1)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.andillo;

    return BannerScaffold(
      appBar: AppBar(
        title: Text(_deckName ?? l10n.reviewTitle),
        actions: [
          const HomeButton(),
          IconButton(
            onPressed: _session?.canUndo ?? false ? _undo : null,
            tooltip: l10n.reviewUndo,
            icon: const Icon(Icons.undo),
          ),
          PopupMenuButton<String>(
            tooltip: l10n.commonMoreActions,
            onSelected: _action,
            itemBuilder: (context) => [
              PopupMenuItem(value: 'suspend', child: Text(l10n.reviewSuspend)),
              PopupMenuItem(value: 'bury', child: Text(l10n.reviewBury)),
              PopupMenuItem(value: 'reset', child: Text(l10n.reviewReset)),
              PopupMenuItem(value: 'due', child: Text(l10n.reviewSetDue)),
              PopupMenuItem(value: 'options', child: Text(l10n.decksOptions)),
            ],
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(
              child: Text(_error!, style: TextStyle(color: colors.coral)),
            )
          : _buildBody(l10n),
    );
  }

  Widget _buildBody(AppLocalizations l10n) {
    final session = _session!;
    final colors = context.andillo;
    final theme = Theme.of(context);
    if (session.queue.items.isEmpty) {
      final goalReached = _dailyGoal > 0 && _reviewedToday >= _dailyGoal;
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                goalReached ? Icons.flag_circle_outlined : Icons.task_alt,
                size: 56,
                color: colors.primary,
              ),
              const SizedBox(height: 14),
              Text(
                goalReached ? l10n.studyPlanDone : l10n.reviewAllCaughtUp,
                style: theme.textTheme.headlineSmall,
              ),
              const SizedBox(height: 6),
              Text(
                goalReached
                    ? l10n.reviewGoalReachedBody(_reviewedToday, _dailyGoal)
                    : l10n.reviewAllCaughtUpBody,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.textMuted,
                ),
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: () => context.go('/decks'),
                icon: const Icon(Icons.style_outlined),
                label: Text(l10n.reviewBackToDecks),
              ),
            ],
          ),
        ),
      );
    }
    if (session.finished) {
      return _SummaryView(
        summary: session.summary,
        l10n: l10n,
        onDone: () => context.go('/decks'),
      );
    }
    final item = session.current!;
    final store = _store!;
    final total = session.queue.items.length;
    final current = session.index + 1;
    final shortcuts =
        ref.watch(shortcutMapProvider).value ?? ShortcutMap.defaults;

    return CallbackShortcuts(
      bindings: {
        shortcuts.activator(ShortcutAction.reveal): () {
          if (!session.revealed) {
            unawaited(_reveal());
          }
        },
        shortcuts.activator(ShortcutAction.again): () =>
            unawaited(_answer(SrsRating.again)),
        shortcuts.activator(ShortcutAction.hard): () =>
            unawaited(_answer(SrsRating.hard)),
        shortcuts.activator(ShortcutAction.good): () =>
            unawaited(_answer(SrsRating.good)),
        shortcuts.activator(ShortcutAction.easy): () =>
            unawaited(_answer(SrsRating.easy)),
        shortcuts.activator(ShortcutAction.undo): () => unawaited(_undo()),
      },
      child: Focus(
        autofocus: true,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 14, 24, 0),
              child: Column(
                children: [
                  LinearProgressIndicator(
                    value: current / total,
                    minHeight: 4,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: Wrap(
                          spacing: 10,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              l10n.reviewProgress(current, total),
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: colors.textMuted,
                              ),
                            ),
                            if (_dailyGoal > 0)
                              Text(
                                l10n.studyPlanProgress(
                                  _reviewedToday,
                                  _dailyGoal,
                                ),
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: _reviewedToday >= _dailyGoal
                                      ? colors.primary
                                      : colors.textMuted,
                                ),
                              ),
                            if (_dailyGoal > 0)
                              Text(
                                l10n.reviewDailyGoalRemaining(
                                  (_dailyGoal - _reviewedToday).clamp(
                                    0,
                                    _dailyGoal,
                                  ),
                                ),
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: colors.textFaint,
                                ),
                              ),
                            if (_enforceDailyGoal)
                              Tooltip(
                                message: l10n.settingsEnforceDailyGoal,
                                child: Icon(
                                  Icons.flag_outlined,
                                  size: 14,
                                  color: colors.textFaint,
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      _PreviewPill(
                        label:
                            '${l10n.statsNewCards}: ${session.queue.newAvailable}',
                        color: colors.primary,
                      ),
                      const SizedBox(width: 6),
                      _PreviewPill(
                        label:
                            '${l10n.statsDueNow}: ${session.queue.dueAvailable}',
                        color: colors.amber,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: ReviewCardView(
                    key: ValueKey(item.card.id),
                    item: item,
                    revealed: session.revealed,
                    store: store,
                    autoPlayAudio: _autoPlayAudio,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 18),
              child: session.revealed
                  ? _RatingBar(
                      previews: _previews,
                      onRating: _answer,
                      l10n: l10n,
                    )
                  : SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: FilledButton(
                        onPressed: _reveal,
                        child: Text(
                          l10n.reviewShowAnswer,
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RatingBar extends StatelessWidget {
  const _RatingBar({
    required this.previews,
    required this.onRating,
    required this.l10n,
  });

  final Map<SrsRating, Duration> previews;
  final ValueChanged<SrsRating> onRating;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;
    final colorsByRating = {
      SrsRating.again: colors.coral,
      SrsRating.hard: colors.amber,
      SrsRating.good: colors.primary,
      SrsRating.easy: colors.sky,
    };
    return Row(
      children: [
        for (final rating in SrsRating.values)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: SizedBox(
                height: 58,
                child: FilledButton.tonal(
                  onPressed: () => onRating(rating),
                  style: FilledButton.styleFrom(
                    backgroundColor: colors.surfaceHi,
                    foregroundColor: colorsByRating[rating] ?? colors.primary,
                    side: BorderSide(
                      color: (colorsByRating[rating] ?? colors.primary)
                          .withValues(alpha: 0.45),
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(switch (rating) {
                        SrsRating.again => l10n.reviewAgain,
                        SrsRating.hard => l10n.reviewHard,
                        SrsRating.good => l10n.reviewGood,
                        SrsRating.easy => l10n.reviewEasy,
                      }, style: const TextStyle(fontWeight: FontWeight.w700)),
                      Text(
                        previews[rating] == null
                            ? '—'
                            : formatInterval(previews[rating]!),
                        style: const TextStyle(fontSize: 11),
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

class _PreviewPill extends StatelessWidget {
  const _PreviewPill({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AndilloRadii.pill),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(color: color),
      ),
    );
  }
}

class _SummaryView extends StatelessWidget {
  const _SummaryView({
    required this.summary,
    required this.l10n,
    required this.onDone,
  });

  final ReviewSummary summary;
  final AppLocalizations l10n;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;
    final theme = Theme.of(context);
    final minutes = summary.elapsed.inMinutes;
    final seconds = summary.elapsed.inSeconds.remainder(60);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(AndilloRadii.xl),
            border: Border.all(color: colors.primary.withValues(alpha: 0.3)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.celebration_outlined, size: 48, color: colors.primary),
              const SizedBox(height: 10),
              Text(l10n.reviewSummary, style: theme.textTheme.headlineSmall),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _SummaryMetric(
                    label: l10n.reviewReviewed,
                    value: '${summary.reviewed}',
                  ),
                  _SummaryMetric(
                    label: l10n.reviewRetention,
                    value: '${(summary.retention * 100).round()}%',
                  ),
                  _SummaryMetric(
                    label: l10n.reviewTime,
                    value: '$minutes:${seconds.toString().padLeft(2, '0')}',
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                children: [
                  _PreviewPill(
                    label: '${l10n.reviewAgain}: ${summary.again}',
                    color: colors.coral,
                  ),
                  _PreviewPill(
                    label: '${l10n.reviewHard}: ${summary.hard}',
                    color: colors.amber,
                  ),
                  _PreviewPill(
                    label: '${l10n.reviewGood}: ${summary.good}',
                    color: colors.primary,
                  ),
                  _PreviewPill(
                    label: '${l10n.reviewEasy}: ${summary.easy}',
                    color: colors.sky,
                  ),
                ],
              ),
              const SizedBox(height: 22),
              FilledButton.icon(
                onPressed: onDone,
                icon: const Icon(Icons.style_outlined),
                label: Text(l10n.reviewBackToDecks),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;
    return Column(
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.headlineMedium
              ?.copyWith(color: colors.primary),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall
              ?.copyWith(color: colors.textMuted),
        ),
      ],
    );
  }
}
