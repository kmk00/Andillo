import 'package:andillo/app/theme/theme_extensions.dart';
import 'package:andillo/core/dictionary/models.dart';
import 'package:material_ui/material_ui.dart';

class StructuredGlossary extends StatelessWidget {
  const StructuredGlossary({required this.nodes, super.key});

  final List<GlossaryNode> nodes;

  static const _blockTags = {
    'div',
    'p',
    'ul',
    'ol',
    'li',
    'table',
    'tr',
    'td',
    'th',
    'details',
    'summary',
  };

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;
    final base = Theme.of(context).textTheme.bodyMedium
        ?.copyWith(color: colors.text, height: 1.4);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: _blocks(context, nodes, base),
    );
  }

  List<Widget> _blocks(
    BuildContext context,
    List<GlossaryNode> nodes,
    TextStyle? base,
  ) {
    final blocks = <Widget>[];
    var inline = <GlossaryNode>[];

    void flush() {
      if (inline.isEmpty) {
        return;
      }
      blocks.add(
        RichText(
          textDirection: TextDirection.ltr,
          text: TextSpan(style: base, children: _inline(context, inline, base)),
        ),
      );
      inline = <GlossaryNode>[];
    }

    for (final node in nodes) {
      if (node is GlossaryElement &&
          _blockTags.contains(node.tag.toLowerCase())) {
        flush();
        blocks.add(_block(context, node, base));
      } else {
        inline.add(node);
      }
    }
    flush();
    return blocks;
  }

  Widget _block(
    BuildContext context,
    GlossaryElement element,
    TextStyle? base,
  ) {
    final tag = element.tag.toLowerCase();
    final content = element.data['content']?.toString();
    final className = element.data['class']?.toString();
    final colors = context.andillo;

    if (className == 'extra-box' || content == 'sense-note') {
      return Container(
        margin: const EdgeInsets.only(top: 6, bottom: 6),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: colors.surfaceAlt.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(AndilloRadii.md),
          border: Border(
            left: BorderSide(
              color: colors.primary.withValues(alpha: 0.55),
              width: 3,
            ),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: _blocks(context, element.children, base),
        ),
      );
    }
    if (className == 'extra-label') {
      return Padding(
        padding: const EdgeInsets.only(bottom: 2),
        child: Text(
          _plainText(element.children),
          style: base?.copyWith(
            color: colors.primarySoft,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
    }
    if (content == 'example-sentence-b') {
      return Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: _blocks(
            context,
            element.children,
            base?.copyWith(
              color: colors.textMuted,
              fontStyle: FontStyle.italic,
            ),
          ),
        ),
      );
    }
    if (content == 'attribution') {
      return Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Text(
          _plainText(element.children),
          style: base?.copyWith(
            fontSize: (base.fontSize ?? 14) * 0.82,
            color: colors.textFaint,
          ),
        ),
      );
    }

    switch (tag) {
      case 'ul':
      case 'ol':
        final items = element.children.whereType<GlossaryElement>().where(
          (child) => child.tag.toLowerCase() == 'li',
        );
        var index = 0;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final item in items)
              Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 20,
                      child: Text(
                        tag == 'ol' ? '${++index}.' : '•',
                        style: base,
                      ),
                    ),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: _blocks(context, item.children, base),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      case 'li':
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: _blocks(context, element.children, base),
        );
      case 'table':
        return _table(context, element, base);
      case 'img':
        return Text(
          '[image]',
          style: base?.copyWith(color: context.andillo.textFaint),
        );
      case 'details':
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: _blocks(context, element.children, base),
        );
      case 'summary':
        return Text(
          _plainText(element.children),
          style: base?.copyWith(fontWeight: FontWeight.w600),
        );
      case 'p':
      case 'div':
      default:
        return Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: _blocks(context, element.children, base),
          ),
        );
    }
  }

  Widget _table(
    BuildContext context,
    GlossaryElement element,
    TextStyle? base,
  ) {
    final rows = element.children
        .whereType<GlossaryElement>()
        .where((child) => child.tag.toLowerCase() == 'tr')
        .toList(growable: false);
    if (rows.isEmpty) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: _blocks(context, element.children, base),
      );
    }
    final rowCells = [
      for (final row in rows)
        row.children.whereType<GlossaryElement>().toList(growable: false),
    ];
    var columnCount = 0;
    for (final cells in rowCells) {
      if (cells.length > columnCount) {
        columnCount = cells.length;
      }
    }
    if (columnCount == 0) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: _blocks(context, element.children, base),
      );
    }

    return Table(
      border: TableBorder.all(color: context.andillo.border, width: 0.5),
      children: [
        for (final cells in rowCells)
          TableRow(
            children: [
              for (final cell in cells)
                Padding(
                  padding: const EdgeInsets.all(4),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: _blocks(context, cell.children, base),
                  ),
                ),
              // Yomitan tables may use colSpan or uneven rows. Flutter's
              // Table requires every row to have the same cell count, so pad
              // short rows with empty cells instead of asserting.
              for (var index = cells.length; index < columnCount; index++)
                const SizedBox.shrink(),
            ],
          ),
      ],
    );
  }

  List<InlineSpan> _inline(
    BuildContext context,
    List<GlossaryNode> nodes,
    TextStyle? base,
  ) {
    final spans = <InlineSpan>[];
    for (final node in nodes) {
      if (node is GlossaryText) {
        spans.add(TextSpan(text: node.text));
        continue;
      }
      if (node is! GlossaryElement) {
        continue;
      }
      final tag = node.tag.toLowerCase();
      final content = node.data['content']?.toString();
      final className = node.data['class']?.toString();
      if (tag == 'span' && (className == 'tag' || content == 'tag')) {
        final label = _plainText(node.children).trim();
        if (label.isNotEmpty) {
          spans.add(
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: Container(
                margin: const EdgeInsets.only(right: 6, bottom: 2),
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: context.andillo.primary.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(AndilloRadii.pill),
                ),
                child: Text(
                  label,
                  style: base?.copyWith(
                    fontSize: (base.fontSize ?? 14) * 0.82,
                    color: context.andillo.primarySoft,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          );
        }
        continue;
      }
      switch (tag) {
        case 'br':
          spans.add(const TextSpan(text: '\n'));
        case 'rt':
        case 'rp':
          break;
        case 'ruby':
          final baseText = _plainText(
            node.children
                .where(
                  (child) =>
                      child is! GlossaryElement ||
                      !{'rt', 'rp'}.contains(child.tag.toLowerCase()),
                )
                .toList(),
          );
          final reading = _plainText(
            node.children
                .whereType<GlossaryElement>()
                .where((child) => child.tag.toLowerCase() == 'rt')
                .expand((child) => child.children)
                .toList(),
          );
          if (baseText.isEmpty) {
            spans.add(TextSpan(text: reading));
          } else {
            spans.add(
              WidgetSpan(
                alignment: PlaceholderAlignment.middle,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (reading.isNotEmpty)
                      Text(
                        reading,
                        style: base?.copyWith(
                          fontSize: (base.fontSize ?? 14) * 0.55,
                          height: 1,
                          color: context.andillo.primarySoft,
                        ),
                      ),
                    Text(baseText, style: base),
                  ],
                ),
              ),
            );
          }
        case 'img':
          spans.add(const TextSpan(text: ' [image] '));
        case 'b':
        case 'strong':
          spans.add(
            TextSpan(
              style: const TextStyle(fontWeight: FontWeight.w700),
              children: _inline(context, node.children, base),
            ),
          );
        case 'i':
        case 'em':
          spans.add(
            TextSpan(
              style: const TextStyle(fontStyle: FontStyle.italic),
              children: _inline(context, node.children, base),
            ),
          );
        case 'u':
          spans.add(
            TextSpan(
              style: const TextStyle(decoration: TextDecoration.underline),
              children: _inline(context, node.children, base),
            ),
          );
        case 'a':
          spans.add(
            TextSpan(
              style: TextStyle(
                color: context.andillo.sky,
                decoration: TextDecoration.underline,
              ),
              children: _inline(context, node.children, base),
            ),
          );
        case 'mark':
          spans.add(
            TextSpan(
              style: TextStyle(
                backgroundColor: context.andillo.primary.withValues(
                  alpha: 0.25,
                ),
              ),
              children: _inline(context, node.children, base),
            ),
          );
        case 'small':
          spans.add(
            TextSpan(
              style: TextStyle(fontSize: (base?.fontSize ?? 14) * 0.8),
              children: _inline(context, node.children, base),
            ),
          );
        default:
          spans.addAll(_inline(context, node.children, base));
      }
    }
    return spans;
  }

  String _plainText(List<GlossaryNode> nodes) {
    final buffer = StringBuffer();
    for (final node in nodes) {
      if (node is GlossaryText) {
        buffer.write(node.text);
      } else if (node is GlossaryElement) {
        if (node.tag.toLowerCase() == 'br') {
          buffer.write('\n');
        } else {
          buffer.write(_plainText(node.children));
        }
      }
    }
    return buffer.toString();
  }
}
