import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/theme/theme_extensions.dart';
import 'package:andillo/core/playback/unknown_word_heatmap.dart';
import 'package:material_ui/material_ui.dart';

/// Compact, non-overlapping unknown-word strip for the player.
///
/// It sits between the video and the transport controls, so it never covers the
/// picture or the subtitle overlay. Clicking a bucket or the i+1 suggestion
/// seeks through [onSeekMs]; positions are in subtitle time.
class UnknownHeatmapStrip extends StatelessWidget {
  const UnknownHeatmapStrip({
    required this.heatmap,
    required this.suggestion,
    required this.positionMs,
    required this.loading,
    required this.hasDictionary,
    required this.failed,
    required this.onSeekMs,
    super.key,
  });

  final UnknownWordHeatmap? heatmap;
  final IPlusOneSuggestion? suggestion;
  final int positionMs;
  final bool loading;
  final bool hasDictionary;
  final bool failed;
  final ValueChanged<int> onSeekMs;

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final data = heatmap;

    return Container(
      key: const ValueKey('player-unknown-heatmap'),
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
      decoration: BoxDecoration(
        color: colors.surfaceAlt,
        border: Border(top: BorderSide(color: colors.border)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                Icons.local_fire_department_outlined,
                size: 15,
                color: colors.amber,
              ),
              const SizedBox(width: 6),
              Text(
                l10n.playerHeatmapTitle,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colors.primarySoft,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (data != null && data.hasData) ...[
                const SizedBox(width: 8),
                Text(
                  l10n.playerHeatmapSummary(data.unknownWords, data.totalWords),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.textFaint,
                  ),
                ),
              ],
              const SizedBox(width: 12),
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: suggestion == null
                      ? const SizedBox.shrink()
                      : ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 420),
                          child: _SuggestionChip(
                            suggestion: suggestion!,
                            onSeekMs: onSeekMs,
                            colors: colors,
                            l10n: l10n,
                          ),
                        ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          if (failed)
            _HeatmapMessage(message: l10n.playerHeatmapFailed, colors: colors)
          else if (loading)
            _HeatmapLoading(message: l10n.playerHeatmapLoading, colors: colors)
          else if (!hasDictionary)
            _HeatmapMessage(
              message: l10n.playerHeatmapNoDictionary,
              colors: colors,
            )
          else if (data == null || !data.hasData)
            _HeatmapMessage(
              message: l10n.playerHeatmapUnavailable,
              colors: colors,
            )
          else
            _HeatmapBar(
              heatmap: data,
              positionMs: positionMs,
              onSeekMs: onSeekMs,
              colors: colors,
              l10n: l10n,
            ),
        ],
      ),
    );
  }
}

class _HeatmapBar extends StatelessWidget {
  const _HeatmapBar({
    required this.heatmap,
    required this.positionMs,
    required this.onSeekMs,
    required this.colors,
    required this.l10n,
  });

  final UnknownWordHeatmap heatmap;
  final int positionMs;
  final ValueChanged<int> onSeekMs;
  final AndilloColors colors;
  final AppLocalizations l10n;

  String _format(int milliseconds) {
    final duration = Duration(milliseconds: milliseconds);
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final range = heatmap.endMs - heatmap.startMs;
    if (range <= 0) {
      return const SizedBox.shrink();
    }
    final markerFraction = ((positionMs - heatmap.startMs) / range).clamp(
      0.0,
      1.0,
    );

    return SizedBox(
      height: 16,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (details) {
              if (width <= 0) {
                return;
              }
              final fraction = (details.localPosition.dx / width).clamp(
                0.0,
                1.0,
              );
              onSeekMs(heatmap.startMs + (fraction * range).round());
            },
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Row(
                  children: [
                    for (var index = 0; index < heatmap.buckets.length; index++)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 0.5),
                          child: Tooltip(
                            key: ValueKey('heatmap-bucket-$index'),
                            message: l10n.playerHeatmapBucketTooltip(
                              _format(heatmap.buckets[index].startMs),
                              heatmap.buckets[index].unknownWords,
                              heatmap.buckets[index].trackedWords,
                            ),
                            waitDuration: const Duration(milliseconds: 450),
                            child: Container(
                              height: 12,
                              margin: const EdgeInsets.only(top: 1),
                              decoration: BoxDecoration(
                                color: _bucketColor(
                                  colors,
                                  heatmap.buckets[index],
                                ),
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                Positioned(
                  left: (markerFraction * width - 1).clamp(0.0, width - 2),
                  top: 0,
                  child: Container(
                    width: 2,
                    height: 16,
                    decoration: BoxDecoration(
                      color: colors.cream,
                      borderRadius: BorderRadius.circular(1),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.45),
                          blurRadius: 3,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Color _bucketColor(AndilloColors colors, UnknownHeatmapBucket bucket) {
    final fraction = bucket.unknownFraction;
    if (fraction == null) {
      return colors.surfaceHi.withValues(alpha: 0.55);
    }
    final value = fraction.clamp(0.0, 1.0);
    if (value <= 0.5) {
      return Color.lerp(colors.primary, colors.amber, value * 2)!;
    }
    return Color.lerp(colors.amber, colors.coral, (value - 0.5) * 2)!;
  }
}

class _SuggestionChip extends StatelessWidget {
  const _SuggestionChip({
    required this.suggestion,
    required this.onSeekMs,
    required this.colors,
    required this.l10n,
  });

  final IPlusOneSuggestion suggestion;
  final ValueChanged<int> onSeekMs;
  final AndilloColors colors;
  final AppLocalizations l10n;

  String _format(int milliseconds) {
    final duration = Duration(milliseconds: milliseconds);
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final label = suggestion.isIPlusOne
        ? l10n.playerHeatmapIPlusOne
        : l10n.playerHeatmapLowUnknown;

    return Tooltip(
      message: l10n.playerHeatmapSuggestionHint,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AndilloRadii.pill),
          onTap: () => onSeekMs(suggestion.startMs),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
            decoration: BoxDecoration(
              color: colors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AndilloRadii.pill),
              border: Border.all(color: colors.primary.withValues(alpha: 0.28)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.play_circle_outline,
                  size: 14,
                  color: colors.primarySoft,
                ),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    '$label · ${_format(suggestion.startMs)} · '
                    '${suggestion.text}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.primarySoft,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HeatmapLoading extends StatelessWidget {
  const _HeatmapLoading({required this.message, required this.colors});

  final String message;
  final AndilloColors colors;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        SizedBox(
          width: 12,
          height: 12,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: colors.primary,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            message,
            style: theme.textTheme.labelSmall?.copyWith(
              color: colors.textMuted,
            ),
          ),
        ),
      ],
    );
  }
}

class _HeatmapMessage extends StatelessWidget {
  const _HeatmapMessage({required this.message, required this.colors});

  final String message;
  final AndilloColors colors;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      message,
      style: theme.textTheme.labelSmall?.copyWith(color: colors.textFaint),
    );
  }
}
