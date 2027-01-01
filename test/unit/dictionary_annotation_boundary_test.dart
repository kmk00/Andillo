import 'dart:convert';
import 'dart:io';

import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/dictionary/deinflector.dart';
import 'package:andillo/core/dictionary/dictionary_repository.dart';
import 'package:andillo/core/dictionary/dictionary_service.dart';
import 'package:andillo/core/dictionary/models.dart';
import 'package:andillo/core/dictionary/yomitan_importer.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fixtures.dart';

void main() {
  late AppDatabase database;
  late DictionaryService service;

  setUp(() async {
    database = AppDatabase.memory();
    final repository = DictionaryRepository(database);
    service = DictionaryService(
      repository,
      Deinflector.fromJson(
        jsonDecode(File('assets/dictionary/deinflect.json').readAsStringSync())
            as Map<String, dynamic>,
      ),
    );
    await YomitanImporter(database).importZip(File(miniDictionaryFixture));
    await service.refresh();
  });

  tearDown(() async {
    await database.close();
  });

  void expectConsistentTokens(AnnotatedLine line) {
    expect(line.tokens.map((token) => token.text).join(), line.text);
    var offset = 0;
    for (final token in line.tokens) {
      expect(token.start, offset);
      expect(token.end, offset + token.text.length);
      offset = token.end;
      final match = token.match;
      if (match == null) {
        continue;
      }
      // The hover box and the popup headword must refer to exactly the
      // rendered token, not to a shifted or longer substring.
      expect(match.surface, token.text);
      expect(match.start, token.start);
      expect(match.end, token.end);
      expect(
        match.surface,
        isNot(matches(RegExp(r'[、。，．！？!?;；:：]+$'))),
        reason: 'lookup token swallowed trailing punctuation: ${token.text}',
      );
    }
  }

  test('keeps punctuation outside lookup tokens', () async {
    final line = await service.annotate('映画。');
    expectConsistentTokens(line);
    expect(line.tokens.map((token) => token.text), ['映画', '。']);
    expect(line.tokens.first.match!.matchedForm, '映画');
  });

  test(
    'annotates ambiguous everyday sentences without swallowing tails',
    () async {
      const sentences = [
        '友達と映画を見ました。',
        '猫が走る。',
        '日本語を勉強します。',
        '新しい映画を見ました。',
        '美しい猫。',
        '映画を見て、猫と走った。',
      ];
      for (final sentence in sentences) {
        final line = await service.annotate(sentence);
        expectConsistentTokens(line);
      }
    },
  );

  test('keeps a trailing particle out of a greedy match', () async {
    final line = await service.annotate('映画な');
    expectConsistentTokens(line);
    expect(line.tokens.map((token) => token.text), ['映画', 'な']);
    expect(line.tokens.first.match!.matchedForm, '映画');
  });

  test('matches kana input through dictionary readings', () async {
    final line = await service.annotate('えいが');
    expectConsistentTokens(line);
    expect(line.tokens, hasLength(1));
    expect(line.tokens.single.text, 'えいが');
    expect(line.tokens.single.match!.entries.first.expression, '映画');
    expect(line.tokens.single.match!.reading, 'えいが');
  });

  test('deinflects kana verbs through readings and part of speech', () async {
    final cooked = await service.annotate('たべて');
    expectConsistentTokens(cooked);
    expect(cooked.tokens, hasLength(1));
    expect(cooked.tokens.single.match!.entries.first.expression, '食べる');

    final ran = await service.annotate('はしります');
    expectConsistentTokens(ran);
    expect(ran.tokens, hasLength(1));
    expect(ran.tokens.single.text, 'はしります');
    expect(ran.tokens.single.match!.entries.first.expression, '走る');

    final watched = await service.annotate('みました');
    expectConsistentTokens(watched);
    expect(watched.tokens.single.match!.entries.first.expression, '見る');
  });
}
