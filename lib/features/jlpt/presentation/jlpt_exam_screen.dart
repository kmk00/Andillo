import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/theme/theme_extensions.dart';
import 'package:andillo/features/jlpt/data/jlpt_exam_service.dart';
import 'package:andillo/features/jlpt/domain/jlpt_exam_models.dart';
import 'package:andillo/shared/background/banner_backdrop.dart';
import 'package:andillo/shared/widgets/home_button.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class JlptExamScreen extends ConsumerStatefulWidget {
  const JlptExamScreen({required this.config, super.key});

  final JlptExamConfig config;

  @override
  ConsumerState<JlptExamScreen> createState() => _JlptExamScreenState();
}

class _JlptExamScreenState extends ConsumerState<JlptExamScreen> {
  JlptExam? _exam;
  String? _error;
  var _loading = true;
  var _index = 0;
  int? _selected;
  var _finished = false;
  final _results = <_AnswerResult>[];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _generate());
  }

  Future<void> _generate() async {
    setState(() {
      _loading = true;
      _error = null;
      _index = 0;
      _selected = null;
      _finished = false;
      _results.clear();
    });
    try {
      final exam = await ref
          .read(jlptExamServiceProvider)
          .generate(widget.config);
      if (!mounted) {
        return;
      }
      setState(() {
        _exam = exam;
        _loading = false;
      });
    } on JlptExamException catch (error) {
      if (mounted) {
        setState(() {
          _error = error.message;
          _loading = false;
        });
      }
    } on Object catch (error) {
      if (mounted) {
        setState(() {
          _error = '$error';
          _loading = false;
        });
      }
    }
  }

  void _select(int choice) {
    if (_selected != null || _finished) {
      return;
    }
    final question = _exam!.questions[_index];
    setState(() {
      _selected = choice;
      _results.add(
        _AnswerResult(
          question: question,
          selected: choice,
          correct: choice == question.correctIndex,
        ),
      );
    });
  }

  void _next() {
    if (_selected == null) {
      return;
    }
    final exam = _exam!;
    if (_index + 1 >= exam.questions.length) {
      setState(() => _finished = true);
      return;
    }
    setState(() {
      _index++;
      _selected = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BannerScaffold(
      appBar: AppBar(
        title: Text(l10n.jlptExamTitle(widget.config.level.label)),
        actions: const [HomeButton()],
      ),
      body: _loading
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 12),
                  Text(l10n.jlptExamLoading),
                ],
              ),
            )
          : _error != null
          ? _ExamMessage(
              title: l10n.jlptExamEmptyTitle,
              body: _error!,
              retry: _generate,
              back: () => Navigator.of(context).maybePop(),
            )
          : _finished
          ? _ExamSummary(
              results: _results,
              retry: _generate,
              back: () => Navigator.of(context).maybePop(),
            )
          : _buildQuestion(l10n),
    );
  }

  Widget _buildQuestion(AppLocalizations l10n) {
    final exam = _exam!;
    final question = exam.questions[_index];
    final selected = _selected;
    final colors = context.andillo;
    final theme = Theme.of(context);
    final isCloze = question.type == JlptQuestionType.cloze;

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.digit1): () => _select(0),
        const SingleActivator(LogicalKeyboardKey.digit2): () => _select(1),
        const SingleActivator(LogicalKeyboardKey.digit3): () => _select(2),
        const SingleActivator(LogicalKeyboardKey.digit4): () => _select(3),
        const SingleActivator(LogicalKeyboardKey.enter): _next,
        const SingleActivator(LogicalKeyboardKey.numpadEnter): _next,
      },
      child: Focus(
        autofocus: true,
        child: ListView(
          padding: const EdgeInsets.all(22),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    LinearProgressIndicator(
                      value:
                          (_index + (selected == null ? 0 : 1)) /
                          exam.questions.length,
                      minHeight: 6,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _TypeChip(type: question.type, l10n: l10n),
                        const Spacer(),
                        Text(
                          l10n.jlptExamQuestionProgress(
                            _index + 1,
                            exam.questions.length,
                          ),
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: colors.textMuted,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Container(
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        color: colors.surface.withValues(alpha: 0.9),
                        borderRadius: BorderRadius.circular(AndilloRadii.xl),
                        border: Border.all(
                          color: colors.primary.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            isCloze
                                ? l10n.jlptExamClozePrompt
                                : question.type == JlptQuestionType.reading
                                ? l10n.jlptExamReadingPrompt
                                : l10n.jlptExamMeaningPrompt,
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: colors.textMuted,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            question.prompt,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.headlineMedium?.copyWith(
                              fontFamily: 'NotoSansJP',
                              height: 1.5,
                              color: colors.text,
                            ),
                          ),
                          if (question.type == JlptQuestionType.meaning &&
                              question.reading != null) ...[
                            const SizedBox(height: 6),
                            Text(
                              question.reading!,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.textFaint,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    for (
                      var choice = 0;
                      choice < question.choices.length;
                      choice++
                    )
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _ChoiceButton(
                          index: choice,
                          text: question.choices[choice],
                          selected: selected == choice,
                          correct: choice == question.correctIndex,
                          revealed: selected != null,
                          onPressed: () => _select(choice),
                        ),
                      ),
                    if (selected != null) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color:
                              (selected == question.correctIndex
                                      ? colors.primary
                                      : colors.coral)
                                  .withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(AndilloRadii.lg),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              selected == question.correctIndex
                                  ? l10n.jlptExamCorrect
                                  : l10n.jlptExamWrong(question.correctAnswer),
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: selected == question.correctIndex
                                    ? colors.primary
                                    : colors.coral,
                              ),
                            ),
                            if (question.explanation != null) ...[
                              const SizedBox(height: 4),
                              Text(
                                question.explanation!,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colors.textMuted,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      Align(
                        alignment: Alignment.centerRight,
                        child: FilledButton.icon(
                          onPressed: _next,
                          icon: Icon(
                            _index + 1 >= exam.questions.length
                                ? Icons.flag_outlined
                                : Icons.arrow_forward,
                          ),
                          label: Text(
                            _index + 1 >= exam.questions.length
                                ? l10n.jlptExamFinish
                                : l10n.jlptExamNext,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChoiceButton extends StatelessWidget {
  const _ChoiceButton({
    required this.index,
    required this.text,
    required this.selected,
    required this.correct,
    required this.revealed,
    required this.onPressed,
  });

  final int index;
  final String text;
  final bool selected;
  final bool correct;
  final bool revealed;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;
    final color = !revealed
        ? colors.surfaceHi
        : correct
        ? colors.primary
        : selected
        ? colors.coral
        : colors.surfaceHi;
    return FilledButton.tonal(
      onPressed: revealed ? null : onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: color.withValues(alpha: revealed ? 0.2 : 0.8),
        foregroundColor: revealed && (correct || selected)
            ? color
            : colors.text,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        alignment: Alignment.centerLeft,
        side: BorderSide(color: color.withValues(alpha: 0.45)),
      ),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              '${index + 1}',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(text)),
          if (revealed && correct)
            Icon(Icons.check_circle, color: colors.primary, size: 20),
          if (revealed && selected && !correct)
            Icon(Icons.cancel, color: colors.coral, size: 20),
        ],
      ),
    );
  }
}

class _TypeChip extends StatelessWidget {
  const _TypeChip({required this.type, required this.l10n});

  final JlptQuestionType type;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: colors.primary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AndilloRadii.pill),
      ),
      child: Text(
        jlptQuestionTypeLabel(l10n, type),
        style: Theme.of(context).textTheme.labelMedium
            ?.copyWith(color: colors.primary, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _ExamSummary extends StatelessWidget {
  const _ExamSummary({
    required this.results,
    required this.retry,
    required this.back,
  });

  final List<_AnswerResult> results;
  final VoidCallback retry;
  final VoidCallback back;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.andillo;
    final theme = Theme.of(context);
    final correct = results.where((result) => result.correct).length;
    final total = results.length;
    final percent = total == 0 ? 0 : (correct / total * 100).round();
    final byType = <JlptQuestionType, _TypeScore>{};
    for (final result in results) {
      final score = byType.putIfAbsent(result.question.type, _TypeScore.new);
      score.total++;
      if (result.correct) {
        score.correct++;
      }
    }
    final missed = results.where((result) => !result.correct).toList();

    return ListView(
      padding: const EdgeInsets.all(22),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: colors.surface.withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(AndilloRadii.xl),
                    border: Border.all(
                      color: colors.primary.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.emoji_events_outlined,
                        size: 46,
                        color: colors.primary,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l10n.jlptExamSummary,
                        style: theme.textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 14),
                      Text(
                        l10n.jlptExamScore(correct, total),
                        style: theme.textTheme.displaySmall?.copyWith(
                          color: colors.primary,
                        ),
                      ),
                      Text(
                        l10n.jlptExamScorePercent(percent),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        alignment: WrapAlignment.center,
                        children: [
                          for (final entry in byType.entries)
                            Chip(
                              label: Text(
                                '${jlptQuestionTypeLabel(l10n, entry.key)}: '
                                '${entry.value.correct}/${entry.value.total}',
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (missed.isNotEmpty) ...[
                  const SizedBox(height: 18),
                  Text(l10n.jlptExamMissed, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  for (final result in missed)
                    Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: colors.surface.withValues(alpha: 0.8),
                        borderRadius: BorderRadius.circular(AndilloRadii.lg),
                        border: Border.all(color: colors.border),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  result.question.expression,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontFamily: 'NotoSansJP',
                                    color: colors.primarySoft,
                                  ),
                                ),
                                if (result.question.reading != null)
                                  Text(
                                    result.question.reading!,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: colors.textMuted,
                                    ),
                                  ),
                                Text(
                                  result.question.correctAnswer,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: colors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(Icons.close, size: 18, color: colors.coral),
                        ],
                      ),
                    ),
                ],
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: back,
                        child: Text(l10n.jlptExamClose),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: retry,
                        icon: const Icon(Icons.refresh),
                        label: Text(l10n.jlptExamRetry),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ExamMessage extends StatelessWidget {
  const _ExamMessage({
    required this.title,
    required this.body,
    required this.retry,
    required this.back,
  });

  final String title;
  final String body;
  final VoidCallback retry;
  final VoidCallback back;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.andillo;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.quiz_outlined, size: 48, color: colors.primary),
              const SizedBox(height: 12),
              Text(title, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              Text(
                body,
                textAlign: TextAlign.center,
                style: TextStyle(color: colors.textMuted),
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  OutlinedButton(
                    onPressed: back,
                    child: Text(l10n.jlptExamClose),
                  ),
                  const SizedBox(width: 10),
                  FilledButton(
                    onPressed: retry,
                    child: Text(l10n.jlptExamRetry),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String jlptQuestionTypeLabel(AppLocalizations l10n, JlptQuestionType type) {
  return switch (type) {
    JlptQuestionType.meaning => l10n.jlptExamTypeMeaning,
    JlptQuestionType.reading => l10n.jlptExamTypeReading,
    JlptQuestionType.cloze => l10n.jlptExamTypeCloze,
  };
}

class _AnswerResult {
  const _AnswerResult({
    required this.question,
    required this.selected,
    required this.correct,
  });

  final JlptExamQuestion question;
  final int selected;
  final bool correct;
}

class _TypeScore {
  int correct = 0;
  int total = 0;
}
