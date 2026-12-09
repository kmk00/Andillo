import 'dart:async';

import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/theme/theme_extensions.dart';
import 'package:andillo/features/word_notes/data/word_note_repository.dart';
import 'package:andillo/features/word_notes/domain/word_note_models.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:markdown_widget/markdown_widget.dart';
import 'package:material_ui/material_ui.dart';

/// Creates or edits a note attached to a dictionary expression.
class WordNoteEditorDialog extends ConsumerStatefulWidget {
  const WordNoteEditorDialog({
    required this.expression,
    this.reading,
    this.dictionarySource,
    this.note,
    this.initialBody,
    this.initialTitle,
    this.origin = WordNoteOrigin.manual,
    this.aiAction,
    this.aiProfileId,
    this.aiContext,
    super.key,
  });

  final String expression;
  final String? reading;
  final String? dictionarySource;
  final WordNote? note;
  final String? initialBody;
  final String? initialTitle;
  final WordNoteOrigin origin;
  final String? aiAction;
  final String? aiProfileId;
  final String? aiContext;

  @override
  ConsumerState<WordNoteEditorDialog> createState() =>
      _WordNoteEditorDialogState();
}

class _WordNoteEditorDialogState extends ConsumerState<WordNoteEditorDialog> {
  late final TextEditingController _title;
  late final TextEditingController _body;
  var _preview = false;
  var _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(
      text: widget.note?.title ?? widget.initialTitle ?? '',
    );
    _body = TextEditingController(
      text: widget.note?.body ?? widget.initialBody ?? '',
    );
  }

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final body = _body.text.trim();
    if (body.isEmpty) {
      setState(() => _error = l10n.wordNotesBodyRequired);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    final repository = ref.read(wordNoteRepositoryProvider);
    try {
      final input = WordNoteInput(
        expression: widget.expression,
        reading: widget.note?.reading ?? widget.reading,
        dictionarySource:
            widget.note?.dictionarySource ?? widget.dictionarySource,
        title: _title.text.trim(),
        body: body,
        origin: widget.note?.origin ?? widget.origin,
        aiAction: widget.note?.aiAction ?? widget.aiAction,
        aiProfileId: widget.note?.aiProfileId ?? widget.aiProfileId,
        aiContext: widget.note?.aiContext ?? widget.aiContext,
      );
      final existing = widget.note;
      final String id;
      if (existing == null) {
        id = await repository.create(input);
      } else {
        await repository.update(existing.id, input);
        id = existing.id;
      }
      if (mounted) {
        Navigator.of(context).pop(id);
      }
    } on Object catch (error) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = '$error';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.andillo;
    final theme = Theme.of(context);
    final isAi = (widget.note?.origin ?? widget.origin) == WordNoteOrigin.ai;

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.enter, control: true): () =>
            unawaited(_save()),
        const SingleActivator(LogicalKeyboardKey.escape): () =>
            Navigator.of(context).maybePop(),
      },
      child: Focus(
        autofocus: true,
        child: Dialog(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640, maxHeight: 760),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Icon(Icons.sticky_note_2_outlined, color: colors.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          widget.note == null
                              ? l10n.wordNotesAdd
                              : l10n.wordNotesEdit,
                          style: theme.textTheme.titleLarge,
                        ),
                      ),
                      _OriginBadge(isAi: isAi, l10n: l10n),
                      IconButton(
                        tooltip: l10n.dictionaryClose,
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${widget.expression}'
                    '${widget.reading == null ? '' : ' · ${widget.reading}'}',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontFamily: 'NotoSansJP',
                      color: colors.primarySoft,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _title,
                    decoration: InputDecoration(
                      labelText: l10n.wordNotesTitleField,
                      border: const OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Text(
                        l10n.wordNotesBody,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: colors.textMuted,
                        ),
                      ),
                      const Spacer(),
                      SegmentedButton<bool>(
                        showSelectedIcon: false,
                        segments: [
                          ButtonSegment(
                            value: false,
                            icon: const Icon(Icons.edit_outlined, size: 16),
                            label: Text(l10n.wordNotesWrite),
                          ),
                          ButtonSegment(
                            value: true,
                            icon: const Icon(
                              Icons.visibility_outlined,
                              size: 16,
                            ),
                            label: Text(l10n.wordNotesPreview),
                          ),
                        ],
                        selected: {_preview},
                        onSelectionChanged: (value) =>
                            setState(() => _preview = value.first),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (_preview)
                    Container(
                      constraints: const BoxConstraints(minHeight: 160),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: BorderRadius.circular(AndilloRadii.md),
                        border: Border.all(color: colors.border),
                      ),
                      child: _body.text.trim().isEmpty
                          ? Text(
                              l10n.wordNotesEmpty,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.textMuted,
                              ),
                            )
                          : MarkdownBlock(
                              data: _body.text,
                              config: MarkdownConfig.darkConfig,
                            ),
                    )
                  else
                    TextField(
                      controller: _body,
                      minLines: 8,
                      maxLines: 16,
                      keyboardType: TextInputType.multiline,
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(
                        hintText: '# mnemonic\n\n- pitch accent\n- example',
                        border: OutlineInputBorder(),
                        alignLabelWithHint: true,
                      ),
                    ),
                  if (_error != null) ...[
                    const SizedBox(height: 8),
                    Text(_error!, style: TextStyle(color: colors.coral)),
                  ],
                  const SizedBox(height: 14),
                  Text(
                    l10n.wordNotesLocalHint,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.textFaint,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: _saving
                            ? null
                            : () => Navigator.of(context).pop(),
                        child: Text(l10n.commonCancel),
                      ),
                      const SizedBox(width: 8),
                      FilledButton.icon(
                        onPressed: _saving ? null : _save,
                        icon: const Icon(Icons.check, size: 18),
                        label: Text(l10n.wordNotesSave),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OriginBadge extends StatelessWidget {
  const _OriginBadge({required this.isAi, required this.l10n});

  final bool isAi;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;
    final color = isAi ? colors.sky : colors.primary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AndilloRadii.pill),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        isAi ? l10n.wordNotesAi : l10n.wordNotesManual,
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: color, fontWeight: FontWeight.w600),
      ),
    );
  }
}
