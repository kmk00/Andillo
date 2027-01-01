import 'dart:math';

import 'package:andillo/features/quiz/domain/quiz_models.dart';

/// Stable content identity used to avoid asking the same question twice in
/// later quizzes for the same episode. Choices and explanations are ignored so
/// regenerated questions still match their earlier counterparts.
String quizQuestionFingerprint(QuizQuestion question) {
  final parts = <String>[
    question.type.name,
    normalizeQuizText(question.sourceText),
  ];
  final targetWord = question.targetWord?.trim();
  if (targetWord != null && targetWord.isNotEmpty) {
    parts.add('w:${normalizeQuizText(targetWord)}');
  }
  final targetKanji = question.targetKanji?.trim();
  if (targetKanji != null && targetKanji.isNotEmpty) {
    parts.add('k:${normalizeQuizText(targetKanji)}');
  }
  if (question.type == QuizQuestionType.trueFalse) {
    final statement = question.displayText?.trim();
    if (statement != null && statement.isNotEmpty) {
      parts.add('s:${normalizeQuizText(statement)}');
    }
  }
  return parts.join('|');
}

/// Pure helpers for grading free-form answers and extracting keywords from
/// reference translations. They intentionally stay language-agnostic enough
/// for English, Polish and Japanese answers; the UI still lets the learner
/// self-grade so synonyms never block progress.

const _stopWords = <String>{
  // English
  'the', 'a', 'an', 'and', 'or', 'but', 'to', 'of', 'in', 'on', 'at', 'for',
  'with', 'from', 'by', 'as', 'is', 'are', 'was', 'were', 'be', 'been', 'being',
  'am', 'it', 'its', 'this', 'that', 'these', 'those', 'i', 'you', 'he', 'she',
  'we', 'they', 'me', 'him', 'her', 'us', 'them', 'my', 'your', 'his', 'our',
  'their', 'do', 'does', 'did', 'have', 'has', 'had', 'will', 'would', 'can',
  'could', 'should', 'not', 'no', 'so', 'if', 'then', 'there', 'here', 'what',
  'who', 'when', 'where', 'why', 'how', 'very', 'just', 'about', 'into', 'out',
  'up', 'down', 'over', 'under', 'again', 'also', 'too', 'some', 'any', 'all',
  // Polish (diacritics are folded by normalizeQuizText)
  'nie', 'tak', 'sie', 'jest', 'sa', 'byc', 'byl', 'byla', 'bylo', 'byli',
  'byly', 'ten', 'ta', 'te', 'jako', 'oraz', 'albo', 'lub', 'czy', 'ale',
  'jednak', 'ze', 'zeby', 'aby', 'bo', 'poniewaz', 'dlatego', 'wiec', 'na',
  'od', 'po', 'za', 'pod', 'nad', 'przy', 'w', 'z', 'u', 'o',
  'jak', 'co', 'kto', 'gdzie', 'kiedy', 'dlaczego', 'mnie', 'mi', 'ci', 'cie',
  'go', 'mu', 'jej', 'je', 'ich', 'im', 'moj', 'moja', 'moje', 'twoj',
  'twoja', 'twoje', 'nasz', 'nasza', 'nasze', 'wasz', 'wasza', 'wasze', 'tym',
  'tego', 'tej', 'temu', 'ktory', 'ktora', 'ktore', 'ktorych', 'jestem',
  'jestes', 'jestesmy', 'prosze',
};

String normalizeQuizText(String value) {
  final buffer = StringBuffer();
  var lastSpace = true;
  for (final rune in value.toLowerCase().runes) {
    final char = String.fromCharCode(rune);
    final mapped = _diacritics[char] ?? char;
    final isWord = RegExp(r'[\p{L}\p{N}]', unicode: true).hasMatch(mapped);
    if (isWord) {
      buffer.write(mapped);
      lastSpace = false;
    } else if (!lastSpace) {
      buffer.write(' ');
      lastSpace = true;
    }
  }
  return buffer.toString().trim();
}

const _diacritics = <String, String>{
  'ą': 'a',
  'ć': 'c',
  'ę': 'e',
  'ł': 'l',
  'ń': 'n',
  'ó': 'o',
  'ś': 's',
  'ź': 'z',
  'ż': 'z',
  'á': 'a',
  'à': 'a',
  'â': 'a',
  'ä': 'a',
  'ã': 'a',
  'é': 'e',
  'è': 'e',
  'ê': 'e',
  'ë': 'e',
  'í': 'i',
  'ì': 'i',
  'î': 'i',
  'ï': 'i',
  'ò': 'o',
  'ô': 'o',
  'ö': 'o',
  'õ': 'o',
  'ú': 'u',
  'ù': 'u',
  'û': 'u',
  'ü': 'u',
  'ñ': 'n',
  'ç': 'c',
};

/// Extracts meaningful keywords from a reference translation/answer.
List<String> extractQuizKeywords(String reference, {int limit = 16}) {
  final normalized = normalizeQuizText(reference);
  if (normalized.isEmpty) {
    return const [];
  }
  final seen = <String>{};
  final result = <String>[];
  for (final token in normalized.split(' ')) {
    final clean = token.trim();
    if (clean.isEmpty || seen.contains(clean)) {
      continue;
    }
    // Keep CJK tokens even when short; skip short Latin stop words.
    final isCjk = RegExp(r'[\u3040-\u30ff\u3400-\u9fff]').hasMatch(clean);
    if (!isCjk && (clean.length < 3 || _stopWords.contains(clean))) {
      continue;
    }
    seen.add(clean);
    result.add(clean);
    if (result.length >= limit) {
      break;
    }
  }
  return result;
}

class QuizFreeScore {
  const QuizFreeScore({
    required this.suggestedCorrect,
    required this.matchedKeywords,
    required this.totalKeywords,
  });

  final bool suggestedCorrect;
  final int matchedKeywords;
  final int totalKeywords;
}

/// Heuristic suggestion shown after a free-form answer is submitted. It is
/// deliberately forgiving because the learner confirms the final grade.
QuizFreeScore scoreFreeResponse(String response, List<String> keywords) {
  final normalizedResponse = normalizeQuizText(response);
  if (normalizedResponse.isEmpty || keywords.isEmpty) {
    return QuizFreeScore(
      suggestedCorrect: normalizedResponse.isNotEmpty && keywords.isEmpty,
      matchedKeywords: 0,
      totalKeywords: keywords.length,
    );
  }
  final responseTokens = normalizedResponse.split(' ').toSet();
  var matched = 0;
  for (final keyword in keywords) {
    final clean = normalizeQuizText(keyword);
    if (clean.isEmpty) {
      continue;
    }
    if (responseTokens.contains(clean) || normalizedResponse.contains(clean)) {
      matched++;
    }
  }
  final requiredMatches = keywords.length <= 2
      ? 1
      : max(1, (keywords.length * 0.34).ceil());
  return QuizFreeScore(
    suggestedCorrect: matched >= requiredMatches,
    matchedKeywords: matched,
    totalKeywords: keywords.length,
  );
}

/// Joins up to [limit] non-empty glosses for a compact reference answer.
String buildQuizGlossReference(
  Iterable<({String expression, String? definition})> words, {
  int limit = 8,
}) {
  final lines = <String>[];
  final seen = <String>{};
  for (final word in words) {
    final definition = word.definition?.trim();
    if (definition == null || definition.isEmpty) {
      continue;
    }
    final expression = word.expression.trim();
    if (expression.isEmpty || !seen.add(expression)) {
      continue;
    }
    lines.add('$expression — $definition');
    if (lines.length >= limit) {
      break;
    }
  }
  return lines.join('\n');
}
