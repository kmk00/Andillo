import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/theme/theme_extensions.dart';
import 'package:andillo/features/mining/domain/mining_models.dart';
import 'package:material_ui/material_ui.dart';

/// A calm, borderless summary of the card type, its scheduling state and tags.
///
/// The sentence stays the visual focus: this header uses smaller type, muted
/// colours and no bordered pills. Tags collapse into a `+N` tooltip so a long
/// tag list never pushes the layout out of shape.
class CardMetadataHeader extends StatelessWidget {
  const CardMetadataHeader({
    required this.cardType,
    required this.typeLabel,
    required this.state,
    required this.tags,
    super.key,
  });

  static const int maxVisibleTags = 3;

  final CardType cardType;
  final String typeLabel;
  final String state;
  final List<String> tags;

  IconData get _icon => switch (cardType) {
    CardType.sentenceRecognition => Icons.short_text,
    CardType.listening => Icons.headphones,
    CardType.wordRecognition => Icons.translate,
    CardType.cloze => Icons.visibility_off_outlined,
  };

  Color _accent(AndilloColors colors) => switch (cardType) {
    CardType.sentenceRecognition => colors.primary,
    CardType.listening => colors.sky,
    CardType.wordRecognition => colors.secondary,
    CardType.cloze => colors.amber,
  };

  Color _stateColor(AndilloColors colors) => switch (state) {
    'new' => colors.sky,
    'learning' || 'relearning' => colors.amber,
    _ => colors.primary,
  };

  String _stateLabel(AppLocalizations l10n) => switch (state) {
    'new' => l10n.cardStateNew,
    'learning' => l10n.cardStateLearning,
    'relearning' => l10n.cardStateRelearning,
    'review' => l10n.cardStateReview,
    _ => state,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.andillo;
    final theme = Theme.of(context);
    final accent = _accent(colors);
    final visibleTags = tags.take(maxVisibleTags).toList(growable: false);
    final hiddenTags = tags.skip(maxVisibleTags).toList(growable: false);

    return Wrap(
      spacing: 12,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Semantics(
          label: l10n.cardTypeSemantics(typeLabel),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(_icon, size: 16, color: accent),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  typeLabel,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: accent,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
        Semantics(
          label: l10n.cardStateSemantics(_stateLabel(l10n)),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: _stateColor(colors),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  _stateLabel(l10n),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.textMuted,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (tags.isNotEmpty)
          Wrap(
            spacing: 8,
            runSpacing: 2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (final tag in visibleTags)
                Semantics(
                  label: l10n.cardTagSemantics(tag),
                  child: Text(
                    '#$tag',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.textFaint,
                    ),
                  ),
                ),
              if (hiddenTags.isNotEmpty)
                Tooltip(
                  message: hiddenTags.map((tag) => '#$tag').join('  '),
                  child: Semantics(
                    label: l10n.cardMoreTags(hiddenTags.length),
                    child: Text(
                      '+${hiddenTags.length}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.textMuted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
            ],
          ),
      ],
    );
  }
}
