import 'dart:convert';

/// JLPT levels ordered from easiest (N5) to hardest (N1).
enum JlptLevel {
  n5('N5', 1),
  n4('N4', 2),
  n3('N3', 3),
  n2('N2', 4),
  n1('N1', 5);

  JlptLevel(this.label, this.difficulty);

  /// Display label, e.g. `N5`.
  final String label;

  /// Difficulty weight used by the difficulty model (N5 = 1, N1 = 5).
  final int difficulty;

  static JlptLevel? fromDifficulty(int? value) {
    if (value == null) {
      return null;
    }
    for (final level in values) {
      if (level.difficulty == value) {
        return level;
      }
    }
    return null;
  }

  static final List<RegExp> _tagPatterns = [
    RegExp(r'jlpt[\s_:\-/]*n\s*([1-5])', caseSensitive: false),
    RegExp(r'^n\s*([1-5])$', caseSensitive: false),
    RegExp(r'^jlpt([1-5])$', caseSensitive: false),
  ];

  /// Parses tags such as `jlpt-n5`, `JLPT N5`, `jlpt_n4` or `n3`.
  static JlptLevel? fromTag(String tag) {
    final clean = tag.trim();
    if (clean.isEmpty) {
      return null;
    }
    for (final pattern in _tagPatterns) {
      final match = pattern.firstMatch(clean);
      if (match != null) {
        final number = int.tryParse(match.group(1)!);
        if (number != null && number >= 1 && number <= 5) {
          return fromDifficulty(6 - number);
        }
      }
    }
    return null;
  }

  /// Returns the easiest level found in [tags], or null when none match.
  static JlptLevel? fromTags(Iterable<String> tags) {
    JlptLevel? best;
    for (final tag in tags) {
      final level = fromTag(tag);
      if (level != null &&
          (best == null || level.difficulty < best.difficulty)) {
        best = level;
      }
    }
    return best;
  }
}

enum JlptDifficultyLabel {
  beginner,
  easy,
  moderate,
  hard,
  expert;

  static JlptDifficultyLabel fromScore(double score) {
    if (score < 1.8) {
      return beginner;
    }
    if (score < 2.6) {
      return easy;
    }
    if (score < 3.4) {
      return moderate;
    }
    if (score < 4.2) {
      return hard;
    }
    return expert;
  }
}

enum JlptScopeType { episode, show }

class JlptWordStats {
  const JlptWordStats({
    required this.expression,
    required this.occurrences,
    required this.known,
    this.reading,
    this.level,
    this.exampleSentence,
    this.exampleSurface,
  });

  final String expression;
  final String? reading;
  final JlptLevel? level;
  final int occurrences;
  final bool known;
  final String? exampleSentence;

  /// Inflected surface that appears in [exampleSentence].
  final String? exampleSurface;

  JlptWordStats copyWith({
    String? expression,
    String? reading,
    JlptLevel? level,
    int? occurrences,
    bool? known,
    String? exampleSentence,
    String? exampleSurface,
  }) {
    return JlptWordStats(
      expression: expression ?? this.expression,
      reading: reading ?? this.reading,
      level: level ?? this.level,
      occurrences: occurrences ?? this.occurrences,
      known: known ?? this.known,
      exampleSentence: exampleSentence ?? this.exampleSentence,
      exampleSurface: exampleSurface ?? this.exampleSurface,
    );
  }
}

/// A dictionary term prepared for JLPT stats and exam questions.
class JlptTerm {
  const JlptTerm({
    required this.expression,
    this.reading,
    this.level,
    this.definition,
    this.sourceName = '',
    this.score = 0,
    this.priority = 0,
    this.tags = const [],
  });

  final String expression;
  final String? reading;
  final JlptLevel? level;
  final String? definition;
  final String sourceName;
  final int score;
  final int priority;
  final List<String> tags;

  bool get hasDefinition => definition != null && definition!.isNotEmpty;
  bool get hasReading =>
      reading != null && reading!.isNotEmpty && reading != expression;
}

class JlptLevelBreakdown {
  JlptLevelBreakdown({
    required this.level,
    required this.uniqueWords,
    required this.knownWords,
    required this.occurrences,
  });

  factory JlptLevelBreakdown.fromJson(Map<String, dynamic> json) {
    return JlptLevelBreakdown(
      level: JlptLevel.fromDifficulty(json['level'] as int?),
      uniqueWords: (json['unique'] as num?)?.toInt() ?? 0,
      knownWords: (json['known'] as num?)?.toInt() ?? 0,
      occurrences: (json['occurrences'] as num?)?.toInt() ?? 0,
    );
  }

  /// Null means words without a JLPT tag.
  final JlptLevel? level;
  final int uniqueWords;
  final int knownWords;
  final int occurrences;

  int get unknownWords => (uniqueWords - knownWords).clamp(0, uniqueWords);

  double get coverage => uniqueWords == 0 ? 0 : knownWords / uniqueWords;

  double shareOf(int totalUnique) =>
      totalUnique == 0 ? 0 : uniqueWords / totalUnique;

  Map<String, dynamic> toJson() => {
    'level': level?.difficulty,
    'unique': uniqueWords,
    'known': knownWords,
    'occurrences': occurrences,
  };
}

class JlptScopeStats {
  const JlptScopeStats({
    required this.scopeType,
    required this.scopeId,
    required this.computedAt,
    required this.difficultyScore,
    required this.difficultyLabel,
    required this.totalUnique,
    required this.knownUnique,
    required this.totalOccurrences,
    required this.episodeCount,
    required this.levels,
  });

  final JlptScopeType scopeType;
  final String scopeId;
  final DateTime computedAt;
  final double difficultyScore;
  final JlptDifficultyLabel difficultyLabel;
  final int totalUnique;
  final int knownUnique;
  final int totalOccurrences;
  final int episodeCount;
  final List<JlptLevelBreakdown> levels;

  double get knownCoverage => totalUnique == 0 ? 0 : knownUnique / totalUnique;

  JlptLevelBreakdown breakdown(JlptLevel? level) {
    for (final item in levels) {
      if (item.level == level) {
        return item;
      }
    }
    return JlptLevelBreakdown(
      level: level,
      uniqueWords: 0,
      knownWords: 0,
      occurrences: 0,
    );
  }

  String levelsJson() =>
      jsonEncode(levels.map((level) => level.toJson()).toList());

  static List<JlptLevelBreakdown> levelsFromJson(String? raw) {
    if (raw == null || raw.isEmpty) {
      return const [];
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        return const [];
      }
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(
            (item) =>
                JlptLevelBreakdown.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList(growable: false);
    } on FormatException {
      return const [];
    }
  }
}

/// Pure calculations shared by the repository, the UI and tests.
class JlptStatsCalculator {
  const JlptStatsCalculator._();

  static const double unclassifiedDifficulty = 5;

  static JlptScopeStats compute({
    required JlptScopeType scopeType,
    required String scopeId,
    required List<JlptWordStats> words,
    required int episodeCount,
    DateTime? computedAt,
  }) {
    final uniqueByLevel = <JlptLevel?, int>{};
    final knownByLevel = <JlptLevel?, int>{};
    final occurrencesByLevel = <JlptLevel?, int>{};

    for (final word in words) {
      uniqueByLevel[word.level] = (uniqueByLevel[word.level] ?? 0) + 1;
      if (word.known) {
        knownByLevel[word.level] = (knownByLevel[word.level] ?? 0) + 1;
      }
      occurrencesByLevel[word.level] =
          (occurrencesByLevel[word.level] ?? 0) + word.occurrences;
    }

    final levels = <JlptLevelBreakdown>[
      for (final level in [...JlptLevel.values, null])
        JlptLevelBreakdown(
          level: level,
          uniqueWords: uniqueByLevel[level] ?? 0,
          knownWords: knownByLevel[level] ?? 0,
          occurrences: occurrencesByLevel[level] ?? 0,
        ),
    ];

    final knownUnique = words.where((word) => word.known).length;
    final occurrences = words.fold<int>(
      0,
      (sum, word) => sum + word.occurrences,
    );
    final score = difficulty(words);
    return JlptScopeStats(
      scopeType: scopeType,
      scopeId: scopeId,
      computedAt: computedAt ?? DateTime.now(),
      difficultyScore: score,
      difficultyLabel: JlptDifficultyLabel.fromScore(score),
      totalUnique: words.length,
      knownUnique: knownUnique,
      totalOccurrences: occurrences,
      episodeCount: episodeCount,
      levels: levels,
    );
  }

  /// Weighted average JLPT difficulty with an unknown-word penalty.
  static double difficulty(List<JlptWordStats> words) {
    if (words.isEmpty) {
      return 1;
    }
    var weighted = 0.0;
    var unknown = 0;
    for (final word in words) {
      weighted += word.level?.difficulty ?? unclassifiedDifficulty;
      if (!word.known) {
        unknown++;
      }
    }
    final base = weighted / words.length;
    final penalty = (unknown / words.length) * 1.2;
    return (base + penalty).clamp(1.0, 5.0);
  }
}
