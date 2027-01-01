import 'dart:async';
import 'dart:io';

import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/theme/theme_extensions.dart';
import 'package:andillo/features/player/script_playback.dart';
import 'package:andillo/features/quiz/data/quiz_service.dart';
import 'package:andillo/features/quiz/domain/quiz_models.dart';
import 'package:andillo/features/quiz/domain/quiz_scoring.dart';
import 'package:andillo/features/quiz/presentation/quiz_japanese_text.dart';
import 'package:andillo/features/quiz/presentation/quiz_labels.dart';
import 'package:andillo/features/quiz/presentation/quiz_questions_preview.dart';
import 'package:andillo/shared/background/banner_backdrop.dart';
import 'package:andillo/shared/widgets/home_button.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

export 'package:andillo/features/quiz/presentation/quiz_labels.dart'
    show quizQuestionTypeLabel;

/// The quiz UI is read at a distance (often alongside a video clip), so its
/// whole text theme is slightly larger than the rest of the app.
const _quizTextScale = 1.2;

class QuizScreen extends ConsumerStatefulWidget {
  const QuizScreen({required this.quiz, this.playback, super.key});

  final Quiz quiz;

  /// Test seam. When omitted a `media_kit` player is created.
  final ScriptPlayback? playback;

  @override
  ConsumerState<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends ConsumerState<QuizScreen> {
  final _scrollController = ScrollController();
  final _focusNode = FocusNode(debugLabel: 'quiz-screen');
  final _freeController = TextEditingController();
  final _subscriptions = <StreamSubscription<dynamic>>[];

  late final ScriptPlayback _playback;
  late DateTime _startedAt;

  var _index = 0;
  var _finished = false;
  var _saving = false;
  var _saved = false;
  String? _saveError;
  late List<QuizAnswer?> _answers;

  int? _selectedChoice;
  bool? _selectedBool;
  var _freeRevealed = false;
  var _freeDontKnow = false;
  bool? _freeGrade;

  var _playing = false;
  var _hasVideo = true;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  String? _clipError;
  var _videoMissing = false;
  var _openToken = 0;
  var _autoFocusArmed = false;
  Duration? _focusStopAt;
  var _focusSeekInFlight = false;

  List<QuizQuestion> get _questions => widget.quiz.questions;

  QuizQuestion get _question => _questions[_index];

  bool get _hasQuestions => _questions.isNotEmpty;

  bool get _canNext => _hasQuestions && _answers[_index] != null;

  @override
  void initState() {
    super.initState();
    _startedAt = DateTime.now();
    _answers = List<QuizAnswer?>.filled(_questions.length, null);
    _playback = widget.playback ?? MediaKitScriptPlayback();
    _bindPlayback(_playback);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(_openCurrentClip());
      }
    });
  }

  void _bindPlayback(ScriptPlayback playback) {
    _playing = playback.playing;
    _hasVideo = playback.hasVideo;
    _subscriptions.addAll([
      playback.positionStream.listen(_handlePlaybackPosition),
      playback.durationStream.listen((duration) {
        if (mounted) {
          setState(() => _duration = duration);
        }
      }),
      playback.playingStream.listen((playing) {
        if (mounted) {
          setState(() => _playing = playing);
        }
      }),
      playback.hasVideoStream.listen((hasVideo) {
        if (mounted) {
          setState(() => _hasVideo = hasVideo);
        }
      }),
      playback.errorStream.listen((error) {
        if (mounted && !_videoMissing) {
          setState(() => _clipError = error);
        }
      }),
    ]);
  }

  void _handlePlaybackPosition(Duration position) {
    if (!mounted) {
      return;
    }
    setState(() => _position = position);
    if (_focusSeekInFlight) {
      return;
    }
    final stopAt = _focusStopAt;
    if (stopAt != null && position >= stopAt) {
      _focusStopAt = null;
      if (_playing) {
        unawaited(_pausePlayback());
      }
      return;
    }
    if (_autoFocusArmed &&
        _duration > Duration.zero &&
        position >= _duration - const Duration(milliseconds: 220)) {
      _autoFocusArmed = false;
      unawaited(_playFocusSegment());
    }
  }

  Future<void> _pausePlayback() async {
    try {
      if (_playback.playing) {
        await _playback.playOrPause();
      }
    } on Object catch (error) {
      if (mounted) {
        setState(() => _clipError = '$error');
      }
    }
  }

  bool _supportsFocus(QuizQuestion question) =>
      question.type == QuizQuestionType.listeningChoice &&
      question.hasFocusSegment;

  Future<void> _openCurrentClip() async {
    if (!_hasQuestions || _finished) {
      return;
    }
    final question = _question;
    final path = question.clipPath.trim();
    final missing = path.isEmpty || !File(path).existsSync();
    final token = ++_openToken;
    if (mounted) {
      setState(() {
        _videoMissing = missing;
        _clipError = null;
        _position = Duration.zero;
        _duration = Duration.zero;
        _autoFocusArmed = _supportsFocus(question);
        _focusStopAt = null;
        _focusSeekInFlight = false;
      });
    }
    if (path.isEmpty) {
      return;
    }
    try {
      await _playback.open(path, start: Duration.zero);
      if (!mounted || token != _openToken) {
        return;
      }
      if (!_playback.playing) {
        await _playback.playOrPause();
      }
    } on Object catch (error) {
      if (mounted && token == _openToken && !_videoMissing) {
        setState(() => _clipError = '$error');
      }
    }
  }

  Future<void> _togglePlay() async {
    try {
      if (!_playing && _focusStopAt == null) {
        _autoFocusArmed = false;
      }
      await _playback.playOrPause();
    } on Object catch (error) {
      if (mounted) {
        setState(() => _clipError = '$error');
      }
    }
  }

  Future<void> _replayClip() async {
    try {
      setState(() {
        _autoFocusArmed = _supportsFocus(_question);
        _focusStopAt = null;
      });
      await _playback.seek(Duration.zero);
      if (!_playback.playing) {
        await _playback.playOrPause();
      }
    } on Object catch (error) {
      if (mounted) {
        setState(() => _clipError = '$error');
      }
    }
  }

  ({int startMs, int endMs})? _focusRange(QuizQuestion question) {
    final start = question.focusStartMs;
    final end = question.focusEndMs;
    if (start == null || end == null || end <= start) {
      return null;
    }
    if (!question.focusIsLineLevel) {
      return (startMs: start, endMs: end);
    }
    // Older saved quizzes only stored the whole subtitle line. Narrow the
    // fragment down to the target word inside that line.
    final target = question.targetWord?.trim();
    if (target == null || target.isEmpty) {
      return (startMs: start, endMs: end);
    }
    String? lineText;
    for (final raw in question.sourceText.split('\n')) {
      final line = raw.trim();
      if (line.contains(target)) {
        lineText = line;
        break;
      }
    }
    if (lineText == null || lineText.isEmpty) {
      return (startMs: start, endMs: end);
    }
    final index = lineText.indexOf(target);
    final span = end - start;
    final wordStart = start + (span * (index / lineText.length)).round();
    final wordEnd =
        start + (span * ((index + target.length) / lineText.length)).round();
    if (wordEnd <= wordStart) {
      return (startMs: start, endMs: end);
    }
    return (startMs: wordStart, endMs: wordEnd);
  }

  Future<void> _playFocusSegment() async {
    final question = _question;
    if (!_supportsFocus(question)) {
      return;
    }
    final focus = _focusRange(question);
    if (focus == null) {
      return;
    }
    final clipDurationMs = _duration.inMilliseconds > 0
        ? _duration.inMilliseconds
        : question.endMs - question.startMs;
    // Give the focused word a small lead-in/tail so its first and last
    // syllables are never clipped by subtitle timing, but stop with enough
    // room before the clip ends that the pause is applied reliably.
    final relativeStart = focus.startMs - question.startMs - 200;
    final relativeEnd = focus.endMs - question.startMs + 350;
    final startMs = relativeStart < 0 ? 0 : relativeStart;
    var endMs = relativeEnd <= 0 ? 0 : relativeEnd;
    final latestStop = clipDurationMs - 300;
    if (latestStop > 0 && endMs > latestStop) {
      endMs = latestStop;
    }
    final startOffset = Duration(milliseconds: startMs);
    final endOffset = Duration(milliseconds: endMs);
    if (mounted) {
      setState(() {
        _autoFocusArmed = false;
        _focusSeekInFlight = true;
        _focusStopAt = endOffset > startOffset ? endOffset : null;
      });
    }
    try {
      await _playback.seek(startOffset);
      if (!mounted) {
        return;
      }
      setState(() => _focusSeekInFlight = false);
      if (!_playback.playing) {
        await _playback.playOrPause();
      }
    } on Object catch (error) {
      if (mounted) {
        setState(() {
          _focusSeekInFlight = false;
          _focusStopAt = null;
          _clipError = '$error';
        });
      }
    }
  }

  void _selectChoice(int choice) {
    if (_finished || _answers[_index] != null) {
      return;
    }
    final question = _question;
    final correctIndex =
        question.correctIndex ??
        question.choices.indexOf(question.correctAnswer);
    final correct = choice == correctIndex;
    setState(() {
      _selectedChoice = choice;
      _answers[_index] = QuizAnswer(
        questionId: question.id,
        response: choice < question.choices.length
            ? question.choices[choice]
            : '${choice + 1}',
        correct: correct,
      );
    });
  }

  void _selectBool(bool value) {
    if (_finished || _answers[_index] != null) {
      return;
    }
    final question = _question;
    final correctBool =
        question.correctBool ??
        question.correctAnswer.trim().toLowerCase() == 'true';
    final correct = value == correctBool;
    setState(() {
      _selectedBool = value;
      _answers[_index] = QuizAnswer(
        questionId: question.id,
        response: value ? 'true' : 'false',
        correct: correct,
      );
    });
  }

  void _submitFree() {
    if (_freeRevealed) {
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _freeRevealed = true);
  }

  void _dontKnow() {
    if (_freeRevealed) {
      return;
    }
    FocusScope.of(context).unfocus();
    final question = _question;
    setState(() {
      _freeRevealed = true;
      _freeDontKnow = true;
      _freeGrade = false;
      _answers[_index] = QuizAnswer(
        questionId: question.id,
        response: '',
        correct: false,
        selfGraded: true,
      );
    });
  }

  void _selfGrade(bool correct) {
    if (_freeGrade != null) {
      return;
    }
    final question = _question;
    setState(() {
      _freeGrade = correct;
      _answers[_index] = QuizAnswer(
        questionId: question.id,
        response: _freeController.text.trim(),
        correct: correct,
        selfGraded: true,
      );
    });
  }

  void _next() {
    if (!_canNext) {
      return;
    }
    if (_index + 1 >= _questions.length) {
      _finish();
      return;
    }
    setState(() {
      _index++;
      _selectedChoice = null;
      _selectedBool = null;
      _freeRevealed = false;
      _freeDontKnow = false;
      _freeGrade = null;
      _freeController.clear();
      _clipError = null;
      _autoFocusArmed = false;
      _focusStopAt = null;
      _focusSeekInFlight = false;
    });
    _scrollToTop();
    unawaited(_openCurrentClip());
  }

  void _finish() {
    if (_finished) {
      return;
    }
    setState(() {
      _finished = true;
      _saving = true;
      _saved = false;
      _saveError = null;
    });
    _scrollToTop();
    unawaited(_saveAttempt());
  }

  Future<void> _saveAttempt() async {
    try {
      final service = await ref.read(quizServiceProvider.future);
      final now = DateTime.now();
      final answers = _answers.whereType<QuizAnswer>().toList(growable: false);
      await service.saveAttempt(
        quiz: widget.quiz,
        answers: answers,
        startedAt: _startedAt,
        completedAt: now,
        elapsedMs: now.difference(_startedAt).inMilliseconds,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _saving = false;
        _saved = true;
      });
    } on Object catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _saving = false;
        _saved = false;
        _saveError = '$error';
      });
    }
  }

  void _retry() {
    setState(() {
      _index = 0;
      _answers = List<QuizAnswer?>.filled(_questions.length, null);
      _selectedChoice = null;
      _selectedBool = null;
      _freeRevealed = false;
      _freeDontKnow = false;
      _freeGrade = null;
      _freeController.clear();
      _finished = false;
      _saving = false;
      _saved = false;
      _saveError = null;
      _startedAt = DateTime.now();
      _clipError = null;
      _autoFocusArmed = false;
      _focusStopAt = null;
      _focusSeekInFlight = false;
    });
    _scrollToTop();
    unawaited(_openCurrentClip());
  }

  void _scrollToTop() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) {
        return;
      }
      final reduced = context.andilloReducedMotion;
      if (reduced) {
        _scrollController.jumpTo(0);
        return;
      }
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  void dispose() {
    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }
    unawaited(_playback.dispose());
    _scrollController.dispose();
    _focusNode.dispose();
    _freeController.dispose();
    super.dispose();
  }

  Map<ShortcutActivator, VoidCallback> _shortcuts() {
    if (!_hasQuestions || _finished) {
      return const {};
    }
    final question = _question;
    final bindings = <ShortcutActivator, VoidCallback>{};
    if (question.type.isChoice) {
      bindings.addAll({
        const SingleActivator(LogicalKeyboardKey.digit1): () =>
            _selectChoice(0),
        const SingleActivator(LogicalKeyboardKey.digit2): () =>
            _selectChoice(1),
        const SingleActivator(LogicalKeyboardKey.digit3): () =>
            _selectChoice(2),
        const SingleActivator(LogicalKeyboardKey.digit4): () =>
            _selectChoice(3),
        const SingleActivator(LogicalKeyboardKey.numpad1): () =>
            _selectChoice(0),
        const SingleActivator(LogicalKeyboardKey.numpad2): () =>
            _selectChoice(1),
        const SingleActivator(LogicalKeyboardKey.numpad3): () =>
            _selectChoice(2),
        const SingleActivator(LogicalKeyboardKey.numpad4): () =>
            _selectChoice(3),
      });
    }
    if (question.type.isChoice || question.type.isTrueFalse) {
      bindings[const SingleActivator(LogicalKeyboardKey.enter)] = _next;
      bindings[const SingleActivator(LogicalKeyboardKey.numpadEnter)] = _next;
    }
    return bindings;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hasQuestions = _hasQuestions;
    final theme = Theme.of(context);
    final quizTheme = theme.copyWith(
      textTheme: theme.textTheme.apply(fontSizeFactor: _quizTextScale),
    );
    return Theme(
      data: quizTheme,
      child: Builder(
        builder: (context) => BannerScaffold(
          appBar: AppBar(
            title: Text(l10n.quizTitle),
            actions: const [HomeButton()],
          ),
          body: CallbackShortcuts(
            bindings: _shortcuts(),
            child: Focus(
              focusNode: _focusNode,
              autofocus: true,
              child: hasQuestions
                  ? (_finished
                        ? _buildSummary(context, l10n)
                        : _buildQuestion(context, l10n))
                  : _buildEmpty(context, l10n),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmpty(BuildContext context, AppLocalizations l10n) {
    final colors = context.andillo;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.quiz_outlined, size: 48, color: colors.primary),
            const SizedBox(height: 12),
            Text(
              l10n.quizErrorNoQuestions,
              textAlign: TextAlign.center,
              style: TextStyle(color: colors.textMuted),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => Navigator.of(context).maybePop(),
              child: Text(l10n.quizSummaryClose),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuestion(BuildContext context, AppLocalizations l10n) {
    final question = _question;
    final colors = context.andillo;
    final theme = Theme.of(context);
    final answer = _answers[_index];
    final answered = answer != null;
    final progress = (_index + (answered ? 1 : 0)) / _questions.length;

    return ListView(
      controller: _scrollController,
      padding: const EdgeInsets.all(22),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(AndilloRadii.pill),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 6,
                    backgroundColor: colors.surfaceAlt,
                    color: colors.primary,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _TypeChip(type: question.type, l10n: l10n),
                    const Spacer(),
                    Text(
                      l10n.quizQuestionProgress(_index + 1, _questions.length),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colors.textMuted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildClipCard(context, l10n),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: colors.surface.withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(AndilloRadii.xl),
                    border: Border.all(
                      color: colors.primary.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildPrompt(context, l10n, question),
                      const SizedBox(height: 18),
                      if (question.type.isChoice)
                        ..._buildChoices(context, l10n, question, answered)
                      else if (question.type.isTrueFalse)
                        _buildTrueFalse(context, l10n, question, answered)
                      else
                        _buildFreeResponse(context, l10n, question, answered),
                    ],
                  ),
                ),
                if (answered) ...[
                  const SizedBox(height: 14),
                  _FeedbackCard(
                    question: question,
                    answer: answer,
                    showSource: !question.type.isFreeResponse,
                    l10n: l10n,
                  ),
                ],
                if (answered ||
                    (question.type.isFreeResponse && _freeRevealed)) ...[
                  const SizedBox(height: 14),
                  Align(
                    alignment: Alignment.centerRight,
                    child: FilledButton.icon(
                      key: const ValueKey('quiz-next'),
                      onPressed: _canNext ? _next : null,
                      icon: Icon(
                        _index + 1 >= _questions.length
                            ? Icons.flag_outlined
                            : Icons.arrow_forward,
                      ),
                      label: Text(
                        _index + 1 >= _questions.length
                            ? l10n.quizFinish
                            : l10n.quizNext,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildClipCard(BuildContext context, AppLocalizations l10n) {
    final colors = context.andillo;
    final theme = Theme.of(context);
    final question = _question;
    final canFocus = !_videoMissing && _supportsFocus(question);
    final video = _playback.buildVideo();
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: colors.surface.withValues(alpha: 0.82),
        borderRadius: BorderRadius.circular(AndilloRadii.lg),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AndilloRadii.md),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (_hasVideo)
                    video
                  else
                    ColoredBox(
                      color: Colors.black.withValues(alpha: 0.55),
                      child: Center(
                        child: Icon(
                          Icons.graphic_eq,
                          color: colors.textMuted,
                          size: 34,
                        ),
                      ),
                    ),
                  if (_videoMissing)
                    ColoredBox(
                      key: const ValueKey('quiz-clip-missing'),
                      color: Colors.black.withValues(alpha: 0.78),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.videocam_off_outlined,
                              color: colors.textMuted,
                              size: 36,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              l10n.quizClipUnavailable,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              IconButton(
                key: const ValueKey('quiz-play-pause'),
                tooltip: _playing ? l10n.quizPauseClip : l10n.quizPlayClip,
                onPressed: () => unawaited(_togglePlay()),
                icon: Icon(
                  _playing ? Icons.pause_circle_filled : Icons.play_circle_fill,
                ),
                color: colors.primary,
              ),
              IconButton(
                key: const ValueKey('quiz-replay-clip'),
                tooltip: l10n.quizReplayClip,
                onPressed: () => unawaited(_replayClip()),
                icon: const Icon(Icons.replay),
                color: colors.primarySoft,
              ),
              if (canFocus)
                TextButton.icon(
                  key: const ValueKey('quiz-focus-clip'),
                  onPressed: () {
                    setState(() => _autoFocusArmed = false);
                    unawaited(_playFocusSegment());
                  },
                  icon: const Icon(
                    Icons.center_focus_strong_outlined,
                    size: 18,
                  ),
                  label: Text(l10n.quizClipFocus),
                ),
              const SizedBox(width: 4),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AndilloRadii.pill),
                  child: LinearProgressIndicator(
                    value: _clipProgress,
                    minHeight: 4,
                    backgroundColor: colors.surfaceAlt,
                    color: colors.primary,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '${_formatTimestamp(_position)} / ${_formatTimestamp(_duration)}',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colors.textMuted,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          if (_clipError != null && !_videoMissing)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                l10n.quizClipError(_clipError!),
                style: theme.textTheme.bodySmall?.copyWith(color: colors.coral),
              ),
            ),
        ],
      ),
    );
  }

  double get _clipProgress {
    final total = _duration.inMilliseconds;
    if (total <= 0) {
      return 0;
    }
    return (_position.inMilliseconds / total).clamp(0.0, 1.0);
  }

  static String _formatTimestamp(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds.remainder(60);
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  Widget _buildPrompt(
    BuildContext context,
    AppLocalizations l10n,
    QuizQuestion question,
  ) {
    final colors = context.andillo;
    final theme = Theme.of(context);
    final promptStyle = theme.textTheme.titleMedium?.copyWith(
      color: colors.text,
      height: 1.4,
    );
    final jpStyle = theme.textTheme.headlineMedium?.copyWith(
      fontFamily: 'NotoSansJP',
      color: colors.primarySoft,
      height: 1.4,
    );

    switch (question.type) {
      case QuizQuestionType.multipleChoice:
        return QuizJapaneseText(
          l10n.quizPromptMultipleChoice(question.targetWord ?? ''),
          textAlign: TextAlign.center,
          style: promptStyle,
        );
      case QuizQuestionType.freeMeaning:
        return Text(
          l10n.quizPromptFreeMeaning,
          textAlign: TextAlign.center,
          style: promptStyle,
        );
      case QuizQuestionType.translation:
        return Text(
          l10n.quizPromptTranslation,
          textAlign: TextAlign.center,
          style: promptStyle,
        );
      case QuizQuestionType.kanjiMeaning:
        final kanji = question.targetKanji ?? question.targetWord ?? '';
        return Column(
          children: [
            QuizJapaneseText(
              l10n.quizPromptKanjiMeaning(kanji),
              textAlign: TextAlign.center,
              style: promptStyle,
            ),
            if (kanji.isNotEmpty) ...[
              const SizedBox(height: 12),
              QuizJapaneseText(
                kanji,
                textAlign: TextAlign.center,
                style: theme.textTheme.displayMedium?.copyWith(
                  fontFamily: 'NotoSansJP',
                  color: colors.primarySoft,
                ),
              ),
            ],
          ],
        );
      case QuizQuestionType.listeningChoice:
        return Column(
          children: [
            Text(
              l10n.quizPromptListening,
              textAlign: TextAlign.center,
              style: promptStyle,
            ),
            if (question.hasFocusSegment) ...[
              const SizedBox(height: 6),
              Text(
                l10n.quizListeningHint,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.textMuted,
                ),
              ),
            ],
          ],
        );
      case QuizQuestionType.readingChoice:
        final word = question.targetWord ?? '';
        return Column(
          children: [
            QuizJapaneseText(
              l10n.quizPromptReading(word),
              textAlign: TextAlign.center,
              style: promptStyle,
            ),
            if (word.isNotEmpty) ...[
              const SizedBox(height: 12),
              QuizJapaneseText(
                word,
                textAlign: TextAlign.center,
                style: jpStyle,
              ),
            ],
          ],
        );
      case QuizQuestionType.clozeChoice:
        final text = question.displayText ?? question.sourceText;
        return Column(
          children: [
            Text(
              l10n.quizPromptCloze,
              textAlign: TextAlign.center,
              style: promptStyle,
            ),
            if (text.isNotEmpty) ...[
              const SizedBox(height: 12),
              QuizJapaneseText(
                text,
                textAlign: TextAlign.center,
                style: jpStyle,
              ),
            ],
          ],
        );
      case QuizQuestionType.trueFalse:
        final value = question.displayText ?? question.sourceText;
        return Column(
          children: [
            Text(
              l10n.quizPromptTrueFalse,
              textAlign: TextAlign.center,
              style: promptStyle,
            ),
            if (value.isNotEmpty) ...[
              const SizedBox(height: 12),
              QuizJapaneseText(
                l10n.quizStatementWord(value),
                textAlign: TextAlign.center,
                style: promptStyle?.copyWith(fontFamily: 'NotoSansJP'),
              ),
            ],
          ],
        );
    }
  }

  List<Widget> _buildChoices(
    BuildContext context,
    AppLocalizations l10n,
    QuizQuestion question,
    bool answered,
  ) {
    final correctIndex =
        question.correctIndex ??
        question.choices.indexOf(question.correctAnswer);
    return [
      for (var choice = 0; choice < question.choices.length; choice++)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _ChoiceButton(
            key: ValueKey('quiz-choice-$choice'),
            letter: String.fromCharCode('A'.codeUnitAt(0) + choice),
            text: question.choices[choice],
            selected: _selectedChoice == choice,
            correct: choice == correctIndex,
            revealed: answered,
            onPressed: () => _selectChoice(choice),
          ),
        ),
    ];
  }

  Widget _buildTrueFalse(
    BuildContext context,
    AppLocalizations l10n,
    QuizQuestion question,
    bool answered,
  ) {
    final correctBool =
        question.correctBool ??
        question.correctAnswer.trim().toLowerCase() == 'true';
    return Row(
      children: [
        Expanded(
          child: _TrueFalseButton(
            key: const ValueKey('quiz-true'),
            label: l10n.quizTrue,
            icon: Icons.check,
            selected: _selectedBool == true,
            correct: correctBool,
            revealed: answered,
            onPressed: () => _selectBool(true),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _TrueFalseButton(
            key: const ValueKey('quiz-false'),
            label: l10n.quizFalse,
            icon: Icons.close,
            selected: _selectedBool == false,
            correct: !correctBool,
            revealed: answered,
            onPressed: () => _selectBool(false),
          ),
        ),
      ],
    );
  }

  Widget _buildFreeResponse(
    BuildContext context,
    AppLocalizations l10n,
    QuizQuestion question,
    bool answered,
  ) {
    final colors = context.andillo;
    final theme = Theme.of(context);
    final response = _freeController.text.trim();
    final suggestion = _freeRevealed && !_freeDontKnow
        ? scoreFreeResponse(response, question.acceptedKeywords)
        : null;
    final translation = question.sourceTranslation?.trim();
    final hasReferenceTranslation =
        translation != null && translation.isNotEmpty;
    final referenceLabel = question.type == QuizQuestionType.translation
        ? (hasReferenceTranslation
              ? l10n.quizReferenceTranslation
              : l10n.quizReferenceFallback)
        : (hasReferenceTranslation
              ? l10n.quizReferenceMeaning
              : l10n.quizReferenceFallback);
    final showSourceTranslation =
        hasReferenceTranslation && translation != question.correctAnswer;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!_freeRevealed) ...[
          TextField(
            key: const ValueKey('quiz-free-input'),
            controller: _freeController,
            minLines: 2,
            maxLines: 5,
            textInputAction: TextInputAction.newline,
            decoration: InputDecoration(
              hintText: l10n.quizFreeHint,
              border: const OutlineInputBorder(),
            ),
            onChanged: (_) {
              if (mounted) {
                setState(() {});
              }
            },
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              FilledButton(
                key: const ValueKey('quiz-free-submit'),
                onPressed: _submitFree,
                child: Text(l10n.quizSubmit),
              ),
              OutlinedButton(
                key: const ValueKey('quiz-free-dont-know'),
                onPressed: _dontKnow,
                child: Text(l10n.quizDontKnow),
              ),
            ],
          ),
        ] else ...[
          _DetailBlock(
            label: l10n.quizYourAnswer,
            value: _freeDontKnow || response.isEmpty
                ? l10n.quizDontKnow
                : response,
          ),
          const SizedBox(height: 12),
          _DetailBlock(
            label: referenceLabel,
            value: question.correctAnswer,
            japanese: true,
          ),
          if (question.sourceText.trim().isNotEmpty) ...[
            const SizedBox(height: 12),
            _DetailBlock(
              label: l10n.quizTranscript,
              value: question.sourceText,
              japanese: true,
            ),
          ],
          if (showSourceTranslation) ...[
            const SizedBox(height: 12),
            _DetailBlock(
              label: l10n.quizReferenceTranslation,
              value: translation,
            ),
          ],
          if (question.acceptedKeywords.isNotEmpty) ...[
            const SizedBox(height: 12),
            _DetailBlock(
              label: l10n.quizKeyWords,
              value: question.acceptedKeywords.join(', '),
            ),
          ],
          if (suggestion != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colors.surfaceAlt.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(AndilloRadii.md),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    suggestion.suggestedCorrect
                        ? Icons.lightbulb_outline
                        : Icons.info_outline,
                    size: 18,
                    color: suggestion.suggestedCorrect
                        ? colors.primary
                        : colors.amber,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      suggestion.suggestedCorrect
                          ? l10n.quizFreeSuggestedCorrect
                          : l10n.quizFreeSuggestedWrong,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.textMuted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (!_freeDontKnow && _freeGrade == null) ...[
            const SizedBox(height: 14),
            Text(l10n.quizSelfGradePrompt, style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                FilledButton(
                  key: const ValueKey('quiz-self-grade-correct'),
                  onPressed: () => _selfGrade(true),
                  child: Text(l10n.quizSelfGradeCorrect),
                ),
                OutlinedButton(
                  key: const ValueKey('quiz-self-grade-wrong'),
                  onPressed: () => _selfGrade(false),
                  child: Text(l10n.quizSelfGradeWrong),
                ),
              ],
            ),
          ],
        ],
      ],
    );
  }

  Widget _buildSummary(BuildContext context, AppLocalizations l10n) {
    final colors = context.andillo;
    final theme = Theme.of(context);
    final total = _questions.length;
    final correct = [
      for (var i = 0; i < _questions.length; i++)
        if (_answers[i]?.correct == true) i,
    ].length;
    final percent = total == 0 ? 0 : (correct / total * 100).round();

    final byType = <QuizQuestionType, _TypeScore>{};
    for (var i = 0; i < _questions.length; i++) {
      final type = _questions[i].type;
      final score = byType.putIfAbsent(type, _TypeScore.new);
      score.total++;
      if (_answers[i]?.correct == true) {
        score.correct++;
      }
    }
    final missed = <int>[
      for (var i = 0; i < _questions.length; i++)
        if (_answers[i]?.correct != true) i,
    ];

    return ListView(
      controller: _scrollController,
      padding: const EdgeInsets.all(22),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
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
                        l10n.quizSummaryTitle,
                        style: theme.textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        l10n.quizSummaryScore(correct, total),
                        style: theme.textTheme.displaySmall?.copyWith(
                          color: colors.primary,
                        ),
                      ),
                      Text(
                        l10n.quizSummaryPercent(percent),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (_saving)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              l10n.quizSavingResult,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.textMuted,
                              ),
                            ),
                          ],
                        )
                      else if (_saveError != null)
                        Text(
                          l10n.quizSummarySaveError(_saveError!),
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.coral,
                          ),
                        )
                      else if (_saved)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.cloud_done_outlined,
                              size: 16,
                              color: colors.primary,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              l10n.quizSummarySaved,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.textMuted,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  l10n.quizSummaryByType,
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final entry in byType.entries)
                      Chip(
                        label: Text(
                          '${quizQuestionTypeLabel(l10n, entry.key)}: '
                          '${entry.value.correct}/${entry.value.total}',
                        ),
                      ),
                  ],
                ),
                if (missed.isNotEmpty) ...[
                  const SizedBox(height: 18),
                  Text(
                    l10n.quizSummaryMissed,
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  for (final index in missed)
                    _MissedCard(
                      question: _questions[index],
                      answer: _answers[index],
                      l10n: l10n,
                    ),
                ],
                const SizedBox(height: 22),
                Text(l10n.quizReviewTitle, style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                QuizQuestionsPreviewList(quiz: widget.quiz, answers: _answers),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  alignment: WrapAlignment.end,
                  children: [
                    OutlinedButton(
                      key: const ValueKey('quiz-summary-close'),
                      onPressed: () => Navigator.of(context).maybePop(),
                      child: Text(l10n.quizSummaryClose),
                    ),
                    OutlinedButton(
                      key: const ValueKey('quiz-summary-new'),
                      onPressed: () => Navigator.of(context).maybePop(),
                      child: Text(l10n.quizSummaryNew),
                    ),
                    FilledButton.icon(
                      key: const ValueKey('quiz-summary-retry'),
                      onPressed: _retry,
                      icon: const Icon(Icons.refresh),
                      label: Text(l10n.quizSummaryRetry),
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

class _TypeChip extends StatelessWidget {
  const _TypeChip({required this.type, required this.l10n});

  final QuizQuestionType type;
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
        quizQuestionTypeLabel(l10n, type),
        style: Theme.of(context).textTheme.labelMedium
            ?.copyWith(color: colors.primary, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _ChoiceButton extends StatelessWidget {
  const _ChoiceButton({
    required this.letter,
    required this.text,
    required this.selected,
    required this.correct,
    required this.revealed,
    required this.onPressed,
    super.key,
  });

  final String letter;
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
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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
              letter,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: QuizJapaneseText(text, tapEnabled: false)),
          if (revealed && correct)
            Icon(Icons.check_circle, color: colors.primary, size: 20),
          if (revealed && selected && !correct)
            Icon(Icons.cancel, color: colors.coral, size: 20),
        ],
      ),
    );
  }
}

class _TrueFalseButton extends StatelessWidget {
  const _TrueFalseButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.correct,
    required this.revealed,
    required this.onPressed,
    super.key,
  });

  final String label;
  final IconData icon;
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
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        side: BorderSide(color: color.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [Icon(icon, size: 18), const SizedBox(width: 8), Text(label)],
      ),
    );
  }
}

class _FeedbackCard extends StatelessWidget {
  const _FeedbackCard({
    required this.question,
    required this.answer,
    required this.showSource,
    required this.l10n,
  });

  final QuizQuestion question;
  final QuizAnswer answer;
  final bool showSource;
  final AppLocalizations l10n;

  String _correctAnswerLabel() {
    if (question.type.isTrueFalse) {
      final correctBool =
          question.correctBool ??
          question.correctAnswer.trim().toLowerCase() == 'true';
      return correctBool ? l10n.quizTrue : l10n.quizFalse;
    }
    if (question.type.isChoice) {
      return question.correctChoice;
    }
    return question.correctAnswer;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;
    final theme = Theme.of(context);
    final correct = answer.correct;
    final color = correct ? colors.primary : colors.coral;
    final explanation = question.explanation?.trim();
    final translation = question.sourceTranslation?.trim();
    return Container(
      key: const ValueKey('quiz-feedback'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AndilloRadii.lg),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                correct ? Icons.check_circle_outline : Icons.cancel_outlined,
                size: 20,
                color: color,
              ),
              const SizedBox(width: 8),
              Text(
                correct ? l10n.quizCorrect : l10n.quizIncorrect,
                style: theme.textTheme.titleSmall?.copyWith(color: color),
              ),
            ],
          ),
          const SizedBox(height: 8),
          QuizJapaneseText(
            l10n.quizCorrectAnswer(_correctAnswerLabel()),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.text,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (explanation != null && explanation.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              l10n.quizExplanation,
              style: theme.textTheme.labelMedium?.copyWith(
                color: colors.textMuted,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 2),
            QuizJapaneseText(
              explanation,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.textMuted,
                height: 1.45,
              ),
            ),
          ],
          if (showSource && question.sourceText.trim().isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              l10n.quizTranscript,
              style: theme.textTheme.labelMedium?.copyWith(
                color: colors.textMuted,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 2),
            QuizJapaneseText(
              question.sourceText,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontFamily: 'NotoSansJP',
                color: colors.text,
                height: 1.5,
              ),
            ),
          ],
          if (showSource && translation != null && translation.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              l10n.quizReferenceTranslation,
              style: theme.textTheme.labelMedium?.copyWith(
                color: colors.textMuted,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              translation,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.textMuted,
                height: 1.45,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DetailBlock extends StatelessWidget {
  const _DetailBlock({
    required this.label,
    required this.value,
    this.japanese = false,
  });

  final String label;
  final String value;
  final bool japanese;

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: colors.textMuted,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 2),
        QuizJapaneseText(
          value,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colors.text,
            height: 1.5,
            fontFamily: japanese ? 'NotoSansJP' : null,
          ),
        ),
      ],
    );
  }
}

class _MissedCard extends StatelessWidget {
  const _MissedCard({
    required this.question,
    required this.answer,
    required this.l10n,
  });

  final QuizQuestion question;
  final QuizAnswer? answer;
  final AppLocalizations l10n;

  String _correctAnswerLabel() {
    if (question.type.isTrueFalse) {
      final correctBool =
          question.correctBool ??
          question.correctAnswer.trim().toLowerCase() == 'true';
      return correctBool ? l10n.quizTrue : l10n.quizFalse;
    }
    if (question.type.isChoice) {
      return question.correctChoice;
    }
    return question.correctAnswer;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;
    final theme = Theme.of(context);
    final target =
        question.targetKanji ??
        question.targetWord ??
        question.displayText ??
        question.correctChoice;
    final response = answer?.response.trim() ?? '';
    final prompt = switch (question.type) {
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

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surface.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(AndilloRadii.lg),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  quizQuestionTypeLabel(l10n, question.type),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.textMuted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Icon(Icons.close, size: 18, color: colors.coral),
            ],
          ),
          const SizedBox(height: 6),
          QuizJapaneseText(prompt, style: theme.textTheme.bodyMedium),
          if (target.trim().isNotEmpty) ...[
            const SizedBox(height: 4),
            QuizJapaneseText(
              target,
              style: theme.textTheme.titleMedium?.copyWith(
                fontFamily: 'NotoSansJP',
                color: colors.primarySoft,
              ),
            ),
          ],
          if (question.sourceText.trim().isNotEmpty) ...[
            const SizedBox(height: 4),
            QuizJapaneseText(
              question.sourceText,
              style: theme.textTheme.bodySmall?.copyWith(
                fontFamily: 'NotoSansJP',
                color: colors.textMuted,
              ),
            ),
          ],
          if (question.sourceTranslation?.trim().isNotEmpty == true) ...[
            const SizedBox(height: 2),
            Text(
              question.sourceTranslation!.trim(),
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.textMuted,
              ),
            ),
          ],
          const SizedBox(height: 8),
          QuizJapaneseText(
            '${l10n.quizYourAnswer}: '
            '${response.isEmpty ? l10n.quizDontKnow : response}',
            style: theme.textTheme.bodySmall?.copyWith(color: colors.textMuted),
          ),
          const SizedBox(height: 2),
          QuizJapaneseText(
            l10n.quizCorrectAnswer(_correctAnswerLabel()),
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _TypeScore {
  int correct = 0;
  int total = 0;
}
