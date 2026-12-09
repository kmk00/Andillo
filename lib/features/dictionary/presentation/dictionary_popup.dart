import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/theme/theme_extensions.dart';
import 'package:andillo/core/dictionary/dictionary_meta.dart';
import 'package:andillo/core/dictionary/dictionary_service.dart';
import 'package:andillo/core/dictionary/models.dart';
import 'package:andillo/features/dictionary/presentation/structured_glossary.dart';
import 'package:andillo/features/word_notes/presentation/word_notes_section.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class DictionaryPopup extends StatefulWidget {
  const DictionaryPopup({
    required this.match,
    required this.service,
    required this.onClose,
    this.onKnownChanged,
    this.onAddToDeck,
    this.onAskAi,
    this.maxHeight = 560,
    super.key,
  });

  final DictionaryMatch match;
  final DictionaryService service;
  final VoidCallback onClose;
  final VoidCallback? onKnownChanged;
  final VoidCallback? onAddToDeck;
  final VoidCallback? onAskAi;
  final double maxHeight;

  @override
  State<DictionaryPopup> createState() => _DictionaryPopupState();
}

class _DictionaryPopupState extends State<DictionaryPopup> {
  late Future<List<DictionaryKanji>> _kanji;
  late bool _known;

  String get _wordExpression => widget.match.entries.isEmpty
      ? widget.match.matchedForm
      : widget.match.entries.first.expression;

  @override
  void initState() {
    super.initState();
    _known = widget.match.isKnown;
    _kanji = widget.service.getKanji(widget.match.matchedForm);
  }

  @override
  void didUpdateWidget(covariant DictionaryPopup oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.match != widget.match) {
      _known = widget.match.isKnown;
      _kanji = widget.service.getKanji(widget.match.matchedForm);
    }
  }

  Future<void> _toggleKnown() async {
    final next = !_known;
    if (next) {
      await widget.service.markKnown(widget.match);
    } else {
      final expression = widget.match.entries.isEmpty
          ? widget.match.matchedForm
          : widget.match.entries.first.expression;
      await widget.service.unmarkKnown(expression);
    }
    if (!mounted) {
      return;
    }
    setState(() => _known = next);
    widget.onKnownChanged?.call();
  }

  Future<void> _copy() async {
    final buffer = StringBuffer(widget.match.matchedForm);
    final reading = widget.match.reading;
    if (reading != null && reading.isNotEmpty) {
      buffer.write('【$reading】');
    }
    for (final entry in widget.match.entries) {
      buffer
        ..writeln()
        ..write('${entry.sourceName}: ')
        ..write(glossaryPlainText(entry.definitions));
    }
    await Clipboard.setData(ClipboardData(text: buffer.toString()));
    if (!mounted) {
      return;
    }
    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger?.showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context).dictionaryCopied),
        duration: const Duration(milliseconds: 1200),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.andillo;
    final theme = Theme.of(context);
    final surface = Color.alphaBlend(
      colors.bgDeep.withValues(alpha: 0.94),
      colors.surface,
    );

    return Material(
      color: Colors.transparent,
      child: Container(
        width: 390,
        constraints: BoxConstraints(maxHeight: widget.maxHeight),
        decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(AndilloRadii.lg),
          border: Border.all(
            color: colors.primary.withValues(alpha: 0.45),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.55),
              blurRadius: 34,
              offset: const Offset(0, 14),
            ),
            BoxShadow(
              color: colors.primary.withValues(alpha: 0.12),
              blurRadius: 18,
            ),
          ],
        ),
        child: SelectionArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Header(
                match: widget.match,
                known: _known,
                onCopy: _copy,
                onAskAi: widget.onAskAi,
                onClose: widget.onClose,
              ),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (widget.match.reasons.isNotEmpty) ...[
                        _DeinflectionChain(match: widget.match, l10n: l10n),
                        const SizedBox(height: 10),
                      ],
                      if (widget.match.entries.isEmpty)
                        Text(
                          l10n.dictionaryNoDefinition,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.textMuted,
                          ),
                        )
                      else
                        for (
                          var index = 0;
                          index < widget.match.entries.length;
                          index++
                        ) ...[
                          if (index > 0) const SizedBox(height: 12),
                          _EntryCard(
                            entry: widget.match.entries[index],
                            l10n: l10n,
                          ),
                        ],
                      FutureBuilder<List<DictionaryKanji>>(
                        future: _kanji,
                        builder: (context, snapshot) {
                          final kanji = snapshot.data;
                          if (kanji == null || kanji.isEmpty) {
                            return const SizedBox.shrink();
                          }
                          return _KanjiSection(entries: kanji, l10n: l10n);
                        },
                      ),
                      const SizedBox(height: 12),
                      WordNotesSection(
                        expression: _wordExpression,
                        reading: widget.match.reading,
                        dictionarySource: widget.match.entries.isEmpty
                            ? null
                            : widget.match.entries.first.sourceName,
                        compact: true,
                      ),
                    ],
                  ),
                ),
              ),
              _Footer(
                known: _known,
                onToggleKnown: _toggleKnown,
                onAddToDeck: widget.onAddToDeck,
                l10n: l10n,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.match,
    required this.known,
    required this.onCopy,
    required this.onClose,
    this.onAskAi,
  });

  final DictionaryMatch match;
  final bool known;
  final VoidCallback onCopy;
  final VoidCallback? onAskAi;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final reading = match.reading;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    Text(
                      match.matchedForm,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontFamily: 'NotoSansJP',
                        fontWeight: FontWeight.w700,
                        color: colors.primarySoft,
                      ),
                    ),
                    if (reading != null &&
                        reading.isNotEmpty &&
                        reading != match.matchedForm)
                      Text(
                        reading,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: colors.textMuted,
                        ),
                      ),
                    if (known)
                      _Pill(
                        label: l10n.dictionaryKnown,
                        color: colors.primary,
                        icon: Icons.check_circle_outline,
                      ),
                  ],
                ),
                if (match.surface != match.matchedForm)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      match.surface,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontFamily: 'NotoSansJP',
                        color: colors.textFaint,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (onAskAi != null)
            IconButton(
              tooltip: l10n.dictionaryAskAi,
              onPressed: onAskAi,
              icon: const Icon(Icons.auto_awesome, size: 18),
              color: colors.primary,
              visualDensity: VisualDensity.compact,
            ),
          IconButton(
            tooltip: l10n.dictionaryCopy,
            onPressed: onCopy,
            icon: const Icon(Icons.copy_all_outlined, size: 18),
            color: colors.textMuted,
            visualDensity: VisualDensity.compact,
          ),
          IconButton(
            tooltip: l10n.dictionaryClose,
            onPressed: onClose,
            icon: const Icon(Icons.close, size: 18),
            color: colors.textMuted,
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }
}

class _DeinflectionChain extends StatelessWidget {
  const _DeinflectionChain({required this.match, required this.l10n});

  final DictionaryMatch match;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: colors.surfaceAlt.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(AndilloRadii.sm),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l10n.dictionaryDeinflection,
            style: theme.textTheme.labelSmall?.copyWith(
              color: colors.textFaint,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${match.surface} → ${match.matchedForm}',
            style: theme.textTheme.bodySmall?.copyWith(
              fontFamily: 'NotoSansJP',
              color: colors.text,
            ),
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 4,
            runSpacing: 4,
            children: [
              for (final reason in match.reasons.reversed)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: colors.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AndilloRadii.pill),
                  ),
                  child: Text(
                    reason,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.primarySoft,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EntryCard extends StatelessWidget {
  const _EntryCard({required this.entry, required this.l10n});

  final DictionaryEntry entry;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;
    final theme = Theme.of(context);
    final frequency = parseFrequencyJson(entry.frequencyJson);
    final pitch = parsePitchJson(entry.pitchJson);

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: colors.surfaceHi.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(AndilloRadii.md),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Flexible(
                child: Text(
                  entry.sourceName,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.primary,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
              if (frequency != null) ...[
                const SizedBox(width: 8),
                _Pill(
                  label: frequency.label,
                  color: colors.amber,
                  icon: Icons.bar_chart,
                  tooltip: l10n.dictionaryFrequency,
                ),
              ],
              if (pitch != null) ...[
                const SizedBox(width: 6),
                _Pill(
                  label: pitch.patterns
                      .map(
                        (pattern) => pattern.pattern ?? '${pattern.position}',
                      )
                      .join(' / '),
                  color: colors.sky,
                  icon: Icons.graphic_eq,
                  tooltip: l10n.dictionaryPitch,
                ),
              ],
            ],
          ),
          const SizedBox(height: 6),
          if (pitch != null &&
              pitch.patterns.any((p) => p.pattern != null)) ...[
            _PitchRow(pitch: pitch),
            const SizedBox(height: 6),
          ],
          if (entry.definitions.isEmpty)
            Text(
              l10n.dictionaryNoDefinition,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.textMuted,
              ),
            )
          else
            StructuredGlossary(nodes: entry.definitions),
          if (entry.tags.isNotEmpty) ...[
            const SizedBox(height: 6),
            Wrap(
              spacing: 4,
              runSpacing: 4,
              children: [
                for (final tag in entry.tags.take(8))
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 1,
                    ),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(AndilloRadii.pill),
                      border: Border.all(color: colors.border),
                    ),
                    child: Text(
                      tag,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.textMuted,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _PitchRow extends StatelessWidget {
  const _PitchRow({required this.pitch});

  final PitchAccent pitch;

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;
    final theme = Theme.of(context);

    return Row(
      children: [
        if (pitch.reading != null)
          Text(
            pitch.reading!,
            style: theme.textTheme.labelSmall?.copyWith(
              color: colors.textFaint,
              fontFamily: 'NotoSansJP',
            ),
          ),
        const SizedBox(width: 8),
        for (final pattern in pitch.patterns)
          if (pattern.pattern != null)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: CustomPaint(
                size: Size(pattern.pattern!.length * 11.0, 18),
                painter: _PitchPainter(
                  pattern: pattern.pattern!,
                  color: colors.sky,
                ),
              ),
            ),
      ],
    );
  }
}

class _PitchPainter extends CustomPainter {
  const _PitchPainter({required this.pattern, required this.color});

  final String pattern;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (pattern.length < 2) {
      return;
    }
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final step = size.width / (pattern.length - 1);
    final high = size.height * 0.22;
    final low = size.height * 0.78;
    var previous = Offset(0, pattern[0] == 'H' ? high : low);
    for (var index = 1; index < pattern.length; index++) {
      final current = Offset(step * index, pattern[index] == 'H' ? high : low);
      canvas
        ..drawLine(previous, Offset(current.dx, previous.dy), paint)
        ..drawLine(Offset(current.dx, previous.dy), current, paint);
      previous = current;
    }
    final dotPaint = Paint()..color = color;
    for (var index = 0; index < pattern.length; index++) {
      final x = step * index;
      final y = pattern[index] == 'H' ? high : low;
      canvas.drawCircle(Offset(x, y), 2.1, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _PitchPainter oldDelegate) {
    return oldDelegate.pattern != pattern || oldDelegate.color != color;
  }
}

class _KanjiSection extends StatelessWidget {
  const _KanjiSection({required this.entries, required this.l10n});

  final List<DictionaryKanji> entries;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l10n.dictionaryKanji,
            style: theme.textTheme.labelSmall?.copyWith(
              color: colors.textFaint,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 6),
          for (final entry in entries)
            Container(
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: colors.surfaceAlt.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(AndilloRadii.md),
                border: Border.all(color: colors.border),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.character,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontFamily: 'NotoSansJP',
                      color: colors.primarySoft,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (entry.onyomi.isNotEmpty)
                          _KanjiReading(
                            label: '音',
                            values: entry.onyomi.join('、'),
                            color: colors.amber,
                          ),
                        if (entry.kunyomi.isNotEmpty)
                          _KanjiReading(
                            label: '訓',
                            values: entry.kunyomi.join('、'),
                            color: colors.sky,
                          ),
                        if (entry.meanings.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              entry.meanings.take(3).join('; '),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.text,
                              ),
                            ),
                          ),
                        if (entry.stats['strokes'] != null)
                          Text(
                            l10n.dictionaryStrokes(
                              _asInt(entry.stats['strokes']) ?? 0,
                            ),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colors.textFaint,
                            ),
                          ),
                        if (entry.stats['grade'] != null)
                          Text(
                            l10n.dictionaryGrade('${entry.stats['grade']}'),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colors.textFaint,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  static int? _asInt(Object? value) {
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.toInt();
    }
    return int.tryParse('$value');
  }
}

class _KanjiReading extends StatelessWidget {
  const _KanjiReading({
    required this.label,
    required this.values,
    required this.color,
  });

  final String label;
  final String values;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 1),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: '$label ',
              style: TextStyle(color: color, fontWeight: FontWeight.w700),
            ),
            TextSpan(text: values),
          ],
        ),
        style: theme.textTheme.bodySmall?.copyWith(fontFamily: 'NotoSansJP'),
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({
    required this.known,
    required this.onToggleKnown,
    required this.l10n,
    this.onAddToDeck,
  });

  final bool known;
  final VoidCallback onToggleKnown;
  final VoidCallback? onAddToDeck;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: colors.border)),
        color: colors.surface.withValues(alpha: 0.4),
      ),
      child: Wrap(
        spacing: 8,
        runSpacing: 4,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          TextButton.icon(
            onPressed: onToggleKnown,
            icon: Icon(known ? Icons.remove_done : Icons.done_all, size: 16),
            label: Text(
              known ? l10n.dictionaryMarkUnknown : l10n.dictionaryMarkKnown,
            ),
            style: TextButton.styleFrom(
              foregroundColor: known ? colors.textMuted : colors.primary,
              visualDensity: VisualDensity.compact,
            ),
          ),
          const SizedBox(width: 8),
          TextButton.icon(
            onPressed: onAddToDeck,
            icon: const Icon(Icons.add_card, size: 16),
            label: Text(l10n.dictionaryAddToDeck),
            style: TextButton.styleFrom(
              foregroundColor: colors.primary,
              visualDensity: VisualDensity.compact,
            ),
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.label,
    required this.color,
    this.icon,
    this.tooltip,
  });

  final String label;
  final Color color;
  final IconData? icon;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final content = Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AndilloRadii.pill),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 11, color: color),
            const SizedBox(width: 3),
          ],
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: color, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
    if (tooltip == null) {
      return content;
    }
    return Tooltip(message: tooltip, child: content);
  }
}
