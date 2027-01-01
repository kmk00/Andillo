import 'package:andillo/core/dictionary/models.dart';
import 'package:andillo/features/quiz/domain/quiz_scoring.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('normalizeQuizText lowercases, strips diacritics and punctuation', () {
    expect(normalizeQuizText('Zażółć gęślą jaźń!'), 'zazolc gesla jazn');
    expect(normalizeQuizText('  Hello,   WORLD!! '), 'hello world');
    expect(normalizeQuizText('映画を見る。'), '映画を見る');
    expect(normalizeQuizText('   '), '');
  });

  test('extractQuizKeywords removes stop words and duplicates', () {
    final keywords = extractQuizKeywords(
      'The cat is on the table and the dog, cat!',
    );
    expect(keywords, ['cat', 'table', 'dog']);
    expect(extractQuizKeywords(''), isEmpty);
    expect(extractQuizKeywords('映画を見る', limit: 4), ['映画を見る']);
  });

  test('scoreFreeResponse matches keywords leniently', () {
    final matched = scoreFreeResponse('cat table', ['cat', 'table', 'dog']);
    expect(matched.matchedKeywords, 2);
    expect(matched.totalKeywords, 3);
    expect(matched.suggestedCorrect, isTrue);

    final missed = scoreFreeResponse('something else', ['cat', 'table', 'dog']);
    expect(missed.matchedKeywords, 0);
    expect(missed.suggestedCorrect, isFalse);

    final empty = scoreFreeResponse('', ['cat']);
    expect(empty.suggestedCorrect, isFalse);
    expect(empty.matchedKeywords, 0);

    final noKeywords = scoreFreeResponse('anything', const []);
    expect(noKeywords.suggestedCorrect, isTrue);
    expect(noKeywords.matchedKeywords, 0);
  });

  test('buildQuizGlossReference skips empty definitions and deduplicates', () {
    final reference = buildQuizGlossReference([
      (expression: '映画', definition: 'movie'),
      (expression: '映画', definition: 'movie again'),
      (expression: '見る', definition: '   '),
      (expression: '友達', definition: 'friend'),
    ]);
    expect(reference, '映画 — movie\n友達 — friend');
  });

  test(
    'glossaryDefinitionText ignores part-of-speech and example metadata',
    () {
      final nodes = parseGlossaryJson(
        '[{"type":"structured-content","content":[{"tag":"div", '
        '"data":{"content":"sense-group"},"content":['
        '{"tag":"span","data":{"class":"tag","content":"part-of-speech-info"}, '
        '"content":"noun"},'
        '{"tag":"div","data":{"content":"sense"},"content":['
        '{"tag":"ul","data":{"content":"glossary"},"content":['
        '{"tag":"li","content":"younger sister"}, '
        '{"tag":"li","content":"little sister"}]}, '
        '{"tag":"div","data":{"content":"extra-info"},"content":"example"}]}]}]}]',
      );
      expect(glossaryDefinitionText(nodes), 'younger sister; little sister');
      expect(glossaryDefinitionText(const [GlossaryText('movie')]), 'movie');
    },
  );
}
