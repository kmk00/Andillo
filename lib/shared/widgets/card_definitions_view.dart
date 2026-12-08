import 'package:andillo/app/theme/theme_extensions.dart';
import 'package:andillo/features/dictionary/presentation/structured_glossary.dart';
import 'package:andillo/features/mining/domain/mining_models.dart';
import 'package:material_ui/material_ui.dart';

/// Renders card definitions with the original dictionary structure when it is
/// available, and a readable fallback for older flattened snapshots.
class CardDefinitionsView extends StatelessWidget {
  const CardDefinitionsView({
    required this.definitions,
    this.showSource = true,
    super.key,
  });

  final List<MiningDefinition> definitions;
  final bool showSource;

  @override
  Widget build(BuildContext context) {
    if (definitions.isEmpty) {
      return const SizedBox.shrink();
    }
    final colors = context.andillo;
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final definition in definitions)
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: colors.surfaceAlt.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(AndilloRadii.md),
              border: Border.all(color: colors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (showSource) ...[
                  Row(
                    children: [
                      Icon(
                        Icons.menu_book_outlined,
                        size: 15,
                        color: colors.primary,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          definition.source,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: colors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                ],
                if (definition.nodes.isNotEmpty)
                  StructuredGlossary(nodes: definition.nodes)
                else
                  Text(
                    _legacyText(definition.definitions),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.text,
                      height: 1.5,
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  /// Best-effort formatting for notes mined before structured glossaries were
  /// preserved. New notes go through [StructuredGlossary] instead.
  static String _legacyText(List<String> definitions) {
    final lines = <String>[];
    for (final raw in definitions) {
      var text = raw.replaceAll('\r', '').trim();
      if (text.isEmpty) {
        continue;
      }
      text = text.replaceAllMapped(
        RegExp(
          '^(adverb|noun|verb|adjective|i-adjective|na-adjective|expression|'
          'particle|conjunction|interjection|pronoun|counter|prefix|suffix|'
          'auxiliary)(?=[A-Za-z])',
          caseSensitive: false,
        ),
        (match) => '${match[1]}\n',
      );
      text = text.replaceAllMapped(
        RegExp('([a-z)])Note(?=\\s)'),
        (match) => '${match[1]}\nNote',
      );
      text = text.replaceAllMapped(
        RegExp(r'\s+(JMdict|Tatoeba|Jitendex)\b'),
        (match) => '\n${match[1]}',
      );
      lines.addAll(
        text
            .split('\n')
            .map((line) => line.trim())
            .where((line) => line.isNotEmpty),
      );
    }
    return lines.join('\n');
  }
}
