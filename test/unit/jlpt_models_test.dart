import 'package:andillo/features/jlpt/domain/jlpt_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('JLPT tags', () {
    test('parses common tag spellings', () {
      expect(JlptLevel.fromTag('jlpt-n5'), JlptLevel.n5);
      expect(JlptLevel.fromTag('JLPT N4'), JlptLevel.n4);
      expect(JlptLevel.fromTag('jlpt_n3'), JlptLevel.n3);
      expect(JlptLevel.fromTag('n2'), JlptLevel.n2);
      expect(JlptLevel.fromTag('N1'), JlptLevel.n1);
      expect(JlptLevel.fromTag('common'), isNull);
      expect(JlptLevel.fromTag('n6'), isNull);
    });

    test('picks the easiest level when several tags match', () {
      expect(JlptLevel.fromTags(['jlpt-n1', 'jlpt-n5', 'n3']), JlptLevel.n5);
    });

    test('maps difficulty back to levels', () {
      expect(JlptLevel.fromDifficulty(1), JlptLevel.n5);
      expect(JlptLevel.fromDifficulty(5), JlptLevel.n1);
      expect(JlptLevel.fromDifficulty(null), isNull);
      expect(JlptLevel.fromDifficulty(9), isNull);
    });
  });

  group('JLPT statistics', () {
    JlptWordStats word(
      String expression,
      JlptLevel? level, {
      bool known = false,
      int occurrences = 1,
    }) {
      return JlptWordStats(
        expression: expression,
        level: level,
        occurrences: occurrences,
        known: known,
      );
    }

    test('computes totals, coverage and level breakdown', () {
      final stats = JlptStatsCalculator.compute(
        scopeType: JlptScopeType.episode,
        scopeId: 'ep-1',
        episodeCount: 1,
        words: [
          word('猫', JlptLevel.n5, known: true, occurrences: 3),
          word('映画', JlptLevel.n4, known: true),
          word('日本語', JlptLevel.n3),
          word('曖昧', JlptLevel.n2),
          word('齟齬', JlptLevel.n1),
          word('マイナー', null),
        ],
      );
      expect(stats.totalUnique, 6);
      expect(stats.knownUnique, 2);
      expect(stats.totalOccurrences, 8);
      expect(stats.knownCoverage, closeTo(2 / 6, 0.0001));
      expect(stats.breakdown(JlptLevel.n5).uniqueWords, 1);
      expect(stats.breakdown(JlptLevel.n5).knownWords, 1);
      expect(stats.breakdown(JlptLevel.n4).coverage, 1);
      expect(stats.breakdown(JlptLevel.n3).coverage, 0);
      expect(stats.breakdown(null).uniqueWords, 1);
      expect(stats.breakdown(JlptLevel.n1).occurrences, 1);
      expect(stats.levelsJson(), contains('"level":1'));
      expect(JlptScopeStats.levelsFromJson(stats.levelsJson()), hasLength(6));
    });

    test('difficulty rises with harder and unknown vocabulary', () {
      final easy = JlptStatsCalculator.difficulty([
        word('猫', JlptLevel.n5, known: true),
        word('犬', JlptLevel.n5, known: true),
      ]);
      final hard = JlptStatsCalculator.difficulty([
        word('齟齬', JlptLevel.n1),
        word('曖昧', JlptLevel.n2),
      ]);
      expect(easy, lessThan(hard));
      expect(hard, inInclusiveRange(1, 5));
    });

    test('maps score to labels', () {
      expect(JlptDifficultyLabel.fromScore(1.2), JlptDifficultyLabel.beginner);
      expect(JlptDifficultyLabel.fromScore(2.2), JlptDifficultyLabel.easy);
      expect(JlptDifficultyLabel.fromScore(3.2), JlptDifficultyLabel.moderate);
      expect(JlptDifficultyLabel.fromScore(4), JlptDifficultyLabel.hard);
      expect(JlptDifficultyLabel.fromScore(4.8), JlptDifficultyLabel.expert);
    });
  });
}
