import 'dart:convert';
import 'dart:math';

import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/features/jlpt/data/jlpt_exam_service.dart';
import 'package:andillo/features/jlpt/data/jlpt_repository.dart';
import 'package:andillo/features/jlpt/domain/jlpt_exam_models.dart';
import 'package:andillo/features/jlpt/domain/jlpt_models.dart';
import 'package:andillo/features/library/data/library_repository.dart';
import 'package:andillo/features/library/domain/library_models.dart';
import 'package:drift/drift.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase database;
  late JlptRepository jlpt;
  late JlptExamService service;
  final now = DateTime(2026, 12, 10, 12);

  setUp(() async {
    database = AppDatabase.memory();
    jlpt = JlptRepository(database);
    service = JlptExamService(jlpt, random: Random(7));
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
    final words = [
      for (final entry in _words.entries)
        JlptWordStats(
          expression: entry.key,
          reading: entry.value,
          level: JlptLevel.n4,
          occurrences: 1,
          known: false,
          exampleSentence: '${entry.key}を使う。',
          exampleSurface: entry.key,
        ),
    ];
    final stats = JlptStatsCalculator.compute(
      scopeType: JlptScopeType.episode,
      scopeId: 'ep-1',
      words: words,
      episodeCount: 1,
    );
    await jlpt.saveEpisodeStats(stats: stats, words: words);
  });

  tearDown(() async {
    await database.close();
  });

  test('generates valid mixed questions from an episode', () async {
    final exam = await service.generate(
      const JlptExamConfig(
        scopeType: JlptScopeType.episode,
        scopeId: 'ep-1',
        level: JlptLevel.n4,
        questionCount: 5,
      ),
    );
    expect(exam.questions, hasLength(5));
    final expressions = exam.questions
        .map((question) => question.expression)
        .toList();
    expect(expressions.toSet(), hasLength(expressions.length));
    for (final question in exam.questions) {
      expect(question.choices, hasLength(4));
      expect(question.choices.toSet(), hasLength(4));
      expect(question.correctIndex, inInclusiveRange(0, 3));
      expect(question.choices[question.correctIndex], isNotEmpty);
    }
  });

  test('reading-only exams use readings and distinct choices', () async {
    final exam = await service.generate(
      const JlptExamConfig(
        scopeType: JlptScopeType.episode,
        scopeId: 'ep-1',
        level: JlptLevel.n4,
        questionCount: 4,
        types: {JlptQuestionType.reading},
      ),
    );
    expect(exam.questions, hasLength(4));
    for (final question in exam.questions) {
      expect(question.type, JlptQuestionType.reading);
      expect(question.correctAnswer, isNot(question.expression));
      expect(question.choices, hasLength(4));
      expect(question.choices.toSet(), hasLength(4));
    }
  });

  test('cloze-only exams use the stored subtitle line', () async {
    final exam = await service.generate(
      const JlptExamConfig(
        scopeType: JlptScopeType.episode,
        scopeId: 'ep-1',
        level: JlptLevel.n4,
        questionCount: 4,
        types: {JlptQuestionType.cloze},
      ),
    );
    expect(exam.questions, hasLength(4));
    for (final question in exam.questions) {
      expect(question.type, JlptQuestionType.cloze);
      expect(question.prompt, contains('［…］'));
      expect(question.sourceSentence, contains(question.expression));
      expect(question.choices, contains(question.expression));
    }
  });

  test('reports a clear error when the level has no words', () async {
    await expectLater(
      service.generate(
        const JlptExamConfig(
          scopeType: JlptScopeType.episode,
          scopeId: 'ep-1',
          level: JlptLevel.n1,
          questionCount: 10,
        ),
      ),
      throwsA(isA<JlptExamException>()),
    );
  });
}

const _words = <String, String>{
  '映画': 'えいが',
  '見る': 'みる',
  '友達': 'ともだち',
  '新しい': 'あたらしい',
  '日本語': 'にほんご',
  '勉強': 'べんきょう',
};

const _distractors = <String, ({String reading, String definition})>{
  '旅行': (reading: 'りょこう', definition: 'travel'),
  '料理': (reading: 'りょうり', definition: 'cooking'),
  '天気': (reading: 'てんき', definition: 'weather'),
  '病院': (reading: 'びょういん', definition: 'hospital'),
  '図書館': (reading: 'としょかん', definition: 'library'),
  '会社': (reading: 'かいしゃ', definition: 'company'),
  '電車': (reading: 'でんしゃ', definition: 'train'),
  '音楽': (reading: 'おんがく', definition: 'music'),
};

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
  final terms = <DictTermsCompanion>[
    for (final entry in _words.entries)
      DictTermsCompanion.insert(
        sourceId: 'dict-1',
        expression: entry.key,
        reading: Value(entry.value),
        definitionTags: const Value('jlpt-n4'),
        termTags: const Value('jlpt-n4'),
        glossaryJson: jsonEncode(['definition of ${entry.key}']),
      ),
    for (final entry in _distractors.entries)
      DictTermsCompanion.insert(
        sourceId: 'dict-1',
        expression: entry.key,
        reading: Value(entry.value.reading),
        definitionTags: const Value('jlpt-n4'),
        termTags: const Value('jlpt-n4'),
        glossaryJson: jsonEncode([entry.value.definition]),
      ),
  ];
  await database.batch((batch) {
    batch.insertAll(database.dictTerms, terms);
  });
}
