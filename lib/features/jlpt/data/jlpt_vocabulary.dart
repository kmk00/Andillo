import 'dart:convert';

import 'package:andillo/features/jlpt/domain/jlpt_models.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final FutureProvider<JlptVocabulary> jlptVocabularyProvider =
    FutureProvider<JlptVocabulary>((ref) => JlptVocabulary.load());

/// Expression/reading -> JLPT level fallback for dictionaries without tags.
class JlptVocabulary {
  JlptVocabulary._(this._byExpression, this._byReading);

  factory JlptVocabulary.fromJsonString(String raw) {
    final decoded = jsonDecode(raw);
    final entries = decoded is Map ? decoded['entries'] : decoded;
    final byExpression = <String, int>{};
    final readingLevels = <String, Set<int>>{};
    if (entries is List) {
      for (final item in entries) {
        if (item is! Map) {
          continue;
        }
        final expression = _normalize('${item['expression'] ?? ''}');
        if (expression.isEmpty) {
          continue;
        }
        final level = (item['level'] as num?)?.toInt();
        if (level == null || level < 1 || level > 5) {
          continue;
        }
        final existing = byExpression[expression];
        if (existing == null || level < existing) {
          byExpression[expression] = level;
        }
        final reading = _normalize('${item['reading'] ?? ''}');
        if (reading.isNotEmpty) {
          readingLevels.putIfAbsent(reading, () => <int>{}).add(level);
        }
      }
    }
    final byReading = <String, int>{};
    for (final entry in readingLevels.entries) {
      if (entry.value.length == 1) {
        byReading[entry.key] = entry.value.first;
      }
    }
    return JlptVocabulary._(byExpression, byReading);
  }

  final Map<String, int> _byExpression;
  final Map<String, int> _byReading;

  static const assetPath = 'assets/jlpt/jlpt_words.json';

  static Future<JlptVocabulary> load({AssetBundle? bundle}) async {
    final raw = await (bundle ?? rootBundle).loadString(assetPath);
    return JlptVocabulary.fromJsonString(raw);
  }

  /// Dictionary tags win; then the exact expression; then an unambiguous
  /// reading.
  JlptLevel? resolve({
    required String expression,
    String? reading,
    Iterable<String> tags = const [],
  }) {
    final tagged = JlptLevel.fromTags(tags);
    if (tagged != null) {
      return tagged;
    }
    final clean = _normalize(expression);
    final byExpression = _byExpression[clean];
    if (byExpression != null) {
      return JlptLevel.fromDifficulty(byExpression);
    }
    if (reading != null) {
      final byReadingLevel = _byReading[_normalize(reading)];
      if (byReadingLevel != null) {
        return JlptLevel.fromDifficulty(byReadingLevel);
      }
    }
    return null;
  }

  static String _normalize(String value) {
    return value
        .trim()
        .replaceFirst(RegExp('^[～~]'), '')
        .replaceFirst(RegExp(r'[～~]$'), '')
        .trim();
  }

  /// Used by tests and diagnostics.
  Map<String, int> get expressionLevels => Map.unmodifiable(_byExpression);
}
