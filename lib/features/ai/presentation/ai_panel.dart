import 'dart:async';

import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/theme/theme_extensions.dart';
import 'package:andillo/features/ai/data/ai_client.dart';
import 'package:andillo/features/ai/data/ai_conversation_repository.dart';
import 'package:andillo/features/ai/data/ai_profile_repository.dart';
import 'package:andillo/features/ai/domain/ai_models.dart';
import 'package:andillo/features/ai/domain/prompt_builder.dart';
import 'package:andillo/features/settings/data/preferences_repository.dart';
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
  final VoidCallback onClose;
  final VoidCallback onConfigure;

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
  var _reasoning = '';
  var _error = '';
  var _streaming = false;
  var _cacheHit = false;
  Map<String, dynamic>? _usage;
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
    final wordChanged =
        oldWidget.selectedWord?.expression != widget.selectedWord?.expression ||
        oldWidget.currentLine.text != widget.currentLine.text;
    if (wordChanged && widget.autoRun && widget.selectedWord != null) {
      _action = AiAction.explainWord;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        unawaited(_run(AiAction.explainWord));
      });
    }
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
    if (!mounted) {
      return;
    }
    setState(() {
      _profile = profile;
      _hasKey = hasKey;
      _loadingProfile = false;
    });
    if (autoRun && profile != null) {
      await _run(_action);
    }
  }

  AiContext _context({String? question}) {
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
      selectedWord: widget.selectedWord,
      userQuestion: question,
    );
  }

  Future<void> _run(
    AiAction action, {
    bool regenerate = false,
    String? question,
  }) async {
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
    if (action == AiAction.explainWord && widget.selectedWord == null) {
      setState(() => _error = l10n.aiQuestionHint);
      return;
    }
    _token?.cancel();
    await _subscription?.cancel();
    final token = AiCancelToken();
    _token = token;
    final aiContext = _context(question: question);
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
      _reasoning = '';
      _usage = null;
      _cacheHit = false;
      _streaming = true;
    });

    if (!regenerate) {
      final cached = await conversations.getCached(cacheKey);
      if (cached != null && cached.isNotEmpty && mounted) {
        setState(() {
          _answer = cached;
          _cacheHit = true;
          _streaming = false;
        });
        return;
      }
    }

    try {
      final title = widget.currentLine.text.length > 120
          ? widget.currentLine.text.substring(0, 120)
          : widget.currentLine.text;
      final threadId = await conversations.ensureThread(
        action: action,
        title: title,
      );
      final history = await conversations.messages(threadId);
      if (!regenerate && (question == null || question.isEmpty)) {
        final previous = history.reversed
            .where((message) => message.role == 'assistant')
            .firstOrNull;
        if (previous != null && previous.content.isNotEmpty && mounted) {
          setState(() {
            _answer = previous.content;
            _streaming = false;
            _cacheHit = false;
          });
          return;
        }
      }
      final promptHistory = history.length > 6
          ? history.sublist(history.length - 6)
          : history;
      final messages = const PromptBuilder().build(
        context: aiContext,
        action: action,
        history: promptHistory,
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
      final reasoningBuffer = StringBuffer();
      _subscription = ref
          .read(aiClientProvider)
          .streamChat(profile: profile, messages: messages, cancelToken: token)
          .listen(
            (chunk) {
              if (!mounted || token.isCancelled) {
                return;
              }
              if (chunk.delta.isNotEmpty) {
                buffer.write(chunk.delta);
              }
              if (chunk.reasoning.isNotEmpty) {
                reasoningBuffer.write(chunk.reasoning);
              }
              setState(() {
                _answer = buffer.toString();
                _reasoning = reasoningBuffer.toString();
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
                setState(() => _streaming = false);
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

    return Container(
      decoration: BoxDecoration(
        color: colors.bgDeep,
        border: Border(left: BorderSide(color: colors.border)),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 6, 8),
            child: Row(
              children: [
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
            if (widget.selectedWord != null)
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
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
                child: _buildResponse(l10n, colors, theme),
              ),
            ),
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
                      IconButton(
                        onPressed: _streaming
                            ? null
                            : () => unawaited(_run(_action, regenerate: true)),
                        tooltip: l10n.aiRegenerate,
                        icon: const Icon(Icons.refresh, size: 18),
                        visualDensity: VisualDensity.compact,
                      ),
                      IconButton(
                        onPressed: () => setState(() {
                          _answer = '';
                          _reasoning = '';
                          _error = '';
                          _cacheHit = false;
                        }),
                        tooltip: l10n.aiClear,
                        icon: const Icon(Icons.delete_sweep_outlined, size: 18),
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

  Widget _buildResponse(
    AppLocalizations l10n,
    AndilloColors colors,
    ThemeData theme,
  ) {
    if (_error.isNotEmpty) {
      return Center(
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
      );
    }
    if (_answer.isEmpty && !_streaming) {
      return Center(
        child: Text(l10n.aiAsk, style: TextStyle(color: colors.textFaint)),
      );
    }
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_reasoning.isNotEmpty)
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: colors.surfaceAlt.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(AndilloRadii.sm),
              ),
              child: Text(
                '${l10n.aiThinking}\n$_reasoning',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colors.textFaint,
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
              child: Text(
                l10n.aiUsage(
                  _usage!['prompt_tokens'] is int
                      ? _usage!['prompt_tokens'] as int
                      : 0,
                  _usage!['completion_tokens'] is int
                      ? _usage!['completion_tokens'] as int
                      : 0,
                ),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colors.textFaint,
                ),
              ),
            ),
        ],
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
      AiAction.custom => l10n.aiAsk,
    };
  }
}
