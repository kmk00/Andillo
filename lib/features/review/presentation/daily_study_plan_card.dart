import 'dart:async';

import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/theme/theme_extensions.dart';
import 'package:andillo/features/review/data/review_repository.dart';
import 'package:andillo/features/settings/data/preferences_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class DailyStudyPlanCard extends ConsumerStatefulWidget {
  const DailyStudyPlanCard({this.deckId, this.compact = false, super.key});

  final String? deckId;
  final bool compact;

  @override
  ConsumerState<DailyStudyPlanCard> createState() => _DailyStudyPlanCardState();
}

class _DailyStudyPlanCardState extends ConsumerState<DailyStudyPlanCard> {
  Future<StudyPlan>? _plan;

  @override
  void initState() {
    super.initState();
    _plan = _load();
  }

  Future<StudyPlan> _load() async {
    final preferences = await ref.read(appPreferencesProvider.future);
    return await ref
        .read(reviewRepositoryProvider)
        .studyPlan(deckId: widget.deckId, goal: preferences.dailyGoal);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.andillo;
    final theme = Theme.of(context);

    return FutureBuilder<StudyPlan>(
      future: _plan,
      builder: (context, snapshot) {
        final plan = snapshot.data;
        if (plan == null) {
          return const SizedBox.shrink();
        }
        final reviewed = plan.hasGoal ? plan.reviewed.clamp(0, plan.goal) : 0;
        return Container(
          padding: EdgeInsets.all(widget.compact ? 12 : 16),
          decoration: BoxDecoration(
            color: colors.surface.withValues(alpha: 0.86),
            borderRadius: BorderRadius.circular(AndilloRadii.lg),
            border: Border.all(color: colors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Icon(Icons.today_outlined, size: 18, color: colors.primary),
                  Text(l10n.studyPlanTitle, style: theme.textTheme.titleSmall),
                  Text(
                    plan.hasGoal
                        ? l10n.studyPlanProgress(reviewed, plan.goal)
                        : l10n.settingsDailyGoalNone,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: plan.goalReached
                          ? colors.primary
                          : colors.textMuted,
                    ),
                  ),
                ],
              ),
              if (plan.hasGoal) ...[
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(AndilloRadii.pill),
                  child: LinearProgressIndicator(
                    value: plan.progress,
                    minHeight: 6,
                    backgroundColor: colors.surfaceAlt,
                    color: plan.goalReached ? colors.primary : colors.secondary,
                  ),
                ),
              ],
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    plan.goalReached
                        ? l10n.studyPlanDone
                        : l10n.studyPlanRemaining(
                            plan.remainingNew,
                            plan.remainingDue,
                          ),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.textMuted,
                    ),
                  ),
                  if (plan.remaining > 0)
                    FilledButton.tonalIcon(
                      onPressed: () => context.push(
                        widget.deckId == null
                            ? '/review/all'
                            : '/review/deck-${widget.deckId}',
                      ),
                      icon: const Icon(Icons.play_arrow, size: 16),
                      label: Text(l10n.studyPlanStart),
                      style: FilledButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
