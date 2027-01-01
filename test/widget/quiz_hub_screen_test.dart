import 'dart:async';
import 'dart:io';

import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/theme/app_theme.dart';
import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/media/media_probe.dart';
import 'package:andillo/core/settings/settings_repository.dart';
import 'package:andillo/core/subtitles/models.dart';
import 'package:andillo/features/jlpt/domain/jlpt_models.dart';
import 'package:andillo/features/library/data/library_repository.dart';
import 'package:andillo/features/library/domain/library_models.dart';
import 'package:andillo/features/player/script_playback.dart';
import 'package:andillo/features/quiz/data/quiz_service.dart';
import 'package:andillo/features/quiz/domain/quiz_models.dart';
import 'package:andillo/features/quiz/presentation/quiz_hub_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _FakePreviewPlayback
    implements ScriptPlayback, AudioTrackSelectablePlayback {
  final _positionController = StreamController<Duration>.broadcast();
  final _durationController = StreamController<Duration>.broadcast();
  final _playingController = StreamController<bool>.broadcast();
  final _hasVideoController = StreamController<bool>.broadcast();
  final _errorController = StreamController<String>.broadcast();
  final opened = <String>[];
  final seeks = <Duration>[];
  final selectedAudioTracks = <int>[];
  Duration _position = Duration.zero;
  bool _playing = false;
  var _disposed = false;

  @override
  bool get hasVideo => true;

  @override
  Duration get position => _position;

  @override
  Duration get duration => const Duration(seconds: 10);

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
  Widget buildVideo() => const ColoredBox(
    key: ValueKey('fake-preview-video'),
    color: Colors.black,
  );

  @override
  Future<void> open(String path, {Duration start = Duration.zero}) async {
    opened.add(path);
    _position = start;
    _positionController.add(start);
  }

  @override
  Future<void> selectAudioTrack(int audioTrackIndex) async {
    selectedAudioTracks.add(audioTrackIndex);
  }

  @override
  Future<void> playOrPause() async {
    _playing = !_playing;
    _playingController.add(_playing);
  }

  @override
  Future<void> seek(Duration position) async {
    seeks.add(position);
    _position = position;
    _positionController.add(position);
  }

  void emitDuration(Duration duration) {
    _durationController.add(duration);
  }

  void emitPosition(Duration position) {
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
  _FakeQuizService();

  final String episodeId = 'ep-1';
  final Map<String, List<QuizHistoryEntry>> historyByEpisode = {};
  final List<QuizConfig> generateCalls = [];
  final List<QuizAttempt> savedAttempts = [];
  int historyCalls = 0;
  int deleteCalls = 0;
  String? lastEpisodeId;

  Future<Quiz> Function(
    QuizConfig config,
    void Function(QuizProgress progress)? onProgress,
  )?
  generateHandler;

  void emitProgress(QuizProgress progress) {
    _lastOnProgress?.call(progress);
  }

  void Function(QuizProgress progress)? _lastOnProgress;

  @override
  Future<Quiz> generateQuiz(
    QuizConfig config, {
    String? episodeId,
    void Function(QuizProgress progress)? onProgress,
  }) async {
    generateCalls.add(config);
    lastEpisodeId = episodeId;
    _lastOnProgress = onProgress;
    final handler = generateHandler;
    if (handler != null) {
      return await handler(config, onProgress);
    }
    final quiz = _buildQuiz(config: config);
    historyByEpisode
        .putIfAbsent(this.episodeId, () => [])
        .insert(0, QuizHistoryEntry(quiz: quiz, attempts: const []));
    return quiz;
  }

  @override
  Future<List<QuizHistoryEntry>> history(String episodeId) async {
    historyCalls++;
    return List<QuizHistoryEntry>.of(historyByEpisode[episodeId] ?? const []);
  }

  @override
  Future<QuizAttempt> saveAttempt({
    required Quiz quiz,
    required List<QuizAnswer> answers,
    required DateTime startedAt,
    DateTime? completedAt,
    int elapsedMs = 0,
  }) async {
    final attempt = QuizAttempt(
      id: 'attempt-${savedAttempts.length + 1}',
      quizId: quiz.id,
      startedAt: startedAt,
      completedAt: completedAt ?? DateTime.now(),
      answers: List.unmodifiable(answers),
      elapsedMs: elapsedMs,
    );
    savedAttempts.add(attempt);
    final entries = historyByEpisode[quiz.episodeId];
    if (entries != null) {
      for (var i = 0; i < entries.length; i++) {
        if (entries[i].quiz.id == quiz.id) {
          entries[i] = QuizHistoryEntry(
            quiz: entries[i].quiz,
            attempts: [attempt, ...entries[i].attempts],
          );
          break;
        }
      }
    }
    return attempt;
  }

  @override
  Future<void> deleteQuiz(Quiz quiz) async {
    deleteCalls++;
    final entries = historyByEpisode[episodeId];
    entries?.removeWhere((entry) => entry.quiz.id == quiz.id);
  }
}

Quiz _buildQuiz({QuizConfig? config, String id = 'quiz-1'}) {
  final levels = config?.levels ?? const {JlptLevel.n5};
  return Quiz(
    id: id,
    showId: 'show-1',
    episodeId: 'ep-1',
    createdAt: DateTime(2026, 12, 10, 14, 30),
    config:
        config ??
        QuizConfig(
          levels: levels,
          questionCount: 1,
          types: {QuizQuestionType.multipleChoice},
        ),
    questions: const [
      QuizQuestion(
        id: 'q1',
        index: 0,
        type: QuizQuestionType.multipleChoice,
        clipPath: '',
        startMs: 0,
        endMs: 2000,
        sourceText: '映画を見た',
        correctAnswer: 'movie',
        targetWord: '映画',
        choices: ['movie', 'music', 'food', 'book'],
        correctIndex: 0,
      ),
    ],
  );
}

Future<void> _seed(AppDatabase database) async {
  final repository = LibraryRepository(database);
  final now = DateTime(2026, 12, 10);
  await repository.upsertShow(
    Show(id: 'show-1', title: 'Frieren', createdAt: now, updatedAt: now),
  );
  await repository.upsertEpisode(
    Episode(
      id: 'ep-1',
      showId: 'show-1',
      number: 1,
      title: 'The Journey Begins',
      videoPath: '/tmp/andillo-quiz-missing-video.mkv',
      addedAt: now,
      updatedAt: now,
    ),
  );
}

Widget _app(
  AppDatabase database,
  _FakeQuizService service, {
  ScriptPlayback? previewPlayback,
  Future<List<MediaStreamInfo>> Function(String path)? audioProbe,
}) {
  return ProviderScope(
    overrides: [
      appDatabaseProvider.overrideWithValue(database),
      quizServiceProvider.overrideWith((ref) async => service),
    ],
    child: MaterialApp(
      locale: const Locale('en'),
      theme: AndilloTheme.dark(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: QuizHubScreen(
        showId: 'show-1',
        episodeId: 'ep-1',
        previewPlayback: previewPlayback,
        audioProbe: audioProbe,
      ),
    ),
  );
}

void main() {
  setUp(() {});

  testWidgets('config chips multi-select, validation and generation config', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final database = AppDatabase.memory();
    addTearDown(database.close);
    await tester.runAsync(() => _seed(database));
    final service = _FakeQuizService();

    await tester.pumpWidget(_app(database, service));
    await tester.pumpAndSettle();

    expect(find.text('Clip quiz'), findsOneWidget);
    expect(find.text('Frieren'), findsOneWidget);
    expect(find.textContaining('The Journey Begins'), findsOneWidget);
    expect(
      find.text(
        'Check your understanding of episode scenes with short video clips',
      ),
      findsOneWidget,
    );

    final n4Chip = find.byKey(const ValueKey('quiz-level-n4'));
    expect(tester.widget<FilterChip>(n4Chip).selected, isTrue);
    await tester.tap(n4Chip);
    await tester.pump();
    expect(tester.widget<FilterChip>(n4Chip).selected, isFalse);

    await tester.tap(find.byKey(const ValueKey('quiz-level-n5')));
    await tester.pump();
    expect(find.text('Select at least one level.'), findsOneWidget);
    final generateButton = tester.widget<FilledButton>(
      find.byKey(const ValueKey('quiz-generate')),
    );
    expect(generateButton.onPressed, isNull);

    await tester.tap(n4Chip);
    await tester.pump();
    expect(find.text('Select at least one level.'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('quiz-level-n3')));
    await tester.pump();

    await tester.tap(find.byKey(const ValueKey('quiz-type-all')));
    await tester.pump();
    expect(find.text('Select at least one question type.'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('quiz-type-all')));
    await tester.pump();
    expect(find.text('Select at least one question type.'), findsNothing);

    expect(find.text('100'), findsOneWidget);
    await tester.tap(find.text('15'));
    await tester.pump();

    await tester.enterText(
      find.byKey(const ValueKey('quiz-subtitle-offset')),
      '250',
    );
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('quiz-subtitle-offset-100')));
    await tester.pump();

    await tester.tap(find.byKey(const ValueKey('quiz-generate')));
    await tester.pumpAndSettle();

    expect(service.generateCalls, hasLength(1));
    expect(service.lastEpisodeId, 'ep-1');
    final config = service.generateCalls.single;
    expect(config.levels, {JlptLevel.n4, JlptLevel.n3});
    expect(config.questionCount, 15);
    expect(config.types, allQuizQuestionTypes);
    expect(config.subtitleOffsetMs, 350);

    // Navigation landed on the quiz screen.
    expect(find.text('What does the word「映画」mean?'), findsOneWidget);
  });

  testWidgets('shows generation progress and navigates to the quiz', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final database = AppDatabase.memory();
    addTearDown(database.close);
    await tester.runAsync(() => _seed(database));
    final service = _FakeQuizService();
    final completer = Completer<Quiz>();
    service.generateHandler = (config, onProgress) {
      onProgress?.call(
        const QuizProgress(stage: QuizGenerationStage.preparing),
      );
      return completer.future;
    };

    await tester.pumpWidget(_app(database, service));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('quiz-generate')));
    await tester.pump();
    await tester.pump();

    expect(find.text('Preparing your quiz…'), findsOneWidget);
    expect(find.text('Loading the episode and subtitles…'), findsOneWidget);

    service.emitProgress(
      const QuizProgress(
        stage: QuizGenerationStage.clips,
        current: 2,
        total: 4,
        clipFraction: 0.5,
      ),
    );
    await tester.pump();
    expect(find.text('Cutting clip 2 of 4…'), findsOneWidget);
    final progressBar = tester.widget<LinearProgressIndicator>(
      find.descendant(
        of: find.byKey(const ValueKey('quiz-generating-card')),
        matching: find.byType(LinearProgressIndicator),
      ),
    );
    expect(progressBar.value, closeTo(0.375, 0.001));

    completer.complete(_buildQuiz());
    await tester.pumpAndSettle();
    expect(find.text('What does the word「映画」mean?'), findsOneWidget);
  });

  testWidgets('maps generation errors and supports retry', (tester) async {
    tester.view.physicalSize = const Size(1400, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final database = AppDatabase.memory();
    addTearDown(database.close);
    await tester.runAsync(() => _seed(database));
    final service = _FakeQuizService();
    service.generateHandler = (config, onProgress) async {
      if (service.generateCalls.length == 1) {
        throw const QuizException(QuizErrorCode.noSubtitles);
      }
      return _buildQuiz();
    };

    await tester.pumpWidget(_app(database, service));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('quiz-generate')));
    await tester.pumpAndSettle();

    expect(find.text('Could not generate the quiz'), findsOneWidget);
    expect(
      find.text(
        'This episode has no Japanese subtitles. Add subtitles before generating a quiz.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('quiz-generation-retry')));
    await tester.pumpAndSettle();

    expect(service.generateCalls, hasLength(2));
    expect(find.text('What is the word「映画」mean?'), findsNothing);
    expect(find.text('What does the word「映画」mean?'), findsOneWidget);
  });

  testWidgets('mini preview shows subtitles with the chosen offset', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final database = AppDatabase.memory();
    addTearDown(database.close);
    final tempDir = Directory.systemTemp.createTempSync(
      'andillo-quiz-preview-',
    );
    addTearDown(() {
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    });
    final video = File('${tempDir.path}/episode.mp4')
      ..writeAsStringSync('fake video');
    await tester.runAsync(() async {
      await _seed(database);
      final library = LibraryRepository(database);
      final episode = await library.getEpisode('ep-1');
      await library.upsertEpisode(episode!.copyWith(videoPath: video.path));
      await library.upsertTrack(
        SubtitleTrack(
          id: 'track-1',
          episodeId: 'ep-1',
          format: SubtitleFormat.srt,
          path: '/tmp/sub.srt',
          isPrimary: true,
          createdAt: DateTime(2026, 12, 10),
        ),
      );
      await library.replaceLines('track-1', const [
        SubtitleLine(
          index: 0,
          startMs: 2000,
          endMs: 3000,
          text: '映画を見た',
          rawText: '映画を見た',
        ),
      ]);
    });
    final playback = _FakePreviewPlayback();
    addTearDown(playback.dispose);
    final service = _FakeQuizService();

    await tester.pumpWidget(
      _app(
        database,
        service,
        previewPlayback: playback,
        audioProbe: (_) async => const [],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('quiz-preview-player')), findsOneWidget);
    expect(playback.opened, [video.path]);
    playback
      ..emitDuration(const Duration(seconds: 10))
      ..emitPosition(const Duration(milliseconds: 1200));
    await tester.pump();

    expect(find.text('No subtitle at this position'), findsOneWidget);
    expect(find.byKey(const ValueKey('quiz-preview-subtitle')), findsNothing);

    await tester.enterText(
      find.byKey(const ValueKey('quiz-subtitle-offset')),
      '1000',
    );
    await tester.pump();

    expect(find.byKey(const ValueKey('quiz-preview-subtitle')), findsOneWidget);
    expect(find.text('映画を見た'), findsOneWidget);
    expect(find.text('Offset: 1000 ms'), findsOneWidget);
  });

  testWidgets('defaults to Japanese audio and primary subtitle track', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final database = AppDatabase.memory();
    addTearDown(database.close);
    final tempDir = Directory.systemTemp.createTempSync('andillo-quiz-tracks-');
    addTearDown(() {
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    });
    final video = File('${tempDir.path}/episode.mp4')
      ..writeAsStringSync('fake video');
    await tester.runAsync(() async {
      await _seed(database);
      final library = LibraryRepository(database);
      final episode = await library.getEpisode('ep-1');
      await library.upsertEpisode(episode!.copyWith(videoPath: video.path));
      await library.upsertTrack(
        SubtitleTrack(
          id: 'track-1',
          episodeId: 'ep-1',
          format: SubtitleFormat.srt,
          path: '/tmp/ja.srt',
          isPrimary: true,
          createdAt: DateTime(2026, 12, 10),
        ),
      );
      await library.replaceLines('track-1', const [
        SubtitleLine(
          index: 0,
          startMs: 1000,
          endMs: 2000,
          text: '映画を見た',
          rawText: '映画を見た',
        ),
      ]);
      await library.upsertTrack(
        SubtitleTrack(
          id: 'track-2',
          episodeId: 'ep-1',
          format: SubtitleFormat.srt,
          path: '/tmp/ja2.srt',
          createdAt: DateTime(2026, 12, 10, 0, 1),
        ),
      );
      await library.replaceLines('track-2', const [
        SubtitleLine(
          index: 0,
          startMs: 1000,
          endMs: 2000,
          text: '映画を見た',
          rawText: '映画を見た',
        ),
      ]);
    });
    final service = _FakeQuizService();
    final playback = _FakePreviewPlayback();
    addTearDown(playback.dispose);
    await tester.pumpWidget(
      _app(
        database,
        service,
        previewPlayback: playback,
        audioProbe: (_) async => const [
          MediaStreamInfo(
            index: 1,
            type: 'audio',
            codec: 'aac',
            language: 'eng',
            isDefault: true,
          ),
          MediaStreamInfo(
            index: 2,
            type: 'audio',
            codec: 'aac',
            language: 'jpn',
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('quiz-audio-track')), findsOneWidget);
    expect(find.byKey(const ValueKey('quiz-subtitle-track')), findsOneWidget);
    expect(find.textContaining('JPN'), findsWidgets);
    expect(playback.selectedAudioTracks, contains(1));

    await tester.tap(find.byKey(const ValueKey('quiz-audio-track')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ENG · aac · default').last);
    await tester.pumpAndSettle();
    expect(playback.selectedAudioTracks.last, 0);

    await tester.tap(find.byKey(const ValueKey('quiz-subtitle-track')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('JA · ja2.srt').last);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('quiz-generate')));
    await tester.pumpAndSettle();

    expect(service.generateCalls, hasLength(1));
    final config = service.generateCalls.single;
    expect(config.audioTrackIndex, 0);
    expect(config.subtitleTrackId, 'track-2');
  });

  testWidgets('history card replay, results and delete flows', (tester) async {
    tester.view.physicalSize = const Size(1400, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final database = AppDatabase.memory();
    addTearDown(database.close);
    await tester.runAsync(() => _seed(database));
    final quiz = _buildQuiz();
    final attempt = QuizAttempt(
      id: 'attempt-1',
      quizId: quiz.id,
      startedAt: DateTime(2026, 12, 10, 14, 40),
      completedAt: DateTime(2026, 12, 10, 14, 42),
      elapsedMs: 125000,
      answers: const [
        QuizAnswer(questionId: 'q1', response: 'movie', correct: true),
      ],
    );
    final service = _FakeQuizService();
    service.historyByEpisode['ep-1'] = [
      QuizHistoryEntry(quiz: quiz, attempts: [attempt]),
    ];

    await tester.pumpWidget(_app(database, service));
    await tester.pumpAndSettle();

    expect(find.text('Saved quizzes'), findsOneWidget);
    expect(find.text('1 question'), findsOneWidget);
    expect(find.text('1 attempt'), findsOneWidget);
    expect(find.text('Last score: 1 / 1'), findsOneWidget);
    expect(find.text('Best score: 100%'), findsOneWidget);

    await tester.tap(find.byKey(ValueKey('quiz-history-results-${quiz.id}')));
    await tester.pumpAndSettle();
    expect(find.text('Quiz results'), findsOneWidget);
    expect(find.text('1 / 1 · 100%'), findsOneWidget);
    expect(find.text('Time: 2:05'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(ValueKey('quiz-history-preview-${quiz.id}')));
    await tester.pumpAndSettle();
    expect(find.text('Questions and clips'), findsWidgets);
    expect(find.byKey(const ValueKey('quiz-preview-q1')), findsOneWidget);
    expect(find.text('What does the word「映画」mean?'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(ValueKey('quiz-history-replay-${quiz.id}')));
    await tester.pumpAndSettle();
    expect(find.text('What does the word「映画」mean?'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(service.historyCalls, greaterThanOrEqualTo(2));

    await tester.tap(find.byKey(ValueKey('quiz-history-delete-${quiz.id}')));
    await tester.pumpAndSettle();
    expect(
      find.text('Delete this quiz together with its clips and saved results?'),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('quiz-history-delete-confirm')));
    await tester.pumpAndSettle();

    expect(service.deleteCalls, 1);
    expect(find.text('No saved quizzes for this episode yet.'), findsOneWidget);
  });
}
