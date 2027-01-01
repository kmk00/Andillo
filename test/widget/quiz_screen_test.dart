import 'dart:async';
import 'dart:io';

import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/theme/app_theme.dart';
import 'package:andillo/features/jlpt/domain/jlpt_models.dart';
import 'package:andillo/features/player/script_playback.dart';
import 'package:andillo/features/quiz/data/quiz_service.dart';
import 'package:andillo/features/quiz/domain/quiz_models.dart';
import 'package:andillo/features/quiz/presentation/quiz_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _FakeScriptPlayback implements ScriptPlayback {
  final _positionController = StreamController<Duration>.broadcast();
  final _durationController = StreamController<Duration>.broadcast();
  final _playingController = StreamController<bool>.broadcast();
  final _hasVideoController = StreamController<bool>.broadcast();
  final _errorController = StreamController<String>.broadcast();
  final opened = <String>[];
  final seeks = <Duration>[];
  Duration _position = Duration.zero;
  bool _playing = false;
  var _disposed = false;
  int playCalls = 0;

  @override
  bool get hasVideo => true;

  @override
  Duration get position => _position;

  @override
  Duration get duration => const Duration(seconds: 12);

  @override
  bool get playing => _playing;

  @override
  Stream<Duration> get positionStream => _positionController.stream;

  @override
  Stream<Duration> get durationStream => _durationController.stream;

  @override
  Stream<bool> get playingStream => _playingController.stream;

  @override
  Stream<bool> get hasVideoStream => _hasVideoController.stream;

  @override
  Stream<String> get errorStream => _errorController.stream;

  @override
  Widget buildVideo() =>
      const ColoredBox(key: ValueKey('fake-quiz-video'), color: Colors.black);

  @override
  Future<void> open(String path, {Duration start = Duration.zero}) async {
    opened.add(path);
    _position = start;
    _playing = false;
    _positionController.add(start);
    _playingController.add(false);
  }

  void emitDuration(Duration duration) {
    _durationController.add(duration);
  }

  void emitPosition(Duration position) {
    _position = position;
    _positionController.add(position);
  }

  @override
  Future<void> playOrPause() async {
    playCalls++;
    _playing = !_playing;
    _playingController.add(_playing);
  }

  @override
  Future<void> seek(Duration position) async {
    seeks.add(position);
    _position = position;
    _positionController.add(position);
  }

  @override
  Future<void> dispose() async {
    if (_disposed) {
      return;
    }
    _disposed = true;
    await _positionController.close();
    await _durationController.close();
    await _playingController.close();
    await _hasVideoController.close();
    await _errorController.close();
  }
}

class _FakeQuizService implements QuizService {
  final List<
    ({
      Quiz quiz,
      List<QuizAnswer> answers,
      DateTime startedAt,
      DateTime? completedAt,
      int elapsedMs,
    })
  >
  savedAttempts = [];
  Completer<void>? saveGate;
  Object? saveError;

  @override
  Future<Quiz> generateQuiz(
    QuizConfig config, {
    String? episodeId,
    void Function(QuizProgress progress)? onProgress,
  }) async {
    throw UnimplementedError();
  }

  @override
  Future<List<QuizHistoryEntry>> history(String episodeId) async => const [];

  @override
  Future<QuizAttempt> saveAttempt({
    required Quiz quiz,
    required List<QuizAnswer> answers,
    required DateTime startedAt,
    DateTime? completedAt,
    int elapsedMs = 0,
  }) async {
    final gate = saveGate;
    if (gate != null) {
      await gate.future;
    }
    final error = saveError;
    if (error != null) {
      if (error is Exception) {
        throw error;
      }
      if (error is Error) {
        throw error;
      }
      throw StateError('$error');
    }
    savedAttempts.add((
      quiz: quiz,
      answers: List.unmodifiable(answers),
      startedAt: startedAt,
      completedAt: completedAt,
      elapsedMs: elapsedMs,
    ));
    return QuizAttempt(
      id: 'attempt-${savedAttempts.length}',
      quizId: quiz.id,
      startedAt: startedAt,
      completedAt: completedAt ?? DateTime.now(),
      answers: List.unmodifiable(answers),
      elapsedMs: elapsedMs,
    );
  }

  @override
  Future<void> deleteQuiz(Quiz quiz) async {}
}

Quiz _quizWith({required List<QuizQuestion> questions}) {
  return Quiz(
    id: 'quiz-1',
    showId: 'show-1',
    episodeId: 'ep-1',
    createdAt: DateTime(2026, 12, 10),
    config: QuizConfig(
      levels: const {JlptLevel.n5},
      questionCount: questions.length,
    ),
    questions: questions,
  );
}

List<QuizQuestion> _questions(String dirPath) => [
  QuizQuestion(
    id: 'q1',
    index: 0,
    type: QuizQuestionType.multipleChoice,
    clipPath: '$dirPath/clip1.mp4',
    startMs: 0,
    endMs: 2000,
    sourceText: '映画を見た',
    sourceTranslation: 'I watched a movie',
    correctAnswer: 'movie',
    targetWord: '映画',
    choices: const ['movie', 'music', 'food', 'book'],
    correctIndex: 0,
    explanation: '映画 means movie.',
  ),
  const QuizQuestion(
    id: 'q2',
    index: 1,
    type: QuizQuestionType.freeMeaning,
    clipPath: '',
    startMs: 2000,
    endMs: 4000,
    sourceText: '映画を見た',
    sourceTranslation: 'I watched a movie',
    correctAnswer: 'I watched a movie',
    acceptedKeywords: ['watched', 'movie'],
  ),
  const QuizQuestion(
    id: 'q3',
    index: 2,
    type: QuizQuestionType.trueFalse,
    clipPath: '',
    startMs: 4000,
    endMs: 6000,
    sourceText: '映画を見た',
    displayText: '映画',
    correctAnswer: 'true',
    correctBool: true,
  ),
];

Widget _app(Quiz quiz, _FakeScriptPlayback playback, _FakeQuizService service) {
  return ProviderScope(
    overrides: [quizServiceProvider.overrideWith((ref) async => service)],
    child: MaterialApp(
      locale: const Locale('en'),
      theme: AndilloTheme.dark(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: QuizScreen(quiz: quiz, playback: playback),
    ),
  );
}

void _useBigSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(1400, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  late Directory tempDir;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('andillo-quiz-test-');
    File('${tempDir.path}/clip1.mp4').writeAsStringSync('clip');
  });

  tearDown(() {
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  testWidgets(
    'answers choice, free response and true/false then saves attempt',
    (tester) async {
      _useBigSurface(tester);
      final playback = _FakeScriptPlayback();
      addTearDown(playback.dispose);
      final service = _FakeQuizService();
      final quiz = _quizWith(questions: _questions(tempDir.path));

      await tester.pumpWidget(_app(quiz, playback, service));
      await tester.pumpAndSettle();

      expect(playback.opened, ['${tempDir.path}/clip1.mp4']);
      expect(playback.playing, isTrue);
      expect(find.byKey(const ValueKey('fake-quiz-video')), findsOneWidget);
      expect(find.text('Question 1 / 3'), findsOneWidget);
      expect(find.text('What does the word「映画」mean?'), findsOneWidget);
      expect(find.text('ABCD: word meaning'), findsOneWidget);

      // Pause and replay controls.
      await tester.tap(find.byTooltip('Pause'));
      await tester.pump();
      expect(playback.playing, isFalse);
      await tester.tap(find.byTooltip('Replay clip'));
      await tester.pump();
      expect(playback.seeks, contains(Duration.zero));
      expect(playback.playing, isTrue);

      await tester.tap(find.text('movie'));
      await tester.pump();
      expect(find.text('Correct!'), findsOneWidget);
      expect(find.text('Correct answer: movie'), findsOneWidget);
      expect(find.text('映画 means movie.'), findsOneWidget);
      expect(find.text('I watched a movie'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('quiz-next')));
      await tester.pumpAndSettle();
      expect(find.text('Question 2 / 3'), findsOneWidget);
      expect(
        find.text('Explain in your own words what is happening in this scene.'),
        findsOneWidget,
      );

      await tester.enterText(
        find.byKey(const ValueKey('quiz-free-input')),
        'I watched that movie',
      );
      await tester.tap(find.text('Check'));
      await tester.pump();

      expect(find.text('Your answer'), findsOneWidget);
      expect(find.text('I watched that movie'), findsOneWidget);
      expect(find.text('Model answer'), findsOneWidget);
      expect(find.text('I watched a movie'), findsWidgets);
      expect(find.text('Keywords'), findsOneWidget);
      expect(find.text('watched, movie'), findsOneWidget);
      expect(find.text('Your answer contains the key words.'), findsOneWidget);
      expect(find.text('Was your answer a match?'), findsOneWidget);

      // Next is disabled until self-grading.
      expect(
        tester
            .widget<FilledButton>(find.byKey(const ValueKey('quiz-next')))
            .onPressed,
        isNull,
      );

      await tester.tap(find.byKey(const ValueKey('quiz-self-grade-correct')));
      await tester.pump();
      expect(find.text('Correct!'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('quiz-next')));
      await tester.pumpAndSettle();
      expect(find.text('Question 3 / 3'), findsOneWidget);
      expect(find.text('Is this statement true?'), findsOneWidget);
      expect(find.text('The word「映画」appears in this clip.'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('quiz-true')));
      await tester.pump();
      expect(find.text('Correct!'), findsOneWidget);
      expect(find.text('Show result'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('quiz-next')));
      await tester.pumpAndSettle();

      expect(find.text('Quiz result'), findsOneWidget);
      expect(find.text('3 / 3'), findsOneWidget);
      expect(find.text('100% correct'), findsOneWidget);
      expect(find.text('By question type'), findsOneWidget);
      expect(
        find.text('The quiz and result were saved locally.'),
        findsOneWidget,
      );
      expect(service.savedAttempts, hasLength(1));
      final attempt = service.savedAttempts.single;
      expect(attempt.quiz.id, quiz.id);
      expect(attempt.answers, hasLength(3));
      expect(attempt.answers[0].response, 'movie');
      expect(attempt.answers[0].correct, isTrue);
      expect(attempt.answers[1].response, 'I watched that movie');
      expect(attempt.answers[1].correct, isTrue);
      expect(attempt.answers[1].selfGraded, isTrue);
      expect(attempt.answers[2].response, 'true');
      expect(attempt.answers[2].correct, isTrue);

      // Retry resets the same quiz and starts a new attempt.
      await tester.tap(find.byKey(const ValueKey('quiz-summary-retry')));
      await tester.pumpAndSettle();
      expect(find.text('Question 1 / 3'), findsOneWidget);
    },
  );

  testWidgets('dont know on free response marks incorrect and missing clip', (
    tester,
  ) async {
    _useBigSurface(tester);
    final playback = _FakeScriptPlayback();
    addTearDown(playback.dispose);
    final service = _FakeQuizService();
    final quiz = _quizWith(
      questions: const [
        QuizQuestion(
          id: 'free-1',
          index: 0,
          type: QuizQuestionType.freeMeaning,
          clipPath: '/tmp/andillo-quiz-missing-clip.mp4',
          startMs: 0,
          endMs: 2000,
          sourceText: '友達に会った',
          correctAnswer: 'Met a friend',
          acceptedKeywords: ['friend'],
        ),
      ],
    );

    await tester.pumpWidget(_app(quiz, playback, service));
    await tester.pumpAndSettle();

    expect(find.text('The video clip is unavailable.'), findsOneWidget);
    expect(find.byKey(const ValueKey('fake-quiz-video')), findsOneWidget);
    expect(
      find.text('Explain in your own words what is happening in this scene.'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('quiz-free-dont-know')));
    await tester.pump();

    expect(find.text('Incorrect'), findsOneWidget);
    expect(
      find.text('No translation subtitle — use these meanings:'),
      findsOneWidget,
    );
    expect(find.text('Met a friend'), findsOneWidget);
    expect(find.text('Was your answer a match?'), findsNothing);
    expect(find.text('Show result'), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(find.byKey(const ValueKey('quiz-next')))
          .onPressed,
      isNotNull,
    );

    await tester.tap(find.byKey(const ValueKey('quiz-next')));
    await tester.pumpAndSettle();

    expect(find.text('0 / 1'), findsOneWidget);
    expect(find.text('Questions to review'), findsOneWidget);
    expect(find.text('Questions and clips'), findsOneWidget);
    expect(find.byKey(const ValueKey('quiz-preview-free-1')), findsOneWidget);
    expect(find.text('Met a friend'), findsWidgets);
    expect(service.savedAttempts, hasLength(1));
    expect(service.savedAttempts.single.answers.single.correct, isFalse);
    expect(service.savedAttempts.single.answers.single.selfGraded, isTrue);
  });

  testWidgets('listening clip plays the whole line then the focus fragment', (
    tester,
  ) async {
    _useBigSurface(tester);
    final playback = _FakeScriptPlayback();
    addTearDown(playback.dispose);
    final service = _FakeQuizService();
    final quiz = _quizWith(
      questions: [
        QuizQuestion(
          id: 'listen-1',
          index: 0,
          type: QuizQuestionType.listeningChoice,
          clipPath: '${tempDir.path}/clip1.mp4',
          startMs: 1000,
          endMs: 6000,
          focusStartMs: 3000,
          focusEndMs: 4000,
          sourceText: '映画 見る 友達',
          targetWord: '見る',
          choices: const ['映画', '見る', '友達', '新しい'],
          correctIndex: 1,
          correctAnswer: '見る',
        ),
      ],
    );

    await tester.pumpWidget(_app(quiz, playback, service));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'You will hear the whole utterance first, then the fragment with the word.',
      ),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('quiz-focus-clip')), findsOneWidget);
    expect(playback.opened, ['${tempDir.path}/clip1.mp4']);

    playback
      ..emitDuration(const Duration(seconds: 5))
      ..emitPosition(const Duration(milliseconds: 4950));
    await tester.pump();
    await tester.pump();
    expect(playback.seeks, isNotEmpty);
    expect(playback.seeks.last, const Duration(milliseconds: 1800));

    // The focus fragment stops at its end instead of running to the clip end.
    playback.emitPosition(const Duration(milliseconds: 3400));
    await tester.pump();
    expect(playback.playing, isFalse);
  });

  testWidgets('legacy line-level focus stops after the target word', (
    tester,
  ) async {
    _useBigSurface(tester);
    final playback = _FakeScriptPlayback();
    addTearDown(playback.dispose);
    final service = _FakeQuizService();
    final quiz = _quizWith(
      questions: [
        QuizQuestion(
          id: 'listen-1',
          index: 0,
          type: QuizQuestionType.listeningChoice,
          clipPath: '${tempDir.path}/clip1.mp4',
          startMs: 1000,
          endMs: 7000,
          focusStartMs: 1000,
          focusEndMs: 6000,
          focusIsLineLevel: true,
          sourceText: '大事なのは自分 かわいがること',
          targetWord: '大事',
          choices: const ['音楽', 'さん', '大事', 'お茶'],
          correctIndex: 2,
          correctAnswer: '大事',
        ),
      ],
    );

    await tester.pumpWidget(_app(quiz, playback, service));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('quiz-focus-clip')));
    await tester.pump();
    expect(playback.seeks.last, Duration.zero);

    // 大事 is 2 of 15 characters into a 5000 ms line; with the 350 ms tail the
    // fragment ends around 1017 ms, well before the 6000 ms clip end.
    playback.emitPosition(const Duration(milliseconds: 1050));
    await tester.pump();
    expect(playback.playing, isFalse);
  });

  testWidgets('shows saving state and save error but still shows summary', (
    tester,
  ) async {
    _useBigSurface(tester);
    final playback = _FakeScriptPlayback();
    addTearDown(playback.dispose);
    final service = _FakeQuizService();
    final gate = Completer<void>();
    service.saveGate = gate;
    final quiz = _quizWith(
      questions: const [
        QuizQuestion(
          id: 'tf-1',
          index: 0,
          type: QuizQuestionType.trueFalse,
          clipPath: '',
          startMs: 0,
          endMs: 2000,
          sourceText: '映画を見た',
          displayText: '映画',
          correctAnswer: 'true',
          correctBool: true,
        ),
      ],
    );

    await tester.pumpWidget(_app(quiz, playback, service));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('quiz-true')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('quiz-next')));
    await tester.pump();

    expect(find.text('Saving result…'), findsOneWidget);

    service.saveError = StateError('disk full');
    gate.complete();
    await tester.pumpAndSettle();

    expect(find.text('Quiz result'), findsOneWidget);
    expect(find.textContaining('Could not save the result:'), findsOneWidget);
    expect(find.text('The quiz and result were saved locally.'), findsNothing);
  });
}
