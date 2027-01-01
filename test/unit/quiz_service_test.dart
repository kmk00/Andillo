import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/dictionary/models.dart';
import 'package:andillo/core/subtitles/models.dart';
import 'package:andillo/features/jlpt/data/jlpt_repository.dart';
import 'package:andillo/features/jlpt/data/jlpt_vocabulary.dart';
import 'package:andillo/features/jlpt/domain/jlpt_models.dart';
import 'package:andillo/features/library/data/library_repository.dart';
import 'package:andillo/features/library/domain/library_models.dart';
import 'package:andillo/features/quiz/data/quiz_clip_service.dart';
import 'package:andillo/features/quiz/data/quiz_generator.dart';
import 'package:andillo/features/quiz/data/quiz_repository.dart';
import 'package:andillo/features/quiz/data/quiz_service.dart';
import 'package:andillo/features/quiz/data/quiz_translation_service.dart';
import 'package:andillo/features/quiz/domain/quiz_models.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

final _words = <String, ({String reading, String definition})>{
  '映画': (reading: 'えいが', definition: 'movie'),
  '見る': (reading: 'みる', definition: 'to see'),
  '友達': (reading: 'ともだち', definition: 'friend'),
};

class _FakeTranslator implements QuizLineTranslator {
  int calls = 0;
  Map<String, String>? lastLines;
  String? lastLocale;

  @override
  Future<Map<String, String>> translateLines({
    required Map<String, String> lines,
    required String locale,
  }) async {
    calls++;
    lastLines = Map.of(lines);
    lastLocale = locale;
    return {for (final entry in lines.entries) entry.key: 'EN: ${entry.value}'};
  }
}

class _FakeClipService implements QuizClipService {
  _FakeClipService(this.root);

  final Directory root;
  int failOnCall = 0;
  int calls = 0;
  final List<String> deletedQuizIds = [];
  final List<
    ({
      String quizId,
      String questionId,
      String sourcePath,
      int startMs,
      int endMs,
      int audioTrack,
    })
  >
  extracted = [];

  @override
  Future<String> extract({
    required String quizId,
    required String questionId,
    required String sourcePath,
    required int startMs,
    required int endMs,
    int audioTrack = 0,
    void Function(double progress)? onProgress,
    bool Function()? isCancelled,
  }) async {
    calls++;
    if (failOnCall > 0 && calls == failOnCall) {
      throw const QuizException(QuizErrorCode.clipFailed, 'fake clip failure');
    }
    onProgress?.call(0.5);
    final directory = Directory(p.join(root.path, quizId));
    await directory.create(recursive: true);
    final file = File(p.join(directory.path, '$questionId.mp4'));
    await file.writeAsBytes(const [1, 2, 3]);
    extracted.add((
      quizId: quizId,
      questionId: questionId,
      sourcePath: sourcePath,
      startMs: startMs,
      endMs: endMs,
      audioTrack: audioTrack,
    ));
    return file.path;
  }

  @override
  Future<void> deleteClips(String quizId) async {
    deletedQuizIds.add(quizId);
    final directory = Directory(p.join(root.path, quizId));
    if (directory.existsSync()) {
      await directory.delete(recursive: true);
    }
  }
}

void main() {
  late AppDatabase database;
  late LibraryRepository library;
  late QuizRepository repository;
  late JlptRepository jlpt;
  late JlptVocabulary vocabulary;
  late Directory temp;
  late Directory clipRoot;
  late File video;
  late _FakeClipService clips;
  late _FakeTranslator translator;
  late QuizGenerator generator;
  late DefaultQuizService service;
  final now = DateTime(2026, 12, 10, 12);

  const config = QuizConfig(
    levels: {JlptLevel.n5},
    questionCount: 2,
    types: {QuizQuestionType.freeMeaning},
  );

  setUp(() async {
    database = AppDatabase.memory();
    library = LibraryRepository(database);
    repository = QuizRepository(database);
    jlpt = JlptRepository(database);
    vocabulary = JlptVocabulary.fromJsonString(
      jsonEncode({
        'entries': [
          for (final entry in _words.entries)
            {
              'expression': entry.key,
              'reading': entry.value.reading,
              'level': 1,
            },
        ],
      }),
    );
    temp = await Directory.systemTemp.createTemp('andillo-quiz-service-test-');
    clipRoot = Directory(p.join(temp.path, 'clips'));
    video = File(p.join(temp.path, 'episode.mp4'));
    await video.writeAsBytes(const [1, 2, 3, 4]);
    await _seedLibrary(library, video.path, now);
    await _seedDictionary(database);
    clips = _FakeClipService(clipRoot);
    translator = _FakeTranslator();
    generator = QuizGenerator(
      annotate: _fakeAnnotator(),
      hasDictionary: true,
      vocabulary: vocabulary,
      jlptRepository: jlpt,
      repository: repository,
      random: Random(7),
    );
    service = DefaultQuizService(
      library: library,
      repository: repository,
      generator: generator,
      clips: clips,
      translator: translator,
      clock: () => DateTime(2026, 12, 11, 9, 30),
    );
  });

  tearDown(() async {
    await database.close();
    if (temp.existsSync()) {
      await temp.delete(recursive: true);
    }
  });

  test('generates, saves and extracts clips with progress updates', () async {
    final progress = <QuizProgress>[];
    final quiz = await service.generateQuiz(
      config,
      episodeId: 'ep-1',
      onProgress: progress.add,
    );

    expect(quiz.id, isNotEmpty);
    expect(quiz.showId, 'show-1');
    expect(quiz.episodeId, 'ep-1');
    expect(quiz.createdAt, DateTime(2026, 12, 11, 9, 30));
    expect(quiz.sourceTrackId, 'ja-track');
    expect(quiz.config.levels, {JlptLevel.n5});
    expect(quiz.questions, hasLength(2));
    expect(clips.extracted, hasLength(2));

    for (final question in quiz.questions) {
      expect(question.clipPath, contains(quiz.id));
      expect(question.clipPath, endsWith('${question.id}.mp4'));
      expect(File(question.clipPath).existsSync(), isTrue);
      expect(question.sourceTranslation, isNotNull);
      expect(question.acceptedKeywords, isNotEmpty);
    }

    final stored = await repository.getQuiz(quiz.id);
    expect(stored, isNotNull);
    expect(stored!.questions, hasLength(2));
    expect(
      stored.questions.map((question) => question.clipPath),
      quiz.questions.map((question) => question.clipPath),
    );
    final history = await service.history('ep-1');
    expect(history, hasLength(1));
    expect(history.single.quiz.id, quiz.id);

    expect(progress.first.stage, QuizGenerationStage.preparing);
    expect(progress[1].stage, QuizGenerationStage.analyzing);
    expect(progress.last.stage, QuizGenerationStage.saving);
    expect(
      progress.map((item) => item.stage).toSet(),
      QuizGenerationStage.values.toSet(),
    );
    final clipProgress = progress
        .where((item) => item.stage == QuizGenerationStage.clips)
        .toList();
    expect(clipProgress.map((item) => item.current).toSet(), {1, 2});
    expect(clipProgress.every((item) => item.total == 2), isTrue);
    expect(clipProgress.map((item) => item.clipFraction), contains(0.5));
    expect(progress.last.stage, QuizGenerationStage.saving);
  });

  test(
    'translates utterances with AI when no translation track exists',
    () async {
      await library.deleteTrack('en-track');
      final quiz = await service.generateQuiz(config, episodeId: 'ep-1');

      expect(translator.calls, 1);
      expect(translator.lastLocale, 'en');
      expect(translator.lastLines, hasLength(2));
      expect(quiz.questions, hasLength(2));
      for (final question in quiz.questions) {
        expect(question.sourceTranslation, startsWith('EN: '));
        expect(question.correctAnswer, question.sourceTranslation);
        expect(question.acceptedKeywords, isNotEmpty);
      }
    },
  );

  test('applies the configured subtitle offset to generated clips', () async {
    final quiz = await service.generateQuiz(
      config.copyWith(subtitleOffsetMs: 500),
      episodeId: 'ep-1',
    );
    expect(quiz.config.subtitleOffsetMs, 500);
    expect(
      clips.extracted.any((clip) => clip.startMs == 3600 && clip.endMs == 6450),
      isTrue,
    );
  });

  test('uses the selected subtitle and audio tracks', () async {
    await library.upsertTrack(
      SubtitleTrack(
        id: 'ja-track-2',
        episodeId: 'ep-1',
        format: SubtitleFormat.srt,
        path: '/tmp/ja2.srt',
        createdAt: now.add(const Duration(seconds: 2)),
      ),
    );
    await library.replaceLines('ja-track-2', [
      const SubtitleLine(
        index: 0,
        startMs: 1000,
        endMs: 2500,
        text: '映画',
        rawText: '映画',
      ),
    ]);
    final quiz = await service.generateQuiz(
      config.copyWith(subtitleTrackId: 'ja-track-2', audioTrackIndex: 1),
      episodeId: 'ep-1',
    );
    expect(quiz.sourceTrackId, 'ja-track-2');
    expect(quiz.config.subtitleTrackId, 'ja-track-2');
    expect(quiz.config.audioTrackIndex, 1);
    expect(quiz.questions.single.sourceText, '映画');
    expect(clips.extracted, hasLength(1));
    expect(clips.extracted.single.audioTrack, 1);
  });

  test('saves attempts and deletes quiz with its clips', () async {
    final quiz = await service.generateQuiz(config, episodeId: 'ep-1');
    final startedAt = DateTime(2026, 12, 11, 10);
    final completedAt = DateTime(2026, 12, 11, 10, 1);
    final attempt = await service.saveAttempt(
      quiz: quiz,
      answers: [
        for (final question in quiz.questions)
          QuizAnswer(
            questionId: question.id,
            response: question.correctAnswer,
            correct: true,
          ),
      ],
      startedAt: startedAt,
      completedAt: completedAt,
      elapsedMs: 60000,
    );
    expect(attempt.quizId, quiz.id);
    expect(attempt.score, 2);
    expect(attempt.total, 2);
    expect(attempt.elapsedMs, 60000);

    final history = await service.history('ep-1');
    expect(history.single.attempts, hasLength(1));
    expect(history.single.attempts.single.id, attempt.id);

    final quizDirectory = Directory(p.join(clipRoot.path, quiz.id));
    expect(quizDirectory.existsSync(), isTrue);
    await service.deleteQuiz(quiz);
    expect(await service.history('ep-1'), isEmpty);
    expect(await repository.getQuiz(quiz.id), isNull);
    expect(clips.deletedQuizIds, contains(quiz.id));
    expect(quizDirectory.existsSync(), isFalse);
  });

  test('cleans up extracted clips when a clip fails', () async {
    clips.failOnCall = 2;
    await expectLater(
      service.generateQuiz(config, episodeId: 'ep-1'),
      throwsA(
        isA<QuizException>().having(
          (error) => error.code,
          'code',
          QuizErrorCode.clipFailed,
        ),
      ),
    );
    expect(clips.deletedQuizIds, hasLength(1));
    final quizId = clips.deletedQuizIds.single;
    expect(Directory(p.join(clipRoot.path, quizId)).existsSync(), isFalse);
    expect(await service.history('ep-1'), isEmpty);
  });

  test('reports episodeNotFound for missing episodes', () async {
    await expectLater(
      service.generateQuiz(config, episodeId: 'missing'),
      throwsA(
        isA<QuizException>().having(
          (error) => error.code,
          'code',
          QuizErrorCode.episodeNotFound,
        ),
      ),
    );
  });

  test('can infer the episode when exactly one exists', () async {
    final quiz = await service.generateQuiz(config);
    expect(quiz.episodeId, 'ep-1');
  });

  test('reports missingVideo when the episode file is gone', () async {
    await library.upsertEpisode(
      Episode(
        id: 'ep-missing-video',
        showId: 'show-1',
        number: 2,
        videoPath: p.join(temp.path, 'missing.mp4'),
        addedAt: now,
        updatedAt: now,
      ),
    );
    await expectLater(
      service.generateQuiz(config, episodeId: 'ep-missing-video'),
      throwsA(
        isA<QuizException>().having(
          (error) => error.code,
          'code',
          QuizErrorCode.missingVideo,
        ),
      ),
    );
  });

  test('reports noSubtitles when no usable primary subtitles exist', () async {
    await library.upsertEpisode(
      Episode(
        id: 'ep-no-subs',
        showId: 'show-1',
        number: 3,
        videoPath: video.path,
        addedAt: now,
        updatedAt: now,
      ),
    );
    await library.upsertTrack(
      SubtitleTrack(
        id: 'empty-track',
        episodeId: 'ep-no-subs',
        format: SubtitleFormat.srt,
        path: p.join(temp.path, 'missing.srt'),
        isPrimary: true,
        createdAt: now,
      ),
    );
    await expectLater(
      service.generateQuiz(config, episodeId: 'ep-no-subs'),
      throwsA(
        isA<QuizException>().having(
          (error) => error.code,
          'code',
          QuizErrorCode.noSubtitles,
        ),
      ),
    );
  });

  test(
    'preserves generator QuizException codes such as invalidConfig',
    () async {
      await expectLater(
        service.generateQuiz(
          const QuizConfig(levels: {}, types: {QuizQuestionType.freeMeaning}),
          episodeId: 'ep-1',
        ),
        throwsA(
          isA<QuizException>().having(
            (error) => error.code,
            'code',
            QuizErrorCode.invalidConfig,
          ),
        ),
      );
    },
  );
}

Future<void> _seedLibrary(
  LibraryRepository library,
  String videoPath,
  DateTime now,
) async {
  await library.upsertShow(
    Show(id: 'show-1', title: 'Frieren', createdAt: now, updatedAt: now),
  );
  await library.upsertEpisode(
    Episode(
      id: 'ep-1',
      showId: 'show-1',
      number: 1,
      videoPath: videoPath,
      duration: const Duration(seconds: 30),
      addedAt: now,
      updatedAt: now,
    ),
  );
  await library.upsertTrack(
    SubtitleTrack(
      id: 'ja-track',
      episodeId: 'ep-1',
      format: SubtitleFormat.srt,
      path: '/tmp/ja.srt',
      isPrimary: true,
      createdAt: now,
    ),
  );
  await library.replaceLines('ja-track', [
    const SubtitleLine(
      index: 0,
      startMs: 1000,
      endMs: 2500,
      text: '映画',
      rawText: '映画',
    ),
    const SubtitleLine(
      index: 1,
      startMs: 5000,
      endMs: 6500,
      text: '見る',
      rawText: '見る',
    ),
  ]);
  await library.upsertTrack(
    SubtitleTrack(
      id: 'en-track',
      episodeId: 'ep-1',
      format: SubtitleFormat.srt,
      path: '/tmp/en.srt',
      language: 'en',
      createdAt: now.add(const Duration(seconds: 1)),
    ),
  );
  await library.replaceLines('en-track', [
    const SubtitleLine(
      index: 0,
      startMs: 1000,
      endMs: 2500,
      text: 'A movie.',
      rawText: 'A movie.',
    ),
    const SubtitleLine(
      index: 1,
      startMs: 5000,
      endMs: 6500,
      text: 'To see.',
      rawText: 'To see.',
    ),
  ]);
}

Future<void> _seedDictionary(AppDatabase database) async {
  await database
      .into(database.dictionarySources)
      .insert(
        DictionarySourcesCompanion.insert(
          id: 'dict-1',
          name: 'Test dictionary',
          formatVersion: 3,
          priority: const Value(1),
          enabled: const Value(true),
          importedAt: DateTime(2026, 12, 10).millisecondsSinceEpoch,
        ),
      );
  await database.batch((batch) {
    batch.insertAll(database.dictTerms, [
      for (final entry in _words.entries)
        DictTermsCompanion.insert(
          sourceId: 'dict-1',
          expression: entry.key,
          reading: Value(entry.value.reading),
          definitionTags: const Value('jlpt-n5'),
          termTags: const Value('jlpt-n5'),
          glossaryJson: jsonEncode([entry.value.definition]),
        ),
    ]);
  });
}

QuizLineAnnotator _fakeAnnotator() {
  return (String text) async {
    final tokens = <AnnotatedToken>[];
    for (final match in RegExp(r'\S+').allMatches(text)) {
      final surface = match.group(0)!;
      final word = _words[surface];
      if (word == null) {
        tokens.add(
          AnnotatedToken(text: surface, start: match.start, end: match.end),
        );
        continue;
      }
      final entry = DictionaryEntry(
        sourceId: 'dict-1',
        sourceName: 'Test dictionary',
        expression: surface,
        reading: word.reading,
        definitions: [GlossaryText(word.definition)],
      );
      tokens.add(
        AnnotatedToken(
          text: surface,
          start: match.start,
          end: match.end,
          match: DictionaryMatch(
            surface: surface,
            matchedForm: surface,
            start: match.start,
            end: match.end,
            entries: [entry],
            reasons: const [],
            isKnown: false,
            reading: word.reading,
          ),
        ),
      );
    }
    return AnnotatedLine(text: text, tokens: tokens);
  };
}
