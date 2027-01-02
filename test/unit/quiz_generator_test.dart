import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/dictionary/deinflector.dart';
import 'package:andillo/core/dictionary/models.dart';
import 'package:andillo/core/subtitles/models.dart';
import 'package:andillo/features/jlpt/data/jlpt_repository.dart';
import 'package:andillo/features/jlpt/data/jlpt_vocabulary.dart';
import 'package:andillo/features/jlpt/domain/jlpt_models.dart';
import 'package:andillo/features/library/data/library_repository.dart';
import 'package:andillo/features/library/domain/library_models.dart';
import 'package:andillo/features/quiz/data/quiz_generator.dart';
import 'package:andillo/features/quiz/data/quiz_repository.dart';
import 'package:andillo/features/quiz/domain/quiz_models.dart';
import 'package:andillo/features/quiz/domain/quiz_scoring.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';

typedef _Lex = ({String reading, String definition, JlptLevel level});

const JlptLevel _n5 = JlptLevel.n5;
const JlptLevel _n4 = JlptLevel.n4;
const JlptLevel _n3 = JlptLevel.n3;
const JlptLevel _n2 = JlptLevel.n2;

final _words = <String, _Lex>{
  // N5 targets and distractors
  '映画': (reading: 'えいが', definition: 'movie', level: _n5),
  '見る': (reading: 'みる', definition: 'to see', level: _n5),
  '友達': (reading: 'ともだち', definition: 'friend', level: _n5),
  '新しい': (reading: 'あたらしい', definition: 'new', level: _n5),
  '日本語': (reading: 'にほんご', definition: 'Japanese language', level: _n5),
  '勉強': (reading: 'べんきょう', definition: 'study', level: _n5),
  '音楽': (reading: 'おんがく', definition: 'music', level: _n5),
  '電車': (reading: 'でんしゃ', definition: 'train', level: _n5),
  '会社': (reading: 'かいしゃ', definition: 'company', level: _n5),
  '図書館': (reading: 'としょかん', definition: 'library', level: _n5),
  '水': (reading: 'みず', definition: 'water', level: _n5),
  '山': (reading: 'やま', definition: 'mountain', level: _n5),
  '川': (reading: 'かわ', definition: 'river', level: _n5),
  '空': (reading: 'そら', definition: 'sky', level: _n5),
  '花': (reading: 'はな', definition: 'flower', level: _n5),
  '犬': (reading: 'いぬ', definition: 'dog', level: _n5),
  '猫': (reading: 'ねこ', definition: 'cat', level: _n5),
  '本': (reading: 'ほん', definition: 'book', level: _n5),
  // N4 targets and distractors
  '旅行': (reading: 'りょこう', definition: 'travel', level: _n4),
  '料理': (reading: 'りょうり', definition: 'cooking', level: _n4),
  '天気': (reading: 'てんき', definition: 'weather', level: _n4),
  '病院': (reading: 'びょういん', definition: 'hospital', level: _n4),
  '毎日': (reading: 'まいにち', definition: 'every day', level: _n4),
  '新聞': (reading: 'しんぶん', definition: 'newspaper', level: _n4),
  '世界': (reading: 'せかい', definition: 'world', level: _n4),
  '文化': (reading: 'ぶんか', definition: 'culture', level: _n4),
  '説明': (reading: 'せつめい', definition: 'explanation', level: _n4),
  '計画': (reading: 'けいかく', definition: 'plan', level: _n4),
  // Harder levels used for filtering tests
  '経験': (reading: 'けいけん', definition: 'experience', level: _n3),
  '概念': (reading: 'がいねん', definition: 'concept', level: _n2),
  'それ': (reading: 'それ', definition: 'that', level: _n5),
  // Inflected cloze answers need same-POS distractor pools.
  '残る': (reading: 'のこる', definition: 'to remain', level: _n5),
  '残す': (reading: 'のこす', definition: 'to leave', level: _n5),
  '書く': (reading: 'かく', definition: 'to write', level: _n5),
  '読む': (reading: 'よむ', definition: 'to read', level: _n5),
};

final _wordRules = <String, List<String>>{
  '見る': ['v1'],
  '残る': ['v5r'],
  '残す': ['v5s'],
  '書く': ['v5k'],
  '読む': ['v5m'],
  '新しい': ['adj-i'],
};

final _kanji = <String, String>{
  '映': 'reflect',
  '画': 'picture',
  '見': 'see',
  '友': 'friend',
  '達': 'attain',
  '新': 'new',
  '日': 'day',
  '本': 'book',
  '語': 'word',
  '勉': 'exert',
  '強': 'strong',
  '音': 'sound',
  '楽': 'comfort',
  '電': 'electricity',
  '車': 'vehicle',
  '会': 'meet',
  '社': 'society',
  '図': 'diagram',
  '書': 'write',
  '館': 'hall',
  '水': 'water',
  '山': 'mountain',
  '川': 'river',
  '空': 'sky',
  '花': 'flower',
  '犬': 'dog',
  '猫': 'cat',
  '旅': 'trip',
  '行': 'go',
  '料': 'fee',
  '理': 'reason',
  '天': 'heaven',
  '気': 'spirit',
  '病': 'illness',
  '院': 'institution',
  '毎': 'every',
  '聞': 'hear',
  '世': 'world',
  '界': 'boundary',
  '文': 'text',
  '化': 'change',
  '説': 'theory',
  '明': 'bright',
  '計': 'measure',
};

void main() {
  late AppDatabase database;
  late JlptRepository jlpt;
  late QuizRepository quizzes;
  late JlptVocabulary vocabulary;
  final now = DateTime(2026, 12, 10, 12);

  setUp(() async {
    database = AppDatabase.memory();
    jlpt = JlptRepository(database);
    quizzes = QuizRepository(database);
    vocabulary = JlptVocabulary.fromJsonString(
      jsonEncode({
        'entries': [
          for (final entry in _words.entries)
            {
              'expression': entry.key,
              'reading': entry.value.reading,
              'level': entry.value.level.difficulty,
            },
        ],
      }),
    );
    final library = LibraryRepository(database);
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
    await _seedDictionary(database);
  });

  tearDown(() async {
    await database.close();
  });

  QuizGenerator generator({
    QuizLineAnnotator? annotate,
    bool hasDictionary = true,
    Deinflector? deinflector,
    int seed = 7,
  }) {
    return QuizGenerator(
      annotate: annotate ?? _fakeAnnotator(),
      hasDictionary: hasDictionary,
      vocabulary: vocabulary,
      jlptRepository: jlpt,
      repository: quizzes,
      deinflector: deinflector,
      random: Random(seed),
    );
  }

  QuizGenerationSource source({bool includeHarderLines = true}) {
    final lines = <SubtitleLine>[
      _line(0, 1000, 2500, '映画 見る 友達'),
      _line(1, 5000, 6500, '旅行 料理 天気'),
      _line(2, 9000, 10500, '新しい 日本語 勉強'),
      if (includeHarderLines) ...[
        _line(3, 13000, 14500, '病院 経験'),
        _line(4, 17000, 18500, '映画 概念'),
      ],
      // Sign, empty and non-Japanese lines are ignored.
      const SubtitleLine(
        index: 5,
        startMs: 20000,
        endMs: 21000,
        text: '映画',
        rawText: '映画',
        isSign: true,
      ),
      _line(6, 23000, 24000, '   '),
      _line(7, 25000, 26000, 'Hello world'),
      // Lines close enough to be merged into one clip.
      _line(8, 27000, 27500, '映画'),
      _line(9, 28000, 28500, '見る'),
      _line(10, 29000, 29500, '友達'),
      _line(11, 33000, 34500, '水 山 川 空'),
      _line(12, 38000, 39500, '花 犬 猫 本'),
      _line(13, 43000, 44500, '旅行 毎日 新聞'),
      _line(14, 48000, 49500, '世界 文化 説明'),
      _line(15, 53000, 54500, '映画 音楽 電車 会社'),
      _line(16, 58000, 59500, '図書館 水 山 川'),
      _line(17, 63000, 64500, '旅行 料理 天気 病院'),
      _line(18, 68000, 69500, '毎日 新聞 世界 文化'),
    ];
    final translations = <SubtitleLine>[
      _line(20, 1000, 2500, 'A movie, watch, friend.'),
      _line(21, 5000, 6500, 'Travel, cooking, weather.'),
      _line(22, 13000, 14500, 'Hospital, experience.'),
      _line(23, 17000, 18500, 'Movie, concept.'),
      _line(24, 27000, 29500, 'Movie, watch, friend.'),
      _line(25, 33000, 34500, 'Water, mountain, river, sky.'),
      _line(26, 38000, 39500, 'Flower, dog, cat, book.'),
      _line(27, 43000, 44500, 'Travel, every day, newspaper.'),
      _line(28, 48000, 49500, 'World, culture, explanation.'),
      _line(29, 53000, 54500, 'Movie, music, train, company.'),
      _line(30, 58000, 59500, 'Library, water, mountain, river.'),
      _line(31, 63000, 64500, 'Travel, cooking, weather, hospital.'),
      _line(32, 68000, 69500, 'Every day, newspaper, world, culture.'),
    ];
    return QuizGenerationSource(
      episodeId: 'ep-1',
      lines: lines,
      translationLines: translations,
      durationMs: 75000,
    );
  }

  test('generates a valid mixed quiz with all question types', () async {
    final questions = await generator().generate(
      config: const QuizConfig(levels: {JlptLevel.n5, JlptLevel.n4}),
      source: source(),
    );

    expect(questions, isNotEmpty);
    expect(questions.length, lessThanOrEqualTo(10));
    expect(
      questions.map((question) => question.type).toSet(),
      allQuizQuestionTypes,
    );
    final ids = questions.map((question) => question.id).toSet();
    expect(ids, hasLength(questions.length));
    // Each clip is used for at most one question.
    final clipKeys = questions
        .map((question) => '${question.startMs}-${question.endMs}')
        .toSet();
    expect(clipKeys, hasLength(questions.length));
    final sourceTexts = questions
        .map((question) => normalizeQuizText(question.sourceText))
        .toSet();
    expect(sourceTexts, hasLength(questions.length));

    for (var i = 0; i < questions.length; i++) {
      final question = questions[i];
      expect(question.index, i);
      expect(question.id, isNotEmpty);
      expect(question.clipPath, isEmpty);
      expect(question.startMs, greaterThanOrEqualTo(0));
      expect(question.endMs, greaterThan(question.startMs));
      expect(question.endMs, lessThanOrEqualTo(75000));
      expect(question.endMs - question.startMs, greaterThanOrEqualTo(1200));
      expect(question.endMs - question.startMs, lessThanOrEqualTo(12000));
      expect(question.sourceText, isNotEmpty);
      // Harder clips (N3/N2 lines) must not leak into N5/N4 quizzes.
      expect(question.sourceText, isNot(contains('経験')));
      expect(question.sourceText, isNot(contains('概念')));

      if (question.type.isChoice) {
        expect(question.choices, hasLength(4));
        final normalized = question.choices.map(normalizeQuizText).toSet();
        expect(normalized, hasLength(4));
        expect(question.correctIndex, inInclusiveRange(0, 3));
        expect(
          question.choices[question.correctIndex!],
          question.correctAnswer,
        );
        expect(question.correctBool, isNull);
      }

      switch (question.type) {
        case QuizQuestionType.multipleChoice:
          expect(question.targetWord, isNotNull);
          expect(question.targetReading, isNotNull);
          expect(question.correctAnswer, isNotEmpty);
          expect(question.explanation, isNotNull);
        case QuizQuestionType.freeMeaning:
          expect(question.correctAnswer, isNotEmpty);
          expect(question.acceptedKeywords, isNotEmpty);
        case QuizQuestionType.translation:
          expect(question.correctAnswer, isNotEmpty);
          expect(question.acceptedKeywords, isNotEmpty);
        case QuizQuestionType.kanjiMeaning:
          expect(question.targetKanji, isNotNull);
          expect(question.targetKanji, isNotEmpty);
          expect(question.explanation, isNotNull);
        case QuizQuestionType.listeningChoice:
          expect(question.targetWord, isNotNull);
          expect(question.explanation, isNotNull);
        case QuizQuestionType.readingChoice:
          expect(question.targetWord, isNotNull);
          expect(question.targetReading, isNotNull);
          expect(question.targetReading, isNot(question.targetWord));
        case QuizQuestionType.clozeChoice:
          expect(question.targetWord, isNotNull);
          expect(question.displayText, contains('［…］'));
          expect(question.displayText, isNot(question.sourceText));
        case QuizQuestionType.trueFalse:
          expect(question.correctBool, isNotNull);
          expect(
            question.correctAnswer,
            question.correctBool! ? 'true' : 'false',
          );
          expect(question.displayText, isNotEmpty);
          if (question.correctBool!) {
            expect(question.sourceText, contains(question.displayText));
          } else {
            expect(question.sourceText, isNot(contains(question.displayText)));
          }
      }
    }
  });

  test('N5-only quiz targets only N5 words', () async {
    final questions = await generator().generate(
      config: const QuizConfig(levels: {JlptLevel.n5}, questionCount: 20),
      source: source(),
    );
    expect(questions, isNotEmpty);
    final n5Expressions = {
      for (final entry in _words.entries)
        if (entry.value.level == JlptLevel.n5) entry.key,
    };
    for (final question in questions) {
      if (question.targetWord != null) {
        expect(n5Expressions, contains(question.targetWord));
      }
    }
  });

  test(
    'prefers easy clips and falls back to harder support words for count',
    () async {
      final questions = await generator().generate(
        config: const QuizConfig(
          levels: {JlptLevel.n5},
          questionCount: 2,
          types: {QuizQuestionType.multipleChoice},
        ),
        source: QuizGenerationSource(
          episodeId: 'ep-1',
          lines: [
            _line(0, 1000, 2500, '見る 概念'),
            _line(1, 5000, 6500, '映画'),
            _line(2, 9000, 10500, '友達 経験'),
          ],
          durationMs: 15000,
        ),
      );
      expect(questions, hasLength(2));
      // The easy clip is used before a clip with harder support words.
      expect(questions.first.sourceText, '映画');
      expect(
        questions.map((question) => question.sourceText),
        contains(
          predicate<String>(
            (text) => text.contains('概念') || text.contains('経験'),
          ),
        ),
      );
    },
  );

  test('multiple selected levels mix N5 and N4 words', () async {
    final questions = await generator().generate(
      config: const QuizConfig(
        levels: {JlptLevel.n5, JlptLevel.n4},
        questionCount: 20,
        types: {
          QuizQuestionType.multipleChoice,
          QuizQuestionType.readingChoice,
        },
      ),
      source: source(),
    );
    final targetWords = questions
        .map((question) => question.targetWord)
        .whereType<String>()
        .toSet();
    expect(
      targetWords.any((word) => _words[word]?.level == JlptLevel.n5),
      isTrue,
    );
    expect(
      targetWords.any((word) => _words[word]?.level == JlptLevel.n4),
      isTrue,
    );
    for (final question in questions) {
      if (question.targetWord != null) {
        final level = _words[question.targetWord]?.level;
        expect(
          level == JlptLevel.n5 || level == JlptLevel.n4,
          isTrue,
          reason: 'unexpected target level for ${question.targetWord}',
        );
      }
    }
  });

  test('all levels include unclassified words as targets', () async {
    Future<AnnotatedLine> unclassifiedAnnotator(String text) async {
      final base = await _fakeAnnotator()(text);
      final tokens = <AnnotatedToken>[];
      for (final token in base.tokens) {
        if (token.text == '映画') {
          const entry = DictionaryEntry(
            sourceId: 'dict-1',
            sourceName: 'Test dictionary',
            expression: '未知語',
            reading: 'みちご',
            definitions: [GlossaryText('mystery word')],
          );
          tokens.add(
            AnnotatedToken(
              text: '未知語',
              start: token.start,
              end: token.start + 3,
              match: DictionaryMatch(
                surface: '未知語',
                matchedForm: '未知語',
                start: token.start,
                end: token.start + 3,
                entries: [entry],
                reasons: const [],
                isKnown: false,
                reading: 'みちご',
              ),
            ),
          );
        } else {
          tokens.add(token);
        }
      }
      return AnnotatedLine(text: text, tokens: tokens);
    }

    final questions = await generator(annotate: unclassifiedAnnotator).generate(
      config: const QuizConfig(
        levels: {
          JlptLevel.n5,
          JlptLevel.n4,
          JlptLevel.n3,
          JlptLevel.n2,
          JlptLevel.n1,
        },
        questionCount: 5,
        types: {QuizQuestionType.multipleChoice},
      ),
      source: QuizGenerationSource(
        episodeId: 'ep-1',
        lines: [_line(0, 1000, 2500, '映画 未知語')],
        durationMs: 10000,
      ),
    );
    expect(questions, isNotEmpty);
    expect(questions.any((question) => question.targetWord == '未知語'), isTrue);
  });

  for (final type in QuizQuestionType.values) {
    test('can generate a focused ${type.name} question', () async {
      final source = QuizGenerationSource(
        episodeId: 'ep-1',
        lines: [_line(0, 1000, 2500, '映画 見る 友達')],
        translationLines: [_line(1, 1000, 2500, 'A movie, watch, friend.')],
        durationMs: 10000,
      );
      final questions = await generator().generate(
        config: QuizConfig(
          levels: const {JlptLevel.n5},
          questionCount: 1,
          types: {type},
        ),
        source: source,
      );
      expect(questions, hasLength(1));
      final question = questions.single;
      expect(question.type, type);
      expect(question.index, 0);
      expect(question.sourceText, '映画 見る 友達');
      switch (type) {
        case QuizQuestionType.multipleChoice:
          expect(question.choices, hasLength(4));
          expect(question.targetWord, isNotNull);
          expect(question.targetReading, isNotNull);
        case QuizQuestionType.freeMeaning:
          expect(question.correctAnswer, 'A movie, watch, friend.');
          expect(question.sourceTranslation, 'A movie, watch, friend.');
          expect(question.acceptedKeywords, isNotEmpty);
        case QuizQuestionType.translation:
          expect(question.correctAnswer, 'A movie, watch, friend.');
          expect(question.sourceTranslation, 'A movie, watch, friend.');
          expect(question.acceptedKeywords, isNotEmpty);
        case QuizQuestionType.kanjiMeaning:
          expect(question.choices, hasLength(4));
          expect(question.targetKanji, isNotNull);
          expect(question.explanation, isNotNull);
        case QuizQuestionType.listeningChoice:
          expect(question.choices, hasLength(4));
          expect(question.targetWord, isNotNull);
        case QuizQuestionType.readingChoice:
          expect(question.choices, hasLength(4));
          expect(question.targetWord, isNotNull);
          expect(question.targetReading, isNotNull);
          expect(question.targetWord, isNot(question.targetReading));
        case QuizQuestionType.clozeChoice:
          expect(question.choices, hasLength(4));
          expect(question.displayText, contains('［…］'));
          expect(question.targetWord, isNotNull);
        case QuizQuestionType.trueFalse:
          expect(question.correctBool, isNotNull);
          expect(question.displayText, isNotNull);
      }
    });
  }

  test(
    'free responses fall back to gloss reference without translation',
    () async {
      final questions = await generator().generate(
        config: const QuizConfig(
          levels: {JlptLevel.n5},
          questionCount: 1,
          types: {QuizQuestionType.translation},
        ),
        source: QuizGenerationSource(
          episodeId: 'ep-1',
          lines: [_line(0, 1000, 2500, '映画 見る')],
          durationMs: 10000,
        ),
      );
      final question = questions.single;
      expect(question.sourceTranslation, isNull);
      expect(question.correctAnswer, contains('映画 — movie'));
      expect(question.correctAnswer, contains('見る — to see'));
      expect(question.acceptedKeywords, isNotEmpty);
    },
  );

  test('clip timing is padded, clamped and merges close lines', () async {
    final questions = await generator().generate(
      config: const QuizConfig(
        levels: {JlptLevel.n5},
        questionCount: 5,
        types: {QuizQuestionType.freeMeaning},
      ),
      source: QuizGenerationSource(
        episodeId: 'ep-1',
        lines: [
          _line(0, 27000, 27500, '映画'),
          _line(1, 28000, 28500, '見る'),
          _line(2, 29000, 29500, '友達'),
          _line(3, 31000, 31500, '映画'),
        ],
        durationMs: 32000,
      ),
    );
    final merged = questions.firstWhere(
      (question) => question.sourceText.contains('\n'),
    );
    expect(merged.sourceText, '映画\n見る\n友達');
    expect(merged.startMs, 26100);
    expect(merged.endMs, 29950);
    expect(questions.every((question) => question.endMs <= 32000), isTrue);
  });

  test(
    'reports invalidConfig for empty or non-positive config values',
    () async {
      final configs = [
        const QuizConfig(levels: {}, types: {QuizQuestionType.multipleChoice}),
        const QuizConfig(levels: {JlptLevel.n5}, types: {}),
        const QuizConfig(
          levels: {JlptLevel.n5},
          questionCount: 0,
          types: {QuizQuestionType.multipleChoice},
        ),
      ];
      for (final config in configs) {
        await expectLater(
          generator().generate(config: config, source: source()),
          throwsA(
            isA<QuizException>().having(
              (error) => error.code,
              'code',
              QuizErrorCode.invalidConfig,
            ),
          ),
        );
      }
    },
  );

  test(
    'reports noDictionary when dictionary sources are unavailable',
    () async {
      await expectLater(
        generator(hasDictionary: false).generate(
          config: const QuizConfig(
            levels: {JlptLevel.n5},
            types: {QuizQuestionType.multipleChoice},
          ),
          source: source(),
        ),
        throwsA(
          isA<QuizException>().having(
            (error) => error.code,
            'code',
            QuizErrorCode.noDictionary,
          ),
        ),
      );
    },
  );

  test('reports noMatchingWords when there are no usable lines', () async {
    await expectLater(
      generator().generate(
        config: const QuizConfig(
          levels: {JlptLevel.n5},
          types: {QuizQuestionType.multipleChoice},
        ),
        source: QuizGenerationSource(
          episodeId: 'ep-1',
          lines: [
            const SubtitleLine(
              index: 0,
              startMs: 1000,
              endMs: 2000,
              text: '映画',
              rawText: '映画',
              isSign: true,
            ),
            _line(1, 3000, 4000, 'Hello'),
          ],
        ),
      ),
      throwsA(
        isA<QuizException>().having(
          (error) => error.code,
          'code',
          QuizErrorCode.noMatchingWords,
        ),
      ),
    );
  });

  test('reports noMatchingWords when only harder-level words exist', () async {
    await expectLater(
      generator().generate(
        config: const QuizConfig(
          levels: {JlptLevel.n5},
          types: {QuizQuestionType.multipleChoice},
        ),
        source: QuizGenerationSource(
          episodeId: 'ep-1',
          lines: [_line(0, 1000, 2500, '旅行 料理'), _line(1, 4000, 5500, '病院 経験')],
        ),
      ),
      throwsA(
        isA<QuizException>().having(
          (error) => error.code,
          'code',
          QuizErrorCode.noMatchingWords,
        ),
      ),
    );
  });

  test(
    'reports noQuestions when no enabled type can use the material',
    () async {
      Future<AnnotatedLine> annotate(String text) async {
        final token = AnnotatedToken(
          text: text,
          start: 0,
          end: text.length,
          match: DictionaryMatch(
            surface: text,
            matchedForm: text,
            start: 0,
            end: text.length,
            entries: [
              DictionaryEntry(
                sourceId: 'dict-1',
                sourceName: 'Test dictionary',
                expression: text,
                reading: text,
                definitions: const [GlossaryText('that one')],
                tags: const ['jlpt-n5'],
              ),
            ],
            reasons: const [],
            isKnown: false,
            reading: text,
          ),
        );
        return AnnotatedLine(text: text, tokens: [token]);
      }

      await expectLater(
        generator(annotate: annotate).generate(
          config: const QuizConfig(
            levels: {JlptLevel.n5},
            questionCount: 1,
            types: {QuizQuestionType.readingChoice},
          ),
          source: QuizGenerationSource(
            episodeId: 'ep-1',
            lines: [_line(0, 1000, 2000, 'それ')],
          ),
        ),
        throwsA(
          isA<QuizException>().having(
            (error) => error.code,
            'code',
            QuizErrorCode.noQuestions,
          ),
        ),
      );
    },
  );

  test('prefers unknown target words and uses each clip once', () async {
    final questions = await generator(annotate: _fakeAnnotator(known: {'映画'}))
        .generate(
          config: const QuizConfig(
            levels: {JlptLevel.n5},
            types: {QuizQuestionType.readingChoice},
          ),
          source: QuizGenerationSource(
            episodeId: 'ep-1',
            lines: [
              _line(0, 1000, 2500, '映画 見る 友達'),
              _line(1, 5000, 6500, '映画'),
            ],
          ),
        );
    expect(questions, hasLength(2));
    expect(questions.first.targetWord, isNot('映画'));
    expect(questions.map((question) => question.targetWord), contains('映画'));
    final clips = questions.map(
      (question) => '${question.startMs}-${question.endMs}',
    );
    expect(clips.toSet(), hasLength(2));
  });

  test(
    'listening focus timing narrows to the target word inside a line',
    () async {
      final questions = await generator().generate(
        config: const QuizConfig(
          levels: {JlptLevel.n4},
          questionCount: 1,
          types: {QuizQuestionType.listeningChoice},
        ),
        source: QuizGenerationSource(
          episodeId: 'ep-1',
          lines: [_line(0, 1000, 2500, '映画 旅行 見る')],
          durationMs: 15000,
        ),
      );
      final question = questions.single;
      expect(question.targetWord, '旅行');
      expect(question.focusIsLineLevel, isFalse);
      // "映画 旅行 見る" is 8 characters; 旅行 starts at char 3 and ends at 5
      // of a 1500 ms line => 1563..1938 ms instead of the whole 1000..2500 ms.
      expect(question.focusStartMs, 1563);
      expect(question.focusEndMs, 1938);
      expect(question.focusEndMs, lessThan(question.endMs));
    },
  );

  test('skips speaker labels and meaningless onomatopoeia lines', () async {
    final questions = await generator().generate(
      config: const QuizConfig(
        levels: {JlptLevel.n5},
        types: {QuizQuestionType.multipleChoice, QuizQuestionType.freeMeaning},
      ),
      source: QuizGenerationSource(
        episodeId: 'ep-1',
        lines: [
          _line(0, 1000, 2500, '（四葉） 映画 見る'),
          _line(1, 5000, 6500, '（四葉） むむむむ…'),
          _line(2, 9000, 10500, 'ああ～ッ'),
          _line(3, 13000, 14500, 'ドキドキ'),
          _line(4, 17000, 18500, '(Yotsuba) うーん'),
        ],
        durationMs: 22000,
      ),
    );
    expect(questions, hasLength(1));
    expect(questions.single.sourceText, '映画 見る');
    expect(questions.single.sourceText, isNot(contains('四葉')));
    expect(questions.single.sourceText, isNot(contains('むむ')));
  });

  test(
    'kanji questions ignore kanji from parenthesized speaker names',
    () async {
      final questions = await generator().generate(
        config: const QuizConfig(
          levels: {JlptLevel.n5},
          questionCount: 1,
          types: {QuizQuestionType.kanjiMeaning},
        ),
        source: QuizGenerationSource(
          episodeId: 'ep-1',
          lines: [_line(0, 1000, 2500, '（四葉） 映画 見る')],
          durationMs: 8000,
        ),
      );
      final question = questions.single;
      expect(question.sourceText, isNot(contains('四葉')));
      expect(question.targetKanji, isNotNull);
      expect(question.targetKanji, isNot(contains('四')));
      expect(question.targetKanji, isNot(contains('葉')));
      expect('映画 見る', contains(question.targetKanji));
    },
  );

  test(
    'kanji questions fall back to single-character terms when no kanji bank',
    () async {
      await database.delete(database.dictKanji).go();
      await database.batch((batch) {
        batch.insertAll(database.dictTerms, [
          for (final entry in const {
            '映': 'reflect',
            '画': 'picture',
            '見': 'see',
            '友': 'friend',
          }.entries)
            DictTermsCompanion.insert(
              sourceId: 'dict-1',
              expression: entry.key,
              reading: Value(entry.key),
              score: const Value(200),
              glossaryJson: jsonEncode([entry.value]),
            ),
        ]);
      });

      final questions = await generator().generate(
        config: const QuizConfig(
          levels: {JlptLevel.n5},
          questionCount: 2,
          types: {QuizQuestionType.kanjiMeaning},
        ),
        source: QuizGenerationSource(
          episodeId: 'ep-1',
          lines: [_line(0, 1000, 2500, '映画 見る'), _line(1, 5000, 6500, '友達 映画')],
          durationMs: 12000,
        ),
      );

      expect(questions, hasLength(2));
      for (final question in questions) {
        expect(question.type, QuizQuestionType.kanjiMeaning);
        expect(question.targetKanji, isNotNull);
        expect(question.choices, hasLength(4));
        expect(question.choices, contains(question.correctAnswer));
      }
    },
  );

  test('reports noMatchingWords when only nonsense lines exist', () async {
    await expectLater(
      generator().generate(
        config: const QuizConfig(
          levels: {JlptLevel.n5},
          types: {QuizQuestionType.multipleChoice},
        ),
        source: QuizGenerationSource(
          episodeId: 'ep-1',
          lines: [
            _line(0, 1000, 2500, '（四葉） むむむむ…'),
            _line(1, 5000, 6500, 'ドキドキ'),
            _line(2, 9000, 10500, 'ああ～ッ'),
          ],
        ),
      ),
      throwsA(
        isA<QuizException>().having(
          (error) => error.code,
          'code',
          QuizErrorCode.noMatchingWords,
        ),
      ),
    );
  });

  test('does not use single-kana stutter fragments as target words', () async {
    Future<AnnotatedLine> annotate(String text) async {
      final base = await _fakeAnnotator()(text);
      final tokens = <AnnotatedToken>[];
      final stutterIndex = text.indexOf('ど');
      if (stutterIndex >= 0) {
        const entry = DictionaryEntry(
          sourceId: 'dict-1',
          sourceName: 'Test dictionary',
          expression: 'ど',
          reading: 'ど',
          definitions: [GlossaryText('degree')],
          tags: ['jlpt-n5'],
        );
        tokens.add(
          AnnotatedToken(
            text: 'ど',
            start: stutterIndex,
            end: stutterIndex + 1,
            match: DictionaryMatch(
              surface: 'ど',
              matchedForm: 'ど',
              start: stutterIndex,
              end: stutterIndex + 1,
              entries: const [entry],
              reasons: const [],
              isKnown: false,
              reading: 'ど',
            ),
          ),
        );
      }
      for (final token in base.tokens) {
        if (token.text == 'ど…') {
          continue;
        }
        tokens.add(token);
      }
      tokens.sort((a, b) => a.start.compareTo(b.start));
      return AnnotatedLine(text: text, tokens: tokens);
    }

    final questions = await generator(annotate: annotate).generate(
      config: const QuizConfig(
        levels: {JlptLevel.n5},
        questionCount: 5,
        types: {QuizQuestionType.multipleChoice},
      ),
      source: QuizGenerationSource(
        episodeId: 'ep-1',
        lines: [_line(0, 1000, 2500, 'ど… 映画 見る')],
        durationMs: 8000,
      ),
    );
    expect(questions, isNotEmpty);
    for (final question in questions) {
      expect(question.targetWord, isNot('ど'));
      expect(question.targetWord, isNot('あ'));
    }
  });

  test('subtitle offset shifts clip and focus timings', () async {
    final base = await generator().generate(
      config: const QuizConfig(
        levels: {JlptLevel.n5},
        questionCount: 1,
        types: {QuizQuestionType.listeningChoice},
      ),
      source: QuizGenerationSource(
        episodeId: 'ep-1',
        lines: [_line(0, 5000, 6500, '映画 見る')],
        durationMs: 20000,
      ),
    );
    final shifted = await generator().generate(
      config: const QuizConfig(
        levels: {JlptLevel.n5},
        questionCount: 1,
        types: {QuizQuestionType.listeningChoice},
        subtitleOffsetMs: 800,
      ),
      source: QuizGenerationSource(
        episodeId: 'ep-1',
        lines: [_line(0, 5000, 6500, '映画 見る')],
        durationMs: 20000,
        subtitleOffsetMs: 800,
      ),
    );
    expect(base.single.startMs - shifted.single.startMs, 800);
    expect(base.single.endMs - shifted.single.endMs, 800);
    expect(shifted.single.focusStartMs, isNotNull);
    expect(base.single.focusStartMs! - shifted.single.focusStartMs!, 800);
    expect(base.single.focusEndMs! - shifted.single.focusEndMs!, 800);
  });

  test('can reach up to 100 questions when material allows', () async {
    final questions = await generator().generate(
      config: const QuizConfig(
        levels: {JlptLevel.n5, JlptLevel.n4},
        questionCount: 100,
      ),
      source: source(),
    );
    expect(questions.length, greaterThan(20));
    expect(questions.length, lessThanOrEqualTo(100));
    final fingerprints = questions.map(quizQuestionFingerprint).toSet();
    expect(fingerprints, hasLength(questions.length));
  });

  test(
    'returns as many questions as possible when material is limited',
    () async {
      final questions = await generator().generate(
        config: const QuizConfig(
          levels: {JlptLevel.n5},
          questionCount: 100,
          types: {
            QuizQuestionType.multipleChoice,
            QuizQuestionType.listeningChoice,
            QuizQuestionType.readingChoice,
            QuizQuestionType.freeMeaning,
            QuizQuestionType.translation,
          },
        ),
        source: QuizGenerationSource(
          episodeId: 'ep-1',
          lines: [_line(0, 1000, 2500, '映画 見る 友達')],
          translationLines: [_line(1, 1000, 2500, 'A movie, watch, friend.')],
          durationMs: 10000,
        ),
      );
      expect(questions.length, greaterThan(1));
      expect(questions.length, lessThanOrEqualTo(100));
      final fingerprints = questions.map(quizQuestionFingerprint).toSet();
      expect(fingerprints, hasLength(questions.length));
    },
  );

  test(
    'second quiz avoids earlier questions and revisits missed ones',
    () async {
      final first = await generator().generate(
        config: const QuizConfig(levels: {JlptLevel.n5, JlptLevel.n4}),
        source: source(),
      );
      expect(first, isNotEmpty);
      final asked = first.map(quizQuestionFingerprint).toSet();
      final problem = first.first;
      final second = await generator().generate(
        config: const QuizConfig(
          levels: {JlptLevel.n5, JlptLevel.n4},
          questionCount: 8,
        ),
        source: source(),
        history: QuizGenerationHistory(
          askedFingerprints: asked,
          problematicQuestions: [problem],
          previousQuestions: first,
        ),
      );
      expect(second, isNotEmpty);
      expect(second.length, lessThanOrEqualTo(8));
      final secondFingerprints = second
          .map(quizQuestionFingerprint)
          .toList(growable: false);
      expect(secondFingerprints, contains(quizQuestionFingerprint(problem)));
      expect(secondFingerprints.toSet(), hasLength(second.length));
      final revisited = second.firstWhere(
        (question) =>
            quizQuestionFingerprint(question) ==
            quizQuestionFingerprint(problem),
      );
      expect(revisited.id, isNot(problem.id));
      final fresh = secondFingerprints
          .where(
            (fingerprint) => fingerprint != quizQuestionFingerprint(problem),
          )
          .toList(growable: false);
      expect(fresh, isNotEmpty);
      for (final fingerprint in fresh) {
        expect(asked, isNot(contains(fingerprint)));
      }
    },
  );

  test('cloze answers keep the inflected form from the clip', () async {
    final deinflector = Deinflector.fromJson(
      jsonDecode(File('assets/dictionary/deinflect.json').readAsStringSync())
          as Map<String, dynamic>,
    );
    Future<AnnotatedLine> annotate(String text) async {
      const surface = '残っています';
      final start = text.indexOf(surface);
      return AnnotatedLine(
        text: text,
        tokens: [
          if (start > 0)
            AnnotatedToken(
              text: text.substring(0, start),
              start: 0,
              end: start,
            ),
          AnnotatedToken(
            text: surface,
            start: start,
            end: start + surface.length,
            match: DictionaryMatch(
              surface: surface,
              matchedForm: '残る',
              start: start,
              end: start + surface.length,
              entries: const [
                DictionaryEntry(
                  sourceId: 'dict-1',
                  sourceName: 'Test dictionary',
                  expression: '残る',
                  reading: 'のこる',
                  definitions: [GlossaryText('to remain')],
                  rules: ['v5r'],
                ),
              ],
              reasons: const [],
              isKnown: false,
              reading: 'のこる',
            ),
          ),
        ],
      );
    }

    final questions =
        await generator(annotate: annotate, deinflector: deinflector).generate(
          config: const QuizConfig(
            levels: {JlptLevel.n5},
            questionCount: 1,
            types: {QuizQuestionType.clozeChoice},
          ),
          source: QuizGenerationSource(
            episodeId: 'ep-1',
            lines: [_line(0, 1000, 2500, 'まだ一花が残っています')],
            durationMs: 10000,
          ),
        );
    final question = questions.single;
    expect(question.type, QuizQuestionType.clozeChoice);
    expect(question.targetWord, '残る');
    expect(question.correctAnswer, '残っています');
    expect(question.displayText, 'まだ一花が［…］');
    expect(question.choices, hasLength(4));
    expect(question.choices, contains('残っています'));
    expect(question.choices, isNot(contains('残る')));
    expect(question.choices, isNot(contains('残す')));
    for (final choice in question.choices) {
      expect(choice, endsWith('います'));
    }
    expect(question.correctChoice, '残っています');
    expect(question.explanation, contains('残っています ← 残る'));
  });

  test('listening questions keep the focus line timing', () async {
    final questions = await generator().generate(
      config: const QuizConfig(
        levels: {JlptLevel.n5},
        questionCount: 1,
        types: {QuizQuestionType.listeningChoice},
      ),
      source: QuizGenerationSource(
        episodeId: 'ep-1',
        lines: [
          _line(0, 1000, 2500, '映画'),
          _line(1, 2800, 4500, '見る'),
          _line(2, 5000, 6500, '友達'),
        ],
        durationMs: 15000,
      ),
    );
    final question = questions.single;
    expect(question.hasFocusSegment, isTrue);
    expect(question.focusStartMs, greaterThanOrEqualTo(question.startMs));
    expect(question.focusEndMs, lessThanOrEqualTo(question.endMs));
    final focusTextStart = question.focusStartMs!;
    expect(
      [
        _line(0, 1000, 2500, '映画'),
        _line(1, 2800, 4500, '見る'),
        _line(2, 5000, 6500, '友達'),
      ].any((line) => line.startMs == focusTextStart),
      isTrue,
    );
  });
}

SubtitleLine _line(int index, int startMs, int endMs, String text) {
  return SubtitleLine(
    index: index,
    startMs: startMs,
    endMs: endMs,
    text: text,
    rawText: text,
  );
}

QuizLineAnnotator _fakeAnnotator({Set<String> known = const {}}) {
  return (String text) async {
    final tokens = <AnnotatedToken>[];
    for (final match in RegExp(r'\S+').allMatches(text)) {
      final surface = match.group(0)!;
      final lex = _words[surface];
      if (lex == null) {
        tokens.add(
          AnnotatedToken(text: surface, start: match.start, end: match.end),
        );
        continue;
      }
      final entry = DictionaryEntry(
        sourceId: 'dict-1',
        sourceName: 'Test dictionary',
        expression: surface,
        reading: lex.reading,
        definitions: [GlossaryText(lex.definition)],
        rules: _wordRules[surface] ?? const [],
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
            isKnown: known.contains(surface),
            reading: lex.reading,
          ),
        ),
      );
    }
    return AnnotatedLine(text: text, tokens: tokens);
  };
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
    batch
      ..insertAll(database.dictTerms, [
        for (final entry in _words.entries)
          DictTermsCompanion.insert(
            sourceId: 'dict-1',
            expression: entry.key,
            reading: Value(entry.value.reading),
            definitionTags: Value(
              'jlpt-${entry.value.level.label.toLowerCase()}',
            ),
            termTags: Value('jlpt-${entry.value.level.label.toLowerCase()}'),
            rules: Value(_wordRules[entry.key]?.join(',')),
            glossaryJson: jsonEncode([entry.value.definition]),
          ),
      ])
      ..insertAll(database.dictKanji, [
        for (final entry in _kanji.entries)
          DictKanjiCompanion.insert(
            sourceId: 'dict-1',
            character: entry.key,
            onyomiJson: Value(jsonEncode(['オン'])),
            kunyomiJson: Value(jsonEncode(['くん'])),
            meaningsJson: Value(jsonEncode([entry.value])),
          ),
      ]);
  });
}
