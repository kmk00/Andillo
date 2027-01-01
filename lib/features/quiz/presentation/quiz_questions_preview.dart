import 'dart:async';
import 'dart:io';

import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/theme/theme_extensions.dart';
import 'package:andillo/features/player/script_playback.dart';
import 'package:andillo/features/quiz/domain/quiz_models.dart';
import 'package:andillo/features/quiz/presentation/quiz_japanese_text.dart';
import 'package:andillo/features/quiz/presentation/quiz_labels.dart';
import 'package:material_ui/material_ui.dart';

typedef QuizPlaybackFactory = ScriptPlayback Function();

class QuizQuestionsPreviewDialog extends StatelessWidget {
  const QuizQuestionsPreviewDialog({
    required this.quiz,
    this.answers,
    this.playbackFactory,
    super.key,
  });

  final Quiz quiz;
  final List<QuizAnswer?>? answers;
  final QuizPlaybackFactory? playbackFactory;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.quizReviewTitle),
      content: SizedBox(
        width: 760,
        height: 600,
        child: SingleChildScrollView(
          child: QuizQuestionsPreviewList(
            quiz: quiz,
            answers: answers,
            playbackFactory: playbackFactory,
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonClose),
        ),
      ],
    );
  }
}

class QuizQuestionsPreviewList extends StatelessWidget {
  const QuizQuestionsPreviewList({
    required this.quiz,
    this.answers,
    this.playbackFactory,
    super.key,
  });

  final Quiz quiz;
  final List<QuizAnswer?>? answers;
  final QuizPlaybackFactory? playbackFactory;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var index = 0; index < quiz.questions.length; index++)
          _QuizQuestionPreviewCard(
            question: quiz.questions[index],
            answer: answers != null && index < answers!.length
                ? answers![index]
                : null,
            showAnswerResult: answers != null,
            playbackFactory: playbackFactory,
          ),
      ],
    );
  }
}

class _QuizQuestionPreviewCard extends StatelessWidget {
  const _QuizQuestionPreviewCard({
    required this.question,
    required this.answer,
    required this.showAnswerResult,
    required this.playbackFactory,
  });

  final QuizQuestion question;
  final QuizAnswer? answer;
  final bool showAnswerResult;
  final QuizPlaybackFactory? playbackFactory;

  String _prompt(AppLocalizations l10n) {
    return switch (question.type) {
      QuizQuestionType.multipleChoice => l10n.quizPromptMultipleChoice(
        question.targetWord ?? '',
      ),
      QuizQuestionType.freeMeaning => l10n.quizPromptFreeMeaning,
      QuizQuestionType.translation => l10n.quizPromptTranslation,
      QuizQuestionType.kanjiMeaning => l10n.quizPromptKanjiMeaning(
        question.targetKanji ?? question.targetWord ?? '',
      ),
      QuizQuestionType.listeningChoice => l10n.quizPromptListening,
      QuizQuestionType.readingChoice => l10n.quizPromptReading(
        question.targetWord ?? '',
      ),
      QuizQuestionType.clozeChoice => l10n.quizPromptCloze,
      QuizQuestionType.trueFalse => l10n.quizPromptTrueFalse,
    };
  }

  String? _extraPrompt(AppLocalizations l10n) {
    if (question.type == QuizQuestionType.clozeChoice) {
      return question.displayText;
    }
    if (question.type == QuizQuestionType.trueFalse) {
      return l10n.quizStatementWord(question.displayText ?? '');
    }
    return null;
  }

  String _timeLabel() {
    return '${_mmss(question.startMs)} – ${_mmss(question.endMs)}';
  }

  static String _mmss(int milliseconds) {
    final totalSeconds = milliseconds ~/ 1000;
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  Future<void> _openClip(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (_) => QuizClipPreviewDialog(
        question: question,
        playbackFactory: playbackFactory,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.andillo;
    final theme = Theme.of(context);
    final answer = this.answer;
    final extra = _extraPrompt(l10n);
    final correct = showAnswerResult ? answer?.correct == true : null;
    return Container(
      key: ValueKey('quiz-preview-${question.id}'),
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surface.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(AndilloRadii.lg),
        border: Border.all(
          color: correct == false
              ? colors.coral.withValues(alpha: 0.5)
              : colors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                l10n.quizReviewQuestion(question.index + 1),
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colors.textMuted,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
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
                    quizQuestionTypeLabel(l10n, question.type),
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const Spacer(),
              if (correct != null)
                Icon(
                  correct ? Icons.check_circle_outline : Icons.cancel_outlined,
                  size: 18,
                  color: correct ? colors.primary : colors.coral,
                ),
            ],
          ),
          const SizedBox(height: 8),
          QuizJapaneseText(
            _prompt(l10n),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.text,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (extra != null && extra.isNotEmpty) ...[
            const SizedBox(height: 4),
            QuizJapaneseText(
              extra,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontFamily: 'NotoSansJP',
                color: colors.primarySoft,
                height: 1.45,
              ),
            ),
          ],
          if (showAnswerResult && question.sourceText.trim().isNotEmpty) ...[
            const SizedBox(height: 6),
            QuizJapaneseText(
              question.sourceText,
              style: theme.textTheme.bodySmall?.copyWith(
                fontFamily: 'NotoSansJP',
                color: colors.textMuted,
                height: 1.45,
              ),
            ),
          ],
          if (showAnswerResult &&
              question.sourceTranslation?.trim().isNotEmpty == true) ...[
            const SizedBox(height: 4),
            Text(
              question.sourceTranslation!.trim(),
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.textMuted,
              ),
            ),
          ],
          if (showAnswerResult &&
              answer != null &&
              answer.response.trim().isNotEmpty) ...[
            const SizedBox(height: 4),
            QuizJapaneseText(
              '${l10n.quizYourAnswer}: ${answer.response.trim()}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: correct == true ? colors.primary : colors.coral,
              ),
            ),
          ],
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                _timeLabel(),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colors.textFaint,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              FilledButton.tonalIcon(
                key: ValueKey('quiz-preview-play-${question.id}'),
                onPressed: () => unawaited(_openClip(context)),
                icon: const Icon(Icons.play_arrow, size: 18),
                label: Text(l10n.quizPlayClip),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class QuizClipPreviewDialog extends StatefulWidget {
  const QuizClipPreviewDialog({
    required this.question,
    this.playbackFactory,
    super.key,
  });

  final QuizQuestion question;
  final QuizPlaybackFactory? playbackFactory;

  @override
  State<QuizClipPreviewDialog> createState() => _QuizClipPreviewDialogState();
}

class _QuizClipPreviewDialogState extends State<QuizClipPreviewDialog> {
  late final ScriptPlayback _playback;
  final _subscriptions = <StreamSubscription<dynamic>>[];
  var _playing = false;
  var _hasVideo = true;
  String? _error;
  var _missing = false;
  var _opened = false;

  @override
  void initState() {
    super.initState();
    _playback = widget.playbackFactory?.call() ?? MediaKitScriptPlayback();
    _playing = _playback.playing;
    _hasVideo = _playback.hasVideo;
    _subscriptions.addAll([
      _playback.playingStream.listen((playing) {
        if (mounted) {
          setState(() => _playing = playing);
        }
      }),
      _playback.hasVideoStream.listen((hasVideo) {
        if (mounted) {
          setState(() => _hasVideo = hasVideo);
        }
      }),
      _playback.errorStream.listen((error) {
        if (mounted && !_missing) {
          setState(() => _error = error);
        }
      }),
    ]);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(_open());
      }
    });
  }

  Future<void> _open() async {
    if (_opened) {
      return;
    }
    _opened = true;
    final path = widget.question.clipPath.trim();
    if (path.isEmpty || !File(path).existsSync()) {
      if (mounted) {
        setState(() => _missing = true);
      }
      return;
    }
    try {
      await _playback.open(path, start: Duration.zero);
      if (!mounted) {
        return;
      }
      if (!_playback.playing) {
        await _playback.playOrPause();
      }
    } on Object catch (error) {
      if (mounted) {
        setState(() => _error = '$error');
      }
    }
  }

  Future<void> _toggle() async {
    try {
      await _playback.playOrPause();
    } on Object catch (error) {
      if (mounted) {
        setState(() => _error = '$error');
      }
    }
  }

  Future<void> _replay() async {
    try {
      await _playback.seek(Duration.zero);
      if (!_playback.playing) {
        await _playback.playOrPause();
      }
    } on Object catch (error) {
      if (mounted) {
        setState(() => _error = '$error');
      }
    }
  }

  @override
  void dispose() {
    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }
    unawaited(_playback.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.andillo;
    final theme = Theme.of(context);
    return AlertDialog(
      title: Text(l10n.quizReviewQuestion(widget.question.index + 1)),
      content: SizedBox(
        width: 620,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(AndilloRadii.md),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (_hasVideo && !_missing)
                      _playback.buildVideo()
                    else
                      ColoredBox(
                        color: Colors.black.withValues(alpha: 0.6),
                        child: Center(
                          child: Icon(
                            _missing
                                ? Icons.videocam_off_outlined
                                : Icons.graphic_eq,
                            color: colors.textMuted,
                            size: 34,
                          ),
                        ),
                      ),
                    if (_missing)
                      Center(
                        child: Text(
                          l10n.quizClipUnavailable,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.textMuted,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            if (!_missing)
              Row(
                children: [
                  IconButton(
                    tooltip: _playing ? l10n.quizPauseClip : l10n.quizPlayClip,
                    onPressed: () => unawaited(_toggle()),
                    icon: Icon(
                      _playing
                          ? Icons.pause_circle_filled
                          : Icons.play_circle_fill,
                    ),
                    color: colors.primary,
                  ),
                  IconButton(
                    tooltip: l10n.quizReplayClip,
                    onPressed: () => unawaited(_replay()),
                    icon: const Icon(Icons.replay),
                    color: colors.primarySoft,
                  ),
                ],
              ),
            if (_error != null && !_missing)
              Text(
                l10n.quizClipError(_error!),
                style: theme.textTheme.bodySmall?.copyWith(color: colors.coral),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonClose),
        ),
      ],
    );
  }
}
