import 'dart:async';

import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/theme/theme_extensions.dart';
import 'package:andillo/features/ai/data/ai_client.dart';
import 'package:andillo/features/ai/data/ai_profile_repository.dart';
import 'package:andillo/features/ai/domain/ai_models.dart';
import 'package:andillo/features/ai/domain/prompt_builder.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:markdown_widget/markdown_widget.dart';
import 'package:material_ui/material_ui.dart';

/// Generates Markdown for a word note using the configured AI profile.
///
/// Generation only starts after an explicit tap on the Generate button. The
/// dialog returns the generated Markdown, which the editor inserts into the
/// note body.
class WordNoteAiDialog extends ConsumerStatefulWidget {
  const WordNoteAiDialog({
    required this.expression,
    this.reading,
    this.existingNotes = '',
    this.onOpenSettings,
    super.key,
  });

  final String expression;
  final String? reading;

  /// Existing note text passed as context. It is never sent unless the user
  /// explicitly starts generation.
  final String existingNotes;
  final VoidCallback? onOpenSettings;

  @override
  ConsumerState<WordNoteAiDialog> createState() => _WordNoteAiDialogState();
}

class _WordNoteAiDialogState extends ConsumerState<WordNoteAiDialog> {
  final TextEditingController _prompt = TextEditingController();
  AiProfile? _profile;
  var _loadingProfile = true;
  var _hasKey = false;
  AiAction _action = AiAction.explainWord;
  var _answer = '';
  String? _error;
  var _streaming = false;
  AiCancelToken? _token;
  StreamSubscription<AiChunk>? _subscription;

  static const List<AiAction> _actions = [
    AiAction.explainWord,
    AiAction.kanjiBreakdown,
    AiAction.examples,
    AiAction.quiz,
    AiAction.translate,
  ];

  static const _examplesGuard =
      'The user explicitly chose Examples. Return usage examples only; do not '
      'explain the form, grammar, or conjugation of the selected word.';

  @override
  void initState() {
    super.initState();
    unawaited(_loadProfile());
  }

  @override
  void dispose() {
    _token?.cancel();
    unawaited(_subscription?.cancel());
    _prompt.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    try {
      final repository = ref.read(aiProfileRepositoryProvider);
      final profile = await repository.activeProfile();
      var hasKey = false;
      if (profile != null) {
        hasKey = await repository.hasKey(profile);
      }
      if (!mounted) {
        return;
      }
      setState(() {
        _profile = profile;
        _hasKey = hasKey;
        _loadingProfile = false;
      });
    } on Object {
      if (!mounted) {
        return;
      }
      setState(() {
        _profile = null;
        _hasKey = false;
        _loadingProfile = false;
      });
    }
  }

  Future<void> _generate() async {
    final l10n = AppLocalizations.of(context);
    final profile = _profile;
    if (profile == null) {
      return;
    }
    if (profile.requiresKey && !_hasKey) {
      setState(() => _error = l10n.aiNoKey);
      return;
    }
    _token?.cancel();
    await _subscription?.cancel();
    if (!mounted) {
      return;
    }
    final token = AiCancelToken();
    _token = token;
    final question = _prompt.text.trim();
    final notes = widget.existingNotes.trim();
    final instructions = [
      if (profile.customInstruction != null) profile.customInstruction!,
      if (_action == AiAction.examples) _examplesGuard,
      if (notes.isNotEmpty)
        'Existing word notes for context. Do not repeat them verbatim; build on them when useful:\n$notes',
    ].join('\n\n');
    final aiContext = AiContext(
      locale: Localizations.localeOf(context).languageCode,
      currentLine: AiLine(text: widget.expression),
      selectedWord: AiWordContext(
        expression: widget.expression,
        matchedForm: widget.expression,
        reading: widget.reading,
      ),
      userQuestion: question.isEmpty ? null : question,
      customInstruction: instructions.trim().isEmpty ? null : instructions,
    );
    final messages = const PromptBuilder().build(
      context: aiContext,
      action: _action,
      preset: profile.costPreset,
    );
    final buffer = StringBuffer();
    setState(() {
      _answer = '';
      _error = null;
      _streaming = true;
    });

    _subscription = ref
        .read(aiClientProvider)
        .streamChat(
          profile: profile,
          messages: messages,
          cancelToken: token,
          maxTokens: profile.effectiveMaxTokens,
        )
        .listen(
          (chunk) {
            if (!mounted || token.isCancelled) {
              return;
            }
            if (chunk.delta.isNotEmpty) {
              buffer.write(chunk.delta);
            }
            setState(() {
              _answer = buffer.toString();
              if (chunk.done) {
                _streaming = false;
              }
            });
          },
          onError: (Object error, StackTrace stackTrace) {
            if (!mounted) {
              return;
            }
            setState(() {
              _streaming = false;
              _error = error is AiFailure
                  ? error.message
                  : l10n.wordNotesAiFailed('$error');
            });
          },
          onDone: () {
            if (!mounted) {
              return;
            }
            final text = buffer.toString().trim();
            setState(() {
              _streaming = false;
              if (text.isEmpty && !token.isCancelled) {
                _error = l10n.wordNotesAiEmptyAnswer;
              }
            });
          },
          cancelOnError: true,
        );
  }

  void _stop() {
    _token?.cancel();
    unawaited(_subscription?.cancel());
    setState(() => _streaming = false);
  }

  void _insert() {
    final answer = _answer.trim();
    if (answer.isEmpty) {
      return;
    }
    Navigator.of(context).pop(answer);
  }

  void _close() {
    _stop();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.andillo;
    final theme = Theme.of(context);
    final canGenerate = _profile != null && !_streaming;

    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560, maxHeight: 720),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(Icons.auto_awesome, color: colors.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.wordNotesGenerateAiTitle,
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.dictionaryClose,
                    onPressed: _close,
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '${widget.expression}'
                '${widget.reading == null ? '' : ' · ${widget.reading}'}',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontFamily: 'NotoSansJP',
                  color: colors.primarySoft,
                ),
              ),
              const SizedBox(height: 14),
              if (_loadingProfile)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (_profile == null)
                _buildNoProfile(l10n, colors, theme)
              else ...[
                Text(
                  l10n.wordNotesAiCategory,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colors.textMuted,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final action in _actions)
                      FilterChip(
                        label: Text(_actionLabel(l10n, action)),
                        selected: _action == action,
                        onSelected: _streaming
                            ? null
                            : (_) => setState(() => _action = action),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _prompt,
                  enabled: !_streaming,
                  minLines: 2,
                  maxLines: 4,
                  decoration: InputDecoration(
                    labelText: l10n.wordNotesAiCustomPrompt,
                    hintText: l10n.wordNotesAiCustomPromptHint,
                    border: const OutlineInputBorder(),
                    alignLabelWithHint: true,
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 10),
                  Text(_error!, style: TextStyle(color: colors.coral)),
                  if (_profile != null && widget.onOpenSettings != null)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton(
                        onPressed: widget.onOpenSettings,
                        child: Text(l10n.aiConfigure),
                      ),
                    ),
                ],
                const SizedBox(height: 12),
                Row(
                  children: [
                    if (_streaming)
                      OutlinedButton.icon(
                        onPressed: _stop,
                        icon: const Icon(Icons.stop, size: 18),
                        label: Text(l10n.aiStop),
                      )
                    else
                      FilledButton.icon(
                        onPressed: canGenerate ? _generate : null,
                        icon: const Icon(Icons.auto_awesome, size: 18),
                        label: Text(l10n.wordNotesAiGenerate),
                      ),
                    const Spacer(),
                    TextButton(
                      onPressed: _streaming ? null : _close,
                      child: Text(l10n.commonCancel),
                    ),
                  ],
                ),
                if (_streaming)
                  const Padding(
                    padding: EdgeInsets.only(top: 10),
                    child: LinearProgressIndicator(minHeight: 2),
                  ),
                if (_answer.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Container(
                    constraints: const BoxConstraints(maxHeight: 260),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(AndilloRadii.md),
                      border: Border.all(color: colors.border),
                    ),
                    child: SingleChildScrollView(
                      child: MarkdownBlock(
                        data: _answer,
                        config: MarkdownConfig.darkConfig,
                        selectable: false,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  FilledButton.icon(
                    onPressed: _streaming ? null : _insert,
                    icon: const Icon(Icons.playlist_add_check, size: 18),
                    label: Text(l10n.wordNotesAiInsert),
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNoProfile(
    AppLocalizations l10n,
    AndilloColors colors,
    ThemeData theme,
  ) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.auto_awesome_outlined, size: 44, color: colors.primary),
        const SizedBox(height: 10),
        Text(
          l10n.wordNotesAiNoProfile,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(color: colors.textMuted),
        ),
        const SizedBox(height: 14),
        if (widget.onOpenSettings != null)
          FilledButton.icon(
            onPressed: widget.onOpenSettings,
            icon: const Icon(Icons.settings_outlined, size: 18),
            label: Text(l10n.wordNotesAiOpenSettings),
          ),
      ],
    );
  }

  static String _actionLabel(AppLocalizations l10n, AiAction action) {
    return switch (action) {
      AiAction.explainLine => l10n.aiExplainLine,
      AiAction.explainWord => l10n.aiExplainWord,
      AiAction.kanjiBreakdown => l10n.aiKanji,
      AiAction.translate => l10n.aiTranslate,
      AiAction.examples => l10n.aiExamples,
      AiAction.quiz => l10n.aiQuiz,
      AiAction.draftCard => l10n.aiDraftAction,
      AiAction.custom => l10n.aiAsk,
    };
  }
}
