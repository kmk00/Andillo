import 'dart:math' as math;

import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/theme/theme_extensions.dart';
import 'package:andillo/features/review/data/review_repository.dart';
import 'package:andillo/shared/widgets/home_button.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class StatsScreen extends ConsumerStatefulWidget {
  const StatsScreen({super.key});

  @override
  ConsumerState<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends ConsumerState<StatsScreen> {
  ReviewStats? _stats;
  var _loading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final stats = await ref.read(reviewRepositoryProvider).getStats();
    if (!mounted) {
      return;
    }
    setState(() {
      _stats = stats;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.andillo;
    final theme = Theme.of(context);
    final stats = _stats;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.statsTitle),
        actions: const [HomeButton()],
      ),
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [colors.bgDeep, colors.bg, colors.surfaceAlt],
          ),
        ),
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : stats == null
            ? Center(child: Text(l10n.statsNoData))
            : ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1040),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Wrap(
                            spacing: 12,
                            runSpacing: 12,
                            children: [
                              _MetricCard(
                                label: l10n.statsDueNow,
                                value: '${stats.dueNow}',
                                color: colors.amber,
                              ),
                              _MetricCard(
                                label: l10n.statsNewCards,
                                value: '${stats.newCards}',
                                color: colors.primary,
                              ),
                              _MetricCard(
                                label: l10n.statsCardsTotal,
                                value: '${stats.cardsTotal}',
                                color: colors.sky,
                              ),
                              _MetricCard(
                                label: l10n.statsReviewsToday,
                                value: '${stats.reviewsToday}',
                                color: colors.primarySoft,
                              ),
                              _MetricCard(
                                label: l10n.statsRetention,
                                value: '${(stats.retention * 100).round()}%',
                                color: colors.coral,
                              ),
                              _MetricCard(
                                label: l10n.statsAverageTime,
                                value:
                                    '${(stats.averageDurationMs / 1000).toStringAsFixed(1)}s',
                                color: colors.textMuted,
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          _ChartPanel(
                            title: l10n.statsForecast,
                            child: RepaintBoundary(
                              child: CustomPaint(
                                painter: _ForecastPainter(
                                  values: stats.forecast.values.toList(),
                                  color: colors.primary,
                                  gridColor: colors.border,
                                ),
                                size: const Size(double.infinity, 220),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          _ChartPanel(
                            title: l10n.statsHeatmap,
                            child: _Heatmap(
                              heatmap: stats.heatmap,
                              color: colors.primary,
                              empty: colors.surfaceAlt,
                              labelStyle: theme.textTheme.labelSmall?.copyWith(
                                color: colors.textFaint,
                              ),
                            ),
                          ),
                          if (stats.reviewsToday == 0)
                            Padding(
                              padding: const EdgeInsets.only(top: 16),
                              child: Text(
                                l10n.statsNoData,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colors.textFaint,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;
    return Container(
      width: 200,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AndilloRadii.lg),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: Theme.of(context).textTheme.headlineMedium
                ?.copyWith(color: color),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: colors.textMuted),
          ),
        ],
      ),
    );
  }
}

class _ChartPanel extends StatelessWidget {
  const _ChartPanel({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AndilloRadii.lg),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: theme.textTheme.titleSmall),
          const SizedBox(height: 12),
          SizedBox(height: 220, width: double.infinity, child: child),
        ],
      ),
    );
  }
}

class _ForecastPainter extends CustomPainter {
  const _ForecastPainter({
    required this.values,
    required this.color,
    required this.gridColor,
  });

  final List<int> values;
  final Color color;
  final Color gridColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) {
      return;
    }
    final maxValue = math.max(1, values.reduce(math.max));
    final barWidth = size.width / values.length;
    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 0.5;
    for (var row = 0; row <= 3; row++) {
      final y = size.height * row / 3;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
    final barPaint = Paint()..color = color.withValues(alpha: 0.7);
    for (var index = 0; index < values.length; index++) {
      final barHeight = size.height * values[index] / maxValue;
      final left = index * barWidth + 1;
      final rect = Rect.fromLTWH(
        left,
        size.height - barHeight,
        math.max(1, barWidth - 2),
        barHeight,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(2)),
        barPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ForecastPainter oldDelegate) {
    return oldDelegate.values != values || oldDelegate.color != color;
  }
}

class _Heatmap extends StatelessWidget {
  const _Heatmap({
    required this.heatmap,
    required this.color,
    required this.empty,
    this.labelStyle,
  });

  final Map<DateTime, int> heatmap;
  final Color color;
  final Color empty;
  final TextStyle? labelStyle;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final days = [
      for (var index = 29; index >= 0; index--)
        DateTime(now.year, now.month, now.day).subtract(Duration(days: index)),
    ];
    final maxCount = math.max(
      1,
      days.map((day) => heatmap[day] ?? 0).fold<int>(0, math.max),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 4,
          runSpacing: 4,
          children: [
            for (final day in days)
              Tooltip(
                message:
                    '${day.toIso8601String().substring(0, 10)}: '
                    '${heatmap[day] ?? 0}',
                child: Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    color: (heatmap[day] ?? 0) == 0
                        ? empty
                        : color.withValues(
                            alpha: 0.25 + 0.75 * (heatmap[day]! / maxCount),
                          ),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Text(
              days.first.toIso8601String().substring(0, 10),
              style: labelStyle,
            ),
            const Spacer(),
            Text(
              days.last.toIso8601String().substring(0, 10),
              style: labelStyle,
            ),
          ],
        ),
      ],
    );
  }
}
