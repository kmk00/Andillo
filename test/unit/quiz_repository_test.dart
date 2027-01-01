import 'dart:convert';

import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/features/jlpt/domain/jlpt_models.dart';
import 'package:andillo/features/library/data/library_repository.dart';
import 'package:andillo/features/library/domain/library_models.dart';
import 'package:andillo/features/quiz/data/quiz_repository.dart';
import 'package:andillo/features/quiz/domain/quiz_models.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase database;
  late LibraryRepository library;
  late QuizRepository quizzes;
  final now = DateTime(2026, 12, 12, 10);

  setUp(() async {
    database = AppDatabase.memory();
    library = LibraryRepository(database);
    quizzes = QuizRepository(database);
    await library.upsertShow(
      Show(id: 'show-1', title: 'Frieren', createdAt: now, updatedAt: now),
    );
    await library.upsertEpisode(
      Episode(
        id: 'ep-1',
        showId: 'show-1',
        number: 1,
        videoPath: '/tmp/ep1.mkv',
        addedAt: now,
        updatedAt: now,
      ),
    );
    await library.upsertEpisode(
      Episode(
        id: 'ep-2',
        showId: 'show-1',
        number: 2,
        videoPath: '/tmp/ep2.mkv',
        addedAt: now,
        updatedAt: now,
      ),
    );
  });

  tearDown(() async {
    await database.close();
  });

  QuizQuestion makeQuestion(QuizQuestionType type, int index) {
    return QuizQuestion(
      id: 'q-$index-${type.name}',
      index: index,
      type: type,
      clipPath: '/tmp/clip-$index.mp4',
      startMs: index * 1000,
      endMs: index * 1000 + 800,
      sourceText: '猫が好き。$index',
      correctAnswer: type.isTrueFalse
          ? 'true'
          : type.isChoice
          ? 'choice-$index'
          : 'answer-$index',
      displayText: 'display-$index',
      targetWord: '猫',
      targetReading: 'ねこ',
      targetKanji: '猫',
      choices: [
        'choice-$index',
        for (var choice = 1; choice < 4; choice++) 'choice-$index-$choice',
      ],
      correctIndex: type.isChoice ? 0 : null,
      correctBool: type.isTrueFalse ? true : null,
      sourceTranslation: 'The cat is liked. $index',
      explanation: 'explanation-$index',
      acceptedKeywords: ['cat', 'neko', '$index'],
    );
  }

  Quiz makeQuiz({
    String id = 'quiz-1',
    String episodeId = 'ep-1',
    DateTime? createdAt,
    QuizConfig? config,
    List<QuizQuestion>? questions,
    String? sourceTrackId = 'track-1',
  }) {
    return Quiz(
      id: id,
      showId: 'show-1',
      episodeId: episodeId,
      createdAt: createdAt ?? now,
      config:
          config ??
          const QuizConfig(
            levels: {JlptLevel.n5, JlptLevel.n3},
            questionCount: 8,
          ),
      questions:
          questions ??
          [
            for (final type in QuizQuestionType.values)
              makeQuestion(type, type.index),
          ],
      sourceTrackId: sourceTrackId,
    );
  }

  Future<void> seedDictionary() async {
    await database
        .into(database.dictionarySources)
        .insert(
          DictionarySourcesCompanion.insert(
            id: 'src-1',
            name: 'Enabled A',
            formatVersion: 3,
            priority: const Value(1),
            enabled: const Value(true),
            importedAt: now.millisecondsSinceEpoch,
          ),
        );
    await database
        .into(database.dictionarySources)
        .insert(
          DictionarySourcesCompanion.insert(
            id: 'src-2',
            name: 'Enabled B',
            formatVersion: 3,
            priority: const Value(2),
            enabled: const Value(true),
            importedAt: now.millisecondsSinceEpoch,
          ),
        );
    await database
        .into(database.dictionarySources)
        .insert(
          DictionarySourcesCompanion.insert(
            id: 'src-3',
            name: 'Disabled',
            formatVersion: 3,
            priority: const Value(0),
            enabled: const Value(false),
            importedAt: now.millisecondsSinceEpoch,
          ),
        );
    await database.batch((batch) {
      batch.insertAll(database.dictKanji, [
        DictKanjiCompanion.insert(
          sourceId: 'src-1',
          character: '漢',
          onyomiJson: Value(jsonEncode(['カン'])),
          kunyomiJson: Value(jsonEncode(['かん'])),
          meaningsJson: Value(jsonEncode(['kanji', 'China'])),
        ),
        DictKanjiCompanion.insert(
          sourceId: 'src-1',
          character: '水',
          kunyomiJson: Value(jsonEncode(['みず'])),
        ),
        DictKanjiCompanion.insert(
          sourceId: 'src-2',
          character: '漢',
          onyomiJson: Value(jsonEncode(['カン'])),
          kunyomiJson: Value(jsonEncode(['から'])),
          meaningsJson: Value(jsonEncode(['kang'])),
        ),
        DictKanjiCompanion.insert(
          sourceId: 'src-2',
          character: '水',
          onyomiJson: Value(jsonEncode(['スイ'])),
          kunyomiJson: Value(jsonEncode(['みず'])),
          meaningsJson: Value(jsonEncode(['water'])),
        ),
        DictKanjiCompanion.insert(
          sourceId: 'src-3',
          character: '字',
          meaningsJson: Value(jsonEncode(['character'])),
        ),
        DictKanjiCompanion.insert(
          sourceId: 'src-3',
          character: '漢',
          meaningsJson: Value(jsonEncode(['disabled meaning'])),
        ),
      ]);
    });
  }

  test('round-trips a quiz with all question types and config', () async {
    const config = QuizConfig(
      levels: {JlptLevel.n5, JlptLevel.n3},
      questionCount: 8,
      subtitleOffsetMs: 350,
      audioTrackIndex: 2,
      subtitleTrackId: 'track-1',
      types: {
        QuizQuestionType.multipleChoice,
        QuizQuestionType.translation,
        QuizQuestionType.kanjiMeaning,
        QuizQuestionType.trueFalse,
      },
    );
    final quiz = makeQuiz(
      config: config,
      questions: [
        for (final type in QuizQuestionType.values)
          makeQuestion(type, type.index),
      ],
    );

    await quizzes.saveQuiz(quiz);
    final stored = await quizzes.getQuiz(quiz.id);

    expect(stored, isNotNull);
    expect(stored!.id, quiz.id);
    expect(stored.showId, 'show-1');
    expect(stored.episodeId, 'ep-1');
    expect(stored.createdAt, quiz.createdAt);
    expect(stored.sourceTrackId, 'track-1');
    expect(stored.config.levels, config.levels);
    expect(stored.config.types, config.types);
    expect(stored.config.questionCount, 8);
    expect(stored.config.subtitleOffsetMs, 350);
    expect(stored.config.audioTrackIndex, 2);
    expect(stored.config.subtitleTrackId, 'track-1');
    expect(stored.questions, hasLength(QuizQuestionType.values.length));
    for (var i = 0; i < quiz.questions.length; i++) {
      expect(stored.questions[i].toJson(), quiz.questions[i].toJson());
    }
    expect(await quizzes.getQuiz('missing'), isNull);
  });

  test('saving the same quiz id updates the existing row', () async {
    await quizzes.saveQuiz(makeQuiz(sourceTrackId: 'track-old'));
    await quizzes.saveQuiz(
      makeQuiz(
        createdAt: now.add(const Duration(minutes: 5)),
        config: const QuizConfig(
          levels: {JlptLevel.n1},
          questionCount: 2,
          types: {QuizQuestionType.clozeChoice},
        ),
        questions: [makeQuestion(QuizQuestionType.clozeChoice, 0)],
        sourceTrackId: null,
      ),
    );

    final stored = await quizzes.getQuiz('quiz-1');
    expect(stored, isNotNull);
    expect(stored!.config.levels, {JlptLevel.n1});
    expect(stored.config.types, {QuizQuestionType.clozeChoice});
    expect(stored.config.questionCount, 2);
    expect(stored.questions, hasLength(1));
    expect(stored.sourceTrackId, isNull);
  });

  test('falls back to defaults when stored JSON is malformed', () async {
    await quizzes.saveQuiz(makeQuiz());
    await database.customStatement(
      '''
UPDATE quizzes
SET levels_json = 'not-json',
    types_json = '{"bad": true}',
    questions_json = '{broken'
WHERE id = ?
''',
      ['quiz-1'],
    );

    final stored = await quizzes.getQuiz('quiz-1');
    expect(stored, isNotNull);
    expect(stored!.questions, isEmpty);
    expect(stored.config.levels, {JlptLevel.n5, JlptLevel.n4});
    expect(stored.config.types, allQuizQuestionTypes);
  });

  test(
    'lists quizzes for an episode newest first with ordered attempts',
    () async {
      final oldQuiz = makeQuiz(id: 'quiz-old', createdAt: DateTime(2026));
      final newQuiz = makeQuiz(id: 'quiz-new', createdAt: DateTime(2026, 1, 2));
      final otherQuiz = makeQuiz(
        id: 'quiz-other',
        episodeId: 'ep-2',
        createdAt: DateTime(2026, 1, 3),
      );
      await quizzes.saveQuiz(oldQuiz);
      await quizzes.saveQuiz(newQuiz);
      await quizzes.saveQuiz(otherQuiz);

      final first = await quizzes.saveAttempt(
        quizId: oldQuiz.id,
        answers: const [
          QuizAnswer(questionId: 'q0', response: 'a', correct: true),
          QuizAnswer(questionId: 'q1', response: 'b', correct: false),
        ],
        startedAt: DateTime(2026, 1, 5, 10),
        completedAt: DateTime(2026, 1, 5, 10, 1),
        elapsedMs: 1000,
      );
      final best = await quizzes.saveAttempt(
        quizId: oldQuiz.id,
        answers: const [
          QuizAnswer(questionId: 'q0', response: 'a', correct: true),
          QuizAnswer(questionId: 'q1', response: 'b', correct: true),
          QuizAnswer(questionId: 'q2', response: 'c', correct: false),
        ],
        startedAt: DateTime(2026, 1, 7, 10),
        completedAt: DateTime(2026, 1, 7, 10, 1),
        elapsedMs: 2000,
      );
      final latest = await quizzes.saveAttempt(
        quizId: oldQuiz.id,
        answers: const [
          QuizAnswer(questionId: 'q0', response: 'a', correct: false),
        ],
        startedAt: DateTime(2026, 1, 8, 10),
        completedAt: DateTime(2026, 1, 8, 10, 1),
        elapsedMs: 3000,
      );

      final entries = await quizzes.listForEpisode('ep-1');
      expect(entries.map((entry) => entry.quiz.id), ['quiz-new', 'quiz-old']);
      expect(entries.first.attempts, isEmpty);
      expect(entries.first.latestAttempt, isNull);
      expect(entries.first.bestPercent, isNull);

      final history = entries.last;
      expect(history.attempts.map((attempt) => attempt.id), [
        latest.id,
        best.id,
        first.id,
      ]);
      expect(history.latestAttempt!.id, latest.id);
      expect(history.latestAttempt!.percent, 0);
      expect(history.bestPercent, 67);
      expect(history.attempts.last.total, 2);
    },
  );

  test(
    'saveAttempt computes score and persists answers ordered newest first',
    () async {
      await quizzes.saveQuiz(makeQuiz());
      const answers = [
        QuizAnswer(
          questionId: 'q0',
          response: 'ねこ',
          correct: true,
          selfGraded: true,
        ),
        QuizAnswer(questionId: 'q1', response: 'いぬ', correct: false),
        QuizAnswer(questionId: 'q2', response: 'choice-2', correct: true),
      ];

      final saved = await quizzes.saveAttempt(
        quizId: 'quiz-1',
        answers: answers,
        startedAt: DateTime(2026, 2, 1, 12),
        completedAt: DateTime(2026, 2, 1, 12, 1),
        elapsedMs: 4321,
      );
      expect(saved.id, isNotEmpty);
      expect(saved.quizId, 'quiz-1');
      expect(saved.score, 2);
      expect(saved.total, 3);
      expect(saved.percent, 67);
      expect(saved.elapsedMs, 4321);

      final middle = await quizzes.saveAttempt(
        quizId: 'quiz-1',
        answers: const [
          QuizAnswer(questionId: 'q0', response: 'a', correct: true),
        ],
        startedAt: DateTime(2026, 2, 3, 12),
        completedAt: DateTime(2026, 2, 3, 12, 1),
        elapsedMs: 100,
      );
      final newest = await quizzes.saveAttempt(
        quizId: 'quiz-1',
        answers: const [],
        startedAt: DateTime(2026, 2, 4, 12),
        completedAt: DateTime(2026, 2, 4, 12, 1),
        elapsedMs: 50,
      );
      final older = await quizzes.saveAttempt(
        quizId: 'quiz-1',
        answers: const [],
        startedAt: DateTime(2026, 1, 31, 12),
        completedAt: DateTime(2026, 1, 31, 12, 1),
        elapsedMs: 50,
      );

      final attempts = await quizzes.getAttempts('quiz-1');
      expect(attempts.map((attempt) => attempt.id), [
        newest.id,
        middle.id,
        saved.id,
        older.id,
      ]);

      final stored = attempts[2];
      expect(stored.startedAt, DateTime(2026, 2, 1, 12));
      expect(stored.completedAt, DateTime(2026, 2, 1, 12, 1));
      expect(stored.elapsedMs, 4321);
      expect(stored.answers, hasLength(3));
      expect(stored.answers[0].questionId, 'q0');
      expect(stored.answers[0].response, 'ねこ');
      expect(stored.answers[0].correct, isTrue);
      expect(stored.answers[0].selfGraded, isTrue);
      expect(stored.answers[1].correct, isFalse);
      expect(stored.answers[1].selfGraded, isFalse);
      expect(saved.answers, answers);
    },
  );

  test('saveAttempt rejects a missing quiz', () async {
    await expectLater(
      quizzes.saveAttempt(quizId: 'missing', answers: const [], startedAt: now),
      throwsStateError,
    );
  });

  test('deleteQuiz removes the quiz and cascades attempts', () async {
    await quizzes.saveQuiz(makeQuiz());
    await quizzes.saveAttempt(
      quizId: 'quiz-1',
      answers: const [
        QuizAnswer(questionId: 'q0', response: 'a', correct: true),
      ],
      startedAt: now,
      completedAt: now,
    );
    expect(await quizzes.getAttempts('quiz-1'), hasLength(1));

    await quizzes.deleteQuiz('quiz-1');

    expect(await quizzes.getQuiz('quiz-1'), isNull);
    expect(await quizzes.getAttempts('quiz-1'), isEmpty);
    expect(await quizzes.listForEpisode('ep-1'), isEmpty);
    final row = await database
        .customSelect('SELECT COUNT(*) AS count FROM quiz_attempts')
        .getSingle();
    expect(row.read<int>('count'), 0);
  });

  test('getKanji returns only enabled sources and parses readings', () async {
    await seedDictionary();

    final kanji = await quizzes.getKanji(['漢', '水', '字', '猫', '漢']);

    expect(kanji.keys.toSet(), {'漢', '水'});
    final kanjiEntry = kanji['漢']!;
    expect(kanjiEntry.character, '漢');
    expect(kanjiEntry.meanings, ['kanji', 'China']);
    expect(kanjiEntry.onyomi, ['カン']);
    expect(kanjiEntry.kunyomi, ['かん']);
    final water = kanji['水']!;
    expect(water.meanings, ['water']);
    expect(water.onyomi, ['スイ']);
    expect(water.kunyomi, ['みず']);
  });

  test('getKanji tolerates null and malformed JSON fields', () async {
    await seedDictionary();
    await database
        .into(database.dictKanji)
        .insert(
          DictKanjiCompanion.insert(
            sourceId: 'src-1',
            character: '日',
            onyomiJson: const Value('not-json'),
            meaningsJson: const Value('[broken'),
          ),
        );

    final kanji = await quizzes.getKanji(['日']);
    expect(kanji['日'], isNotNull);
    expect(kanji['日']!.onyomi, isEmpty);
    expect(kanji['日']!.kunyomi, isEmpty);
    expect(kanji['日']!.meanings, isEmpty);
    expect(kanji['日']!.hasMeaning, isFalse);
  });

  test(
    'derives kanji meanings from single-character terms without a kanji bank',
    () async {
      await database
          .into(database.dictionarySources)
          .insert(
            DictionarySourcesCompanion.insert(
              id: 'terms-only',
              name: 'Jitendex',
              formatVersion: 3,
              priority: const Value(1),
              enabled: const Value(true),
              importedAt: now.millisecondsSinceEpoch,
            ),
          );
      await database.batch((batch) {
        batch.insertAll(database.dictTerms, [
          DictTermsCompanion.insert(
            sourceId: 'terms-only',
            expression: '猫',
            reading: const Value('ねこ'),
            score: const Value(200),
            glossaryJson: jsonEncode(['cat']),
          ),
          DictTermsCompanion.insert(
            sourceId: 'terms-only',
            expression: '山',
            reading: const Value('やま'),
            score: const Value(200),
            glossaryJson: jsonEncode(['mountain']),
          ),
        ]);
      });

      final kanji = await quizzes.getKanji(['猫', '山', '海']);
      expect(kanji.keys.toSet(), {'猫', '山'});
      expect(kanji['猫']!.meanings, ['cat']);
      expect(kanji['猫']!.kunyomi, ['ねこ']);
      expect(kanji['山']!.meanings, ['mountain']);

      final random = await quizzes.randomKanji(limit: 10);
      expect(random.map((entry) => entry.character).toSet(), {'猫', '山'});
      expect(random.every((entry) => entry.hasMeaning), isTrue);
    },
  );

  test('randomKanji returns unique enabled-source kanji up to limit', () async {
    await seedDictionary();

    final all = await quizzes.randomKanji(limit: 50);
    expect(all.map((entry) => entry.character).toSet(), {'漢', '水'});
    expect(all, hasLength(2));
    final kanjiEntry = all.firstWhere((entry) => entry.character == '漢');
    expect(kanjiEntry.meanings, ['kanji', 'China']);

    final limited = await quizzes.randomKanji(limit: 1);
    expect(limited, hasLength(1));
    expect({'漢', '水'}, contains(limited.single.character));

    expect(await quizzes.randomKanji(limit: 0), isEmpty);
  });
}
