import 'dart:async';

import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/theme/theme_extensions.dart';
import 'package:andillo/features/word_notes/data/word_note_repository.dart';
import 'package:andillo/features/word_notes/domain/word_note_models.dart';
import 'package:andillo/features/word_notes/presentation/word_note_editor_dialog.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:markdown_widget/markdown_widget.dart';
import 'package:material_ui/material_ui.dart';

/// Reusable word-note list used by the dictionary popup, card preview and
/// review screens.
///
/// Notes are keyed by the normalized [expression]; the section is independent
/// from mined notes/cards.
class WordNotesSection extends ConsumerStatefulWidget {
  const WordNotesSection({
    required this.expression,
    this.reading,
    this.dictionarySource,
    this.compact = false,
    this.showEmpty = true,
    super.key,
  });

  final String expression;
  final String? reading;
  final String? dictionarySource;

  /// Tighter spacing and a smaller editor for the dictionary popup.
  final bool compact;
  final bool showEmpty;

  @override
  ConsumerState<WordNotesSection> createState() => _WordNotesSectionState();
}

class _WordNotesSectionState extends ConsumerState<WordNotesSection> {
  List<WordNote> _notes = const [];
  var _loading = true;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void didUpdateWidget(covariant WordNotesSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.expression != widget.expression) {
      unawaited(_load());
    }
  }

  Future<void> _load() async {
    final expression = widget.expression.trim();
    if (expression.isEmpty) {
      if (mounted) {
        setState(() {
          _notes = const [];
          _loading = false;
        });
      }
      return;
    }
    try {
      final notes = await ref
          .read(wordNoteRepositoryProvider)
          .listForExpression(expression);
      if (!mounted) {
        return;
      }
      setState(() {
        _notes = notes;
        _loading = false;
      });
    } on Object {
      if (!mounted) {
        return;
      }
      setState(() {
        _notes = const [];
        _loading = false;
      });
    }
  }

  Future<void> _add() async {
    final id = await showDialog<String>(
      context: context,
      builder: (context) => WordNoteEditorDialog(
        expression: widget.expression,
        reading: widget.reading,
        dictionarySource: widget.dictionarySource,
      ),
    );
    if (id != null) {
      await _load();
      if (!mounted) {
        return;
      }
      _showMessage(AppLocalizations.of(context).wordNotesSaved);
    }
  }

  Future<void> _edit(WordNote note) async {
    final id = await showDialog<String>(
      context: context,
      builder: (context) => WordNoteEditorDialog(
        expression: widget.expression,
        reading: widget.reading,
        dictionarySource: widget.dictionarySource,
        note: note,
      ),
    );
    if (id != null) {
      await _load();
      if (!mounted) {
        return;
      }
      _showMessage(AppLocalizations.of(context).wordNotesSaved);
    }
  }

  Future<void> _delete(WordNote note) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.wordNotesDelete),
        content: Text(l10n.wordNotesDeleteConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.wordNotesDelete),
          ),
        ],
      ),
    );
    if (confirmed != true) {
      return;
    }
    await ref.read(wordNoteRepositoryProvider).delete(note.id);
    if (!mounted) {
      return;
    }
    await _load();
    if (!mounted) {
      return;
    }
    _showMessage(AppLocalizations.of(context).wordNotesDeleted);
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
    final theme = Theme.of(context);
    final expression = widget.expression.trim();
    if (expression.isEmpty) {
      return const SizedBox.shrink();
    }
    final count = _notes.length;

    return Container(
      padding: EdgeInsets.all(widget.compact ? 10 : 14),
      decoration: BoxDecoration(
        color: colors.surface.withValues(alpha: widget.compact ? 0.45 : 0.6),
        borderRadius: BorderRadius.circular(AndilloRadii.md),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(
                Icons.sticky_note_2_outlined,
                size: 16,
                color: colors.primary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  l10n.wordNotesTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: colors.primarySoft,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                  color: colors.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AndilloRadii.pill),
                ),
                child: Text(
                  '$count',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.primarySoft,
                  ),
                ),
              ),
              if (widget.compact)
                IconButton(
                  onPressed: _add,
                  tooltip: l10n.wordNotesAdd,
                  icon: const Icon(Icons.add, size: 18),
                  visualDensity: VisualDensity.compact,
                  color: colors.primary,
                )
              else
                TextButton.icon(
                  onPressed: _add,
                  icon: const Icon(Icons.add, size: 16),
                  label: Text(l10n.wordNotesAdd),
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    foregroundColor: colors.primary,
                  ),
                ),
            ],
          ),
          if (_loading)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: LinearProgressIndicator(
                minHeight: 2,
                color: colors.primary,
              ),
            )
          else if (_notes.isEmpty)
            if (widget.showEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  l10n.wordNotesEmpty,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.textMuted,
                  ),
                ),
              )
            else
              const SizedBox.shrink()
          else
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var index = 0; index < _notes.length; index++) ...[
                    if (index > 0) const SizedBox(height: 6),
                    _WordNoteTile(
                      note: _notes[index],
                      compact: widget.compact,
                      onEdit: () => unawaited(_edit(_notes[index])),
                      onDelete: () => unawaited(_delete(_notes[index])),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _WordNoteTile extends StatefulWidget {
  const _WordNoteTile({
    required this.note,
    required this.compact,
    required this.onEdit,
    required this.onDelete,
  });

  final WordNote note;
  final bool compact;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  State<_WordNoteTile> createState() => _WordNoteTileState();
}

class _WordNoteTileState extends State<_WordNoteTile> {
  var _expanded = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.andillo;
    final theme = Theme.of(context);
    final note = widget.note;
    final isAi = note.isAi;
    final accent = isAi ? colors.sky : colors.primary;
    final longBody =
        note.body.length > 360 || '\n'.allMatches(note.body).length > 5;

    return Container(
      padding: const EdgeInsets.fromLTRB(10, 8, 6, 8),
      decoration: BoxDecoration(
        color: colors.surfaceAlt.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(AndilloRadii.sm),
        border: Border.all(color: accent.withValues(alpha: 0.24)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              _Badge(
                label: isAi ? l10n.wordNotesAi : l10n.wordNotesManual,
                color: accent,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  note.displayTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colors.text,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              IconButton(
                tooltip: l10n.wordNotesEdit,
                onPressed: widget.onEdit,
                icon: const Icon(Icons.edit_outlined, size: 16),
                visualDensity: VisualDensity.compact,
                color: colors.textMuted,
              ),
              IconButton(
                tooltip: l10n.wordNotesDelete,
                onPressed: widget.onDelete,
                icon: const Icon(Icons.delete_outline, size: 16),
                visualDensity: VisualDensity.compact,
                color: colors.textMuted,
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(right: 4, bottom: 2),
            child: Text(
              [
                _dateLabel(note.updatedAt),
                if (note.aiAction != null)
                  l10n.wordNotesAiContext(note.aiAction!),
              ].join(' · '),
              style: theme.textTheme.labelSmall?.copyWith(
                color: colors.textFaint,
              ),
            ),
          ),
          ClipRect(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: longBody && !_expanded ? 110 : double.infinity,
              ),
              child: MarkdownBlock(
                data: note.body,
                config: MarkdownConfig.darkConfig.copy(
                  configs: [
                    PConfig(
                      textStyle:
                          (theme.textTheme.bodySmall ??
                                  const TextStyle(fontSize: 12))
                              .copyWith(color: colors.text, height: 1.4),
                    ),
                  ],
                ),
                selectable: false,
              ),
            ),
          ),
          if (longBody)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () => setState(() => _expanded = !_expanded),
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                ),
                child: Text(
                  _expanded ? l10n.wordNotesShowLess : l10n.wordNotesShowMore,
                ),
              ),
            ),
        ],
      ),
    );
  }

  static String _dateLabel(DateTime value) {
    final local = value.toLocal();
    String two(int number) => number.toString().padLeft(2, '0');
    return '${local.year}-${two(local.month)}-${two(local.day)} '
        '${two(local.hour)}:${two(local.minute)}';
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AndilloRadii.pill),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: color, fontWeight: FontWeight.w600),
      ),
    );
  }
}
