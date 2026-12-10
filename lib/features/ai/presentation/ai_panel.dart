import 'dart:async';

import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/theme/theme_extensions.dart';
import 'package:andillo/features/ai/data/ai_client.dart';
import 'package:andillo/features/ai/data/ai_context_repository.dart';
import 'package:andillo/features/ai/data/ai_conversation_repository.dart';
import 'package:andillo/features/ai/data/ai_profile_repository.dart';
import 'package:andillo/features/ai/data/ai_prompt_preset_repository.dart';
import 'package:andillo/features/ai/domain/ai_models.dart';
import 'package:andillo/features/ai/domain/prompt_builder.dart';
import 'package:andillo/features/ai/presentation/ai_card_draft_dialog.dart';
import 'package:andillo/features/ai/presentation/ai_mascot.dart';
import 'package:andillo/features/settings/data/preferences_repository.dart';
import 'package:andillo/features/word_notes/data/word_note_repository.dart';
import 'package:andillo/features/word_notes/domain/word_note_models.dart';
import 'package:andillo/features/word_notes/presentation/word_note_editor_dialog.dart';
import 'package:andillo/features/word_notes/presentation/word_notes_section.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:markdown_widget/markdown_widget.dart';
import 'package:material_ui/material_ui.dart';

class AiPanel extends ConsumerStatefulWidget {
  const AiPanel({
    required this.locale,
    required this.currentLine,
    required this.previousLines,
    required this.onClose,
    required this.onConfigure,
    this.showTitle,
    this.episodeLabel,
    this.selectedWord,
    this.initialAction = AiAction.explainLine,
    this.autoRun = false,
    this.runRequest = 0,
    this.playbackContext,
    this.onActionChanged,
    super.key,
  });

  final String locale;
  final AiLine currentLine;
  final List<AiLine> previousLines;
  final String? showTitle;
  final String? episodeLabel;
  final AiWordContext? selectedWord;
  final AiAction initialAction;
  final bool autoRun;
  final int runRequest;
  final AiPlaybackContext? playbackContext;
  final ValueChanged<AiAction>? onActionChanged;
  final VoidCallback onClose;
  final VoidCallback onConfigure;

  static bool isWordAction(AiAction action) {
    return action == AiAction.explainWord ||
        action == AiAction.kanjiBreakdown ||
        action == AiAction.examples ||
        action == AiAction.quiz ||
        action == AiAction.draftCard;
  }

  @override
  ConsumerState<AiPanel> createState() => _AiPanelState();
}

class _AiPanelState extends ConsumerState<AiPanel> {
  final _question = TextEditingController();
  AiProfile? _profile;
  var _loadingProfile = true;
  var _hasKey = false;
  late AiAction _action = widget.initialAction;
  var _answer = '';
  var _error = '';
  var _streaming = false;
  var _cacheHit = false;
  AiQuiz? _quiz;
  int? _selectedQuizOption;
  Map<String, dynamic>? _usage;
  AiCardDraft? _draft;
  List<AiPromptPreset> _presets = const [];
  AiPromptPreset? _activePreset;
  int _relatedCount = 0;
  int _reactionVariant = 0;
  AiCancelToken? _token;
  StreamSubscription<AiChunk>? _subscription;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_loadProfile(autoRun: widget.autoRun));
    });
  }

  @override
  void didUpdateWidget(covariant AiPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.runRequest != widget.runRequest) {
      _action = widget.initialAction;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        unawaited(_run(_action));
      });
      return;
    }
    final wordChanged =
        oldWidget.selectedWord?.expression != widget.selectedWord?.expression ||
        oldWidget.currentLine.text != widget.currentLine.text;
    if (wordChanged && widget.autoRun && widget.selectedWord != null) {
      // Keep word actions (Examples, Kanji, Quiz, Draft card, Word) when a new
      // word arrives from the dictionary. Only fall back to Explain word for
      // line-only actions.
      final action = AiPanel.isWordAction(_action)
          ? _action
          : AiAction.explainWord;
      _action = action;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        widget.onActionChanged?.call(action);
        unawaited(_run(action));
      });
    }
  }

  void _setAction(AiAction action) {
    if (_action == action) {
      return;
    }
    setState(() => _action = action);
    widget.onActionChanged?.call(action);
  }

  @override
  void dispose() {
    _token?.cancel();
    unawaited(_subscription?.cancel());
    _question.dispose();
    super.dispose();
  }

  Future<void> _loadProfile({bool autoRun = false}) async {
    final repository = ref.read(aiProfileRepositoryProvider);
    final profile = await repository.activeProfile();
    var hasKey = false;
    if (profile != null) {
      hasKey = await repository.hasKey(profile);
    }
    final presets = await ref.read(aiPromptPresetRepositoryProvider).list();
    if (!mounted) {
      return;
    }
    setState(() {
      _profile = profile;
      _hasKey = hasKey;
      _loadingProfile = false;
      _presets = presets;
      if (_activePreset != null &&
          !presets.any((preset) => preset.id == _activePreset!.id)) {
        _activePreset = null;
      }
    });
    if (autoRun && profile != null) {
      await _run(_action);
    }
  }

  bool _usesSelectedWord(AiAction action) => AiPanel.isWordAction(action);

  bool get _needsSelectedWord => _needsWordFor(_action);

  bool _needsWordFor(AiAction action) {
    // Quiz and draft card can also be generated from the current line alone.
    if (action == AiAction.quiz || action == AiAction.draftCard) {
      return false;
    }
    return _usesSelectedWord(action) && widget.selectedWord == null;
  }

  AiContext _context({required AiAction action, String? question}) {
    return AiContext(
      locale: widget.locale,
      showTitle: widget.showTitle,
      episodeLabel: widget.episodeLabel,
      previousLines:
          (ref.read(appPreferencesProvider).value?.aiIncludePreviousLines ??
              true)
          ? widget.previousLines
          : const [],
      currentLine: widget.currentLine,
      selectedWord: _usesSelectedWord(action) ? widget.selectedWord : null,
      userQuestion: question,
    );
  }

  Future<void> _run(
    AiAction action, {
    bool regenerate = false,
    String? question,
  }) async {
    _setAction(action);
    _reactionVariant++;
    final profile = _profile;
    final l10n = AppLocalizations.of(context);
    if (profile == null) {
      setState(() => _error = l10n.aiNoProfiles);
      return;
    }
    if (profile.requiresKey && !_hasKey) {
      setState(() => _error = l10n.aiNoKey);
      return;
    }
    if (_needsWordFor(action)) {
      setState(() {
        _action = action;
        _error = '';
        _answer = '';
        _quiz = null;
        _selectedQuizOption = null;
        _cacheHit = false;
        _streaming = false;
      });
      return;
    }
    _token?.cancel();
    await _subscription?.cancel();
    final token = AiCancelToken();
    _token = token;
    final baseContext = _context(action: action, question: question);
    var relatedNotes = const <AiRelatedNote>[];
    try {
      relatedNotes = await ref
          .read(aiContextRepositoryProvider)
          .findRelatedNotes(
            context: baseContext,
            limit: profile.costPreset.relatedNoteLimit,
          );
    } on Object {
      relatedNotes = const [];
    }
    final instruction = [
      if (profile.customInstruction != null) profile.customInstruction!,
      if (_activePreset != null) _activePreset!.instruction,
    ].join('\n');
    final aiContext = baseContext.copyWith(
      relatedNotes: relatedNotes,
      customInstruction: instruction.trim().isEmpty ? null : instruction,
    );
    final conversations = ref.read(aiConversationRepositoryProvider);
    final cacheKey = conversations.cacheKey(
      profile: profile,
      action: action,
      context: aiContext,
    );
    setState(() {
      _action = action;
      _error = '';
      _answer = '';
      _quiz = null;
      _draft = null;
      _selectedQuizOption = null;
      _usage = null;
      _cacheHit = false;
      _streaming = true;
      _relatedCount = relatedNotes.length;
    });

    if (!regenerate) {
      final cached = await conversations.getCached(cacheKey);
      if (cached != null && cached.isNotEmpty && mounted) {
        setState(() {
          _answer = cached;
          _quiz = action == AiAction.quiz ? AiQuiz.tryParse(cached) : null;
          _draft = action == AiAction.draftCard
              ? AiCardDraft.tryParse(cached)
              : null;
          _selectedQuizOption = null;
          _cacheHit = true;
          _streaming = false;
        });
        return;
      }
    }

    try {
      final lineTitle = widget.currentLine.text.length > 120
          ? widget.currentLine.text.substring(0, 120)
          : widget.currentLine.text;
      final wordTitle = _usesSelectedWord(action) && widget.selectedWord != null
          ? ' :: ${widget.selectedWord!.expression}'
          : '';
      final threadId = await conversations.ensureThread(
        action: action,
        title: '$lineTitle$wordTitle',
      );
      final messages = const PromptBuilder().build(
        context: aiContext,
        action: action,
        preset: profile.costPreset,
      );
      final userLine = question == null || question.isEmpty
          ? '[${action.value}] ${widget.currentLine.text}'
          : '[${action.value}] ${widget.currentLine.text}\n$question';
      await conversations.append(
        threadId: threadId,
        role: 'user',
        content: userLine,
      );
      final buffer = StringBuffer();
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
                _usage = chunk.usage ?? _usage;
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
                _error = error is AiFailure ? _errorMessage(error) : '$error';
              });
            },
            onDone: () {
              final text = buffer.toString();
              if (mounted) {
                setState(() {
                  _streaming = false;
                  if (action == AiAction.quiz) {
                    _quiz = AiQuiz.tryParse(text);
                  }
                  if (action == AiAction.draftCard) {
                    _draft = AiCardDraft.tryParse(text);
                  }
                });
              }
              if (text.isNotEmpty) {
                unawaited(
                  conversations.append(
                    threadId: threadId,
                    role: 'assistant',
                    content: text,
                    model: profile.model,
                    usage: _usage,
                  ),
                );
                if (!token.isCancelled) {
                  unawaited(conversations.putCached(cacheKey, text));
                }
              }
            },
            cancelOnError: true,
          );
    } on AiFailure catch (error) {
      if (mounted) {
        setState(() {
          _streaming = false;
          _error = _errorMessage(error);
        });
      }
    } on Object catch (error) {
      if (mounted) {
        setState(() {
          _streaming = false;
          _error = '$error';
        });
      }
    }
  }

  String _errorMessage(AiFailure failure) {
    return switch (failure.type) {
      AiFailureType.auth =>
        '${failure.message}\n${AppLocalizations.of(context).aiConfigure}',
      AiFailureType.network =>
        '${failure.message}\n${AppLocalizations.of(context).aiLocalHint}',
      _ => failure.message,
    };
  }

  void _stop() {
    _token?.cancel();
    unawaited(_subscription?.cancel());
    setState(() => _streaming = false);
  }

  Future<void> _copy() async {
    if (_answer.isEmpty) {
      return;
    }
    await Clipboard.setData(ClipboardData(text: _answer));
    if (mounted) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).aiCopied),
          duration: const Duration(seconds: 1),
        ),
      );
    }
  }

  Future<void> _saveToWordNotes() async {
    final l10n = AppLocalizations.of(context);
    final word = widget.selectedWord;
    final body = _answer.trim();
    if (body.isEmpty) {
      return;
    }
    if (word == null) {
      _showNoteMessage(l10n.wordNotesNeedWord);
      return;
    }
    final repository = ref.read(wordNoteRepositoryProvider);
    final action = _action;
    final existing = await repository.findAiDuplicate(
      expression: word.expression,
      aiAction: action.value,
    );
    if (!mounted) {
      return;
    }
    if (existing != null) {
      final choice = await showDialog<String>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l10n.wordNotesDuplicateTitle),
          content: Text(l10n.wordNotesDuplicateBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.commonCancel),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop('append'),
              child: Text(l10n.wordNotesAppend),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop('replace'),
              child: Text(l10n.wordNotesReplace),
            ),
          ],
        ),
      );
      if (!mounted || choice == null) {
        return;
      }
      if (choice == 'replace') {
        await repository.replaceBody(existing.id, body);
        if (mounted) {
          _showNoteMessage(l10n.wordNotesAiReplaced);
        }
      } else if (choice == 'append') {
        await repository.appendBody(existing.id, body);
        if (mounted) {
          _showNoteMessage(l10n.wordNotesAiAppended);
        }
      }
      return;
    }
    final dictionarySource = word.definitions.isEmpty
        ? null
        : word.definitions.first.source;
    final noteId = await showDialog<String>(
      context: context,
      builder: (context) => WordNoteEditorDialog(
        expression: word.expression,
        reading: word.reading,
        dictionarySource: dictionarySource,
        initialTitle: '${_actionLabel(l10n, action)} · ${word.expression}',
        initialBody: body,
        origin: WordNoteOrigin.ai,
        aiAction: action.value,
        aiProfileId: _profile?.id,
        aiContext: widget.currentLine.text,
      ),
    );
    if (noteId != null && mounted) {
      _showNoteMessage(l10n.wordNotesAiSaved);
    }
  }

  void _showNoteMessage(String message) {
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 1)),
    );
  }

  Future<void> _openDraft() async {
    final draft = _draft;
    if (draft == null) {
      return;
    }
    final l10n = AppLocalizations.of(context);
    final noteId = await showDialog<String>(
      context: context,
      builder: (context) => AiCardDraftDialog(
        draft: draft,
        sourceTitle: widget.showTitle,
        sourceEpisodeLabel: widget.episodeLabel,
        playbackContext: widget.playbackContext,
      ),
    );
    if (noteId != null && mounted) {
      ScaffoldMessenger.maybeOf(context)
          ?.showSnackBar(SnackBar(content: Text(l10n.aiDraftSaved)));
    }
  }

  void _sendQuestion() {
    final question = _question.text.trim();
    if (question.isEmpty || _streaming) {
      return;
    }
    unawaited(_run(AiAction.custom, question: question, regenerate: true));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.andillo;
    final theme = Theme.of(context);
    final preferences = ref.watch(appPreferencesProvider).value;
    final mascotEnabled = preferences?.mascotEnabled ?? true;
    final mascotState = aiMascotStateFor(
      loadingProfile: _loadingProfile,
      hasProfile: _profile != null,
      error: _error,
      streaming: _streaming,
      answer: _answer,
      selectedQuizOption: _selectedQuizOption,
      quizAnswerIndex: _quiz?.answerIndex,
    );
    final showMascotReaction =
        mascotEnabled &&
        !_needsSelectedWord &&
        ((_answer.isNotEmpty && !_streaming) || _error.isNotEmpty);
    final reducedMotion = context.andilloReducedMotion;

    return Container(
      decoration: BoxDecoration(
        color: colors.bgDeep.withValues(alpha: 0.94),
        border: Border(left: BorderSide(color: colors.border)),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 6, 8),
            child: Row(
              children: [
                if (mascotEnabled)
                  AiMascot(
                    state: mascotState,
                    size: 32,
                    animate: !reducedMotion,
                    variant: _reactionVariant,
                  )
                else
                  Icon(Icons.auto_awesome, color: colors.primary, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.aiPanelTitle,
                        style: theme.textTheme.titleSmall,
                      ),
                      if (_profile != null)
                        Text(
                          '${_profile!.name} · ${_profile!.model}',
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colors.textFaint,
                          ),
                        ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => unawaited(_loadProfile()),
                  tooltip: l10n.aiProfiles,
                  icon: const Icon(Icons.refresh, size: 18),
                  visualDensity: VisualDensity.compact,
                ),
                IconButton(
                  onPressed: widget.onConfigure,
                  tooltip: l10n.aiSettings,
                  icon: const Icon(Icons.settings_outlined, size: 18),
                  visualDensity: VisualDensity.compact,
                ),
                IconButton(
                  onPressed: widget.onClose,
                  tooltip: l10n.dictionaryClose,
                  icon: const Icon(Icons.close, size: 18),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          if (mascotEnabled && !_needsSelectedWord && !showMascotReaction)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
              child: AiMascotBubble(state: mascotState),
            ),
          if (_loadingProfile)
            const Expanded(child: Center(child: CircularProgressIndicator()))
          else if (_profile == null)
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.auto_awesome_outlined,
                        size: 44,
                        color: colors.primary,
                      ),
                      const SizedBox(height: 8),
                      Text(l10n.aiNoProfiles, textAlign: TextAlign.center),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: widget.onConfigure,
                        child: Text(l10n.aiConfigure),
                      ),
                    ],
                  ),
                ),
              ),
            )
          else ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
              child: Wrap(
                spacing: 5,
                runSpacing: 5,
                children: [
                  for (final action in const [
                    AiAction.explainLine,
                    AiAction.explainWord,
                    AiAction.kanjiBreakdown,
                    AiAction.translate,
                    AiAction.examples,
                    AiAction.quiz,
                    AiAction.draftCard,
                  ])
                    FilterChip(
                      label: Text(_actionLabel(l10n, action)),
                      selected: _action == action,
                      onSelected: _streaming
                          ? null
                          : (_) => unawaited(_run(action)),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
              child: Text(
                l10n.aiShiftRightClickHint,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colors.textFaint,
                ),
              ),
            ),
            if (_presets.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
                child: Row(
                  children: [
                    Text(
                      l10n.aiPromptPreset,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.textFaint,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButton<AiPromptPreset?>(
                        value: _activePreset,
                        isExpanded: true,
                        hint: Text(l10n.aiPromptPresetNone),
                        items: [
                          DropdownMenuItem<AiPromptPreset?>(
                            child: Text(l10n.aiPromptPresetNone),
                          ),
                          for (final preset in _presets)
                            DropdownMenuItem<AiPromptPreset?>(
                              value: preset,
                              child: Text(preset.name),
                            ),
                        ],
                        onChanged: _streaming
                            ? null
                            : (value) => setState(() => _activePreset = value),
                      ),
                    ),
                    if (_relatedCount > 0)
                      Tooltip(
                        message: l10n.aiRelatedNotes(_relatedCount),
                        child: Icon(
                          Icons.link,
                          size: 16,
                          color: colors.primary,
                        ),
                      ),
                  ],
                ),
              ),
            if (_usesSelectedWord(_action) && widget.selectedWord != null) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: colors.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(AndilloRadii.pill),
                    ),
                    child: Text(
                      '${widget.selectedWord!.expression}'
                      '${widget.selectedWord!.reading == null ? '' : ' · ${widget.selectedWord!.reading}'}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.primarySoft,
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
                child: WordNotesSection(
                  expression: widget.selectedWord!.expression,
                  reading: widget.selectedWord!.reading,
                  dictionarySource: widget.selectedWord!.definitions.isEmpty
                      ? null
                      : widget.selectedWord!.definitions.first.source,
                  compact: true,
                  showEmpty: false,
                ),
              ),
            ],
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
                child: _needsSelectedWord
                    ? _buildSelectWordHint(l10n, colors, theme)
                    : _buildResponse(l10n, colors, theme),
              ),
            ),
            if (showMascotReaction)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 240),
                      child: AiMascotBubble(state: mascotState, showTail: true),
                    ),
                    const SizedBox(height: 8),
                    AiMascotSticker(
                      state: mascotState,
                      size: 112,
                      variant: _reactionVariant,
                      animate: !reducedMotion,
                    ),
                  ],
                ),
              ),
            if (!_needsSelectedWord)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _question,
                            enabled: !_streaming,
                            onSubmitted: (_) => _sendQuestion(),
                            decoration: InputDecoration(
                              hintText: l10n.aiQuestionHint,
                              border: const OutlineInputBorder(),
                              isDense: true,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        IconButton.filled(
                          onPressed: _streaming ? _stop : _sendQuestion,
                          icon: Icon(_streaming ? Icons.stop : Icons.send),
                          tooltip: _streaming ? l10n.aiStop : l10n.aiSend,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        if (_cacheHit)
                          Text(
                            l10n.aiCacheHit,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colors.amber,
                            ),
                          ),
                        const Spacer(),
                        if (_answer.isNotEmpty)
                          IconButton(
                            onPressed: _copy,
                            tooltip: l10n.aiCopy,
                            icon: const Icon(Icons.copy_all_outlined, size: 18),
                            visualDensity: VisualDensity.compact,
                          ),
                        if (_answer.isNotEmpty)
                          IconButton(
                            onPressed: _streaming ? null : _saveToWordNotes,
                            tooltip: l10n.wordNotesSaveFromAi,
                            icon: const Icon(
                              Icons.sticky_note_2_outlined,
                              size: 18,
                            ),
                            visualDensity: VisualDensity.compact,
                          ),
                        IconButton(
                          onPressed: _streaming
                              ? null
                              : () =>
                                    unawaited(_run(_action, regenerate: true)),
                          tooltip: l10n.aiRegenerate,
                          icon: const Icon(Icons.refresh, size: 18),
                          visualDensity: VisualDensity.compact,
                        ),
                        IconButton(
                          onPressed: () => setState(() {
                            _answer = '';
                            _error = '';
                            _quiz = null;
                            _draft = null;
                            _selectedQuizOption = null;
                            _cacheHit = false;
                            _relatedCount = 0;
                          }),
                          tooltip: l10n.aiClear,
                          icon: const Icon(
                            Icons.delete_sweep_outlined,
                            size: 18,
                          ),
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildSelectWordHint(
    AppLocalizations l10n,
    AndilloColors colors,
    ThemeData theme,
  ) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 300),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.keyboard_outlined, color: colors.primary, size: 38),
            const SizedBox(height: 10),
            Text(
              l10n.aiSelectWordHint,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.textMuted,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.aiShiftRightClickDirectHint,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.textFaint,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResponse(
    AppLocalizations l10n,
    AndilloColors colors,
    ThemeData theme,
  ) {
    if (_error.isNotEmpty) {
      return SingleChildScrollView(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline, color: colors.coral, size: 34),
              const SizedBox(height: 8),
              SelectableText(
                _error,
                textAlign: TextAlign.center,
                style: TextStyle(color: colors.textMuted),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: [
                  OutlinedButton(
                    onPressed: () => unawaited(_run(_action, regenerate: true)),
                    child: Text(l10n.aiRetry),
                  ),
                  TextButton(
                    onPressed: widget.onConfigure,
                    child: Text(l10n.aiConfigure),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }
    if (_streaming && _answer.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            ),
            const SizedBox(height: 10),
            Text(
              l10n.aiThinking,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.textMuted,
              ),
            ),
          ],
        ),
      );
    }
    if (_answer.isEmpty && !_streaming) {
      return Center(
        child: FilledButton.icon(
          onPressed: () => unawaited(_run(_action)),
          icon: const Icon(Icons.auto_awesome, size: 18),
          label: Text(l10n.aiAsk),
        ),
      );
    }
    if (_action == AiAction.quiz && _quiz != null) {
      return SingleChildScrollView(
        child: _buildQuiz(_quiz!, l10n, colors, theme),
      );
    }
    if (_action == AiAction.quiz && _streaming) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            ),
            const SizedBox(height: 10),
            Text(
              l10n.aiQuizGenerating,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.textMuted,
              ),
            ),
          ],
        ),
      );
    }
    if (_action == AiAction.draftCard && _draft != null) {
      return SingleChildScrollView(
        child: _buildDraft(_draft!, l10n, colors, theme),
      );
    }
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_action == AiAction.quiz)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                l10n.aiQuizFallback,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colors.amber,
                ),
              ),
            ),
          MarkdownBlock(
            data: _answer,
            config: MarkdownConfig.darkConfig,
            selectable: false,
          ),
          if (_streaming)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: LinearProgressIndicator(
                minHeight: 2,
                color: colors.primary,
              ),
            ),
          if (_usage != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: _usageLine(_usage!, l10n, colors, theme),
            ),
        ],
      ),
    );
  }

  Widget _usageLine(
    Map<String, dynamic> raw,
    AppLocalizations l10n,
    AndilloColors colors,
    ThemeData theme,
  ) {
    final usage = AiUsage.tryParse(raw);
    if (usage == null) {
      return const SizedBox.shrink();
    }
    final profile = _profile;
    final cost = profile == null ? 0.0 : usage.estimatedCost(profile);
    final costLabel = cost > 0
        ? ' · ~\$${cost.toStringAsFixed(cost < 0.01 ? 4 : 2)}'
        : '';
    return Text(
      '${l10n.aiUsage(usage.promptTokens, usage.completionTokens)}$costLabel',
      style: theme.textTheme.labelSmall?.copyWith(color: colors.textFaint),
    );
  }

  Widget _buildDraft(
    AiCardDraft draft,
    AppLocalizations l10n,
    AndilloColors colors,
    ThemeData theme,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(Icons.playlist_add, size: 18, color: colors.primary),
            const SizedBox(width: 8),
            Text(
              l10n.aiDraftTitle,
              style: theme.textTheme.titleSmall?.copyWith(
                color: colors.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          draft.expression,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontFamily: 'NotoSansJP',
            color: colors.primarySoft,
          ),
        ),
        if (draft.reading != null)
          Text(
            draft.reading!,
            style: theme.textTheme.bodySmall?.copyWith(color: colors.textMuted),
          ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(AndilloRadii.md),
            border: Border.all(color: colors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                draft.sentence,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontFamily: 'NotoSansJP',
                  height: 1.4,
                ),
              ),
              if (draft.translation != null) ...[
                const SizedBox(height: 6),
                Text(
                  draft.translation!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.textMuted,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (draft.definitions.isNotEmpty) ...[
          const SizedBox(height: 8),
          for (final definition in draft.definitions)
            Padding(
              padding: const EdgeInsets.only(bottom: 3),
              child: Text('• $definition', style: theme.textTheme.bodySmall),
            ),
        ],
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: () => unawaited(_openDraft()),
          icon: const Icon(Icons.edit_note, size: 18),
          label: Text(l10n.aiDraftOpen),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.aiDraftConfirmHint,
          textAlign: TextAlign.center,
          style: theme.textTheme.labelSmall?.copyWith(color: colors.textFaint),
        ),
      ],
    );
  }

  Widget _buildQuiz(
    AiQuiz quiz,
    AppLocalizations l10n,
    AndilloColors colors,
    ThemeData theme,
  ) {
    final answered = _selectedQuizOption != null;
    final correct = _selectedQuizOption == quiz.answerIndex;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(Icons.quiz_outlined, size: 18, color: colors.primary),
            const SizedBox(width: 8),
            Text(
              l10n.aiQuiz,
              style: theme.textTheme.titleSmall?.copyWith(
                color: colors.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SelectableText(
          quiz.question,
          style: theme.textTheme.titleMedium?.copyWith(height: 1.35),
        ),
        const SizedBox(height: 12),
        for (var index = 0; index < quiz.options.length; index++)
          _buildQuizOption(
            quiz: quiz,
            index: index,
            colors: colors,
            theme: theme,
          ),
        if (answered) ...[
          const SizedBox(height: 4),
          Text(
            correct ? l10n.aiQuizCorrect : l10n.aiQuizIncorrect,
            style: theme.textTheme.titleSmall?.copyWith(
              color: correct ? colors.primary : colors.coral,
            ),
          ),
          if (quiz.explanation.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(AndilloRadii.md),
                border: Border.all(color: colors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.aiQuizExplanation,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    quiz.explanation,
                    style: theme.textTheme.bodySmall?.copyWith(height: 1.35),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _streaming
                ? null
                : () => unawaited(_run(AiAction.quiz, regenerate: true)),
            icon: const Icon(Icons.refresh, size: 18),
            label: Text(l10n.aiQuizNext),
          ),
        ],
      ],
    );
  }

  Widget _buildQuizOption({
    required AiQuiz quiz,
    required int index,
    required AndilloColors colors,
    required ThemeData theme,
  }) {
    final answered = _selectedQuizOption != null;
    final isCorrect = index == quiz.answerIndex;
    final isSelected = index == _selectedQuizOption;
    final showCorrect = answered && isCorrect;
    final showWrong = answered && isSelected && !isCorrect;
    final accent = showCorrect
        ? colors.primary
        : showWrong
        ? colors.coral
        : colors.border;

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        color: accent.withValues(alpha: showCorrect || showWrong ? 0.16 : 0.04),
        borderRadius: BorderRadius.circular(AndilloRadii.md),
        child: InkWell(
          borderRadius: BorderRadius.circular(AndilloRadii.md),
          onTap: answered
              ? null
              : () => setState(() {
                  _selectedQuizOption = index;
                  _reactionVariant++;
                }),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AndilloRadii.md),
              border: Border.all(color: accent),
            ),
            child: Row(
              children: [
                Text(
                  String.fromCharCode(65 + index),
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: showCorrect
                        ? colors.primary
                        : showWrong
                        ? colors.coral
                        : colors.textMuted,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    quiz.options[index],
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
                if (showCorrect)
                  Icon(Icons.check_circle, color: colors.primary, size: 20)
                else if (showWrong)
                  Icon(Icons.cancel, color: colors.coral, size: 20),
              ],
            ),
          ),
        ),
      ),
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
