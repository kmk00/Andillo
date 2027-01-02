import 'dart:convert';
import 'dart:math';

import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/dictionary/models.dart';
import 'package:andillo/core/settings/settings_repository.dart';
import 'package:andillo/features/jlpt/domain/jlpt_models.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final Provider<JlptRepository> jlptRepositoryProvider =
    Provider<JlptRepository>(
      (ref) => JlptRepository(ref.watch(appDatabaseProvider)),
    );

class JlptRepository {
  JlptRepository(this._db);

  final AppDatabase _db;

  Future<JlptScopeStats?> getEpisodeStats(String episodeId) async {
    final row = await (_db.select(
      _db.jlptEpisodeStats,
    )..where((table) => table.episodeId.equals(episodeId))).getSingleOrNull();
    return row == null ? null : _episodeStatsFromRow(row);
  }

  Future<JlptScopeStats?> getShowStats(String showId) async {
    final row = await (_db.select(
      _db.jlptShowStats,
    )..where((table) => table.showId.equals(showId))).getSingleOrNull();
    return row == null ? null : _showStatsFromRow(row);
  }

  Future<void> saveEpisodeStats({
    required JlptScopeStats stats,
    required List<JlptWordStats> words,
    String? trackId,
  }) async {
    await _db.transaction(() async {
      await (_db.delete(
        _db.jlptEpisodeWords,
      )..where((table) => table.episodeId.equals(stats.scopeId))).go();
      if (words.isNotEmpty) {
        await _db.batch((batch) {
          batch.insertAll(_db.jlptEpisodeWords, [
            for (final word in words)
              JlptEpisodeWordsCompanion.insert(
                episodeId: stats.scopeId,
                expression: word.expression,
                reading: Value(word.reading),
                level: Value(word.level?.difficulty),
                occurrences: Value(word.occurrences),
                exampleSentence: Value(word.exampleSentence),
                exampleSurface: Value(word.exampleSurface),
              ),
          ]);
        });
      }
      await _db
          .into(_db.jlptEpisodeStats)
          .insertOnConflictUpdate(
            JlptEpisodeStatsCompanion.insert(
              episodeId: stats.scopeId,
              showId: await _showIdForEpisode(stats.scopeId),
              trackId: Value(trackId),
              computedAt: stats.computedAt.millisecondsSinceEpoch,
              difficultyScore: stats.difficultyScore,
              difficultyLabel: stats.difficultyLabel.name,
              totalUnique: stats.totalUnique,
              knownUnique: stats.knownUnique,
              totalOccurrences: stats.totalOccurrences,
              levelsJson: stats.levelsJson(),
            ),
          );
    });
  }

  Future<void> saveShowStats(JlptScopeStats stats) async {
    await _db
        .into(_db.jlptShowStats)
        .insertOnConflictUpdate(
          JlptShowStatsCompanion.insert(
            showId: stats.scopeId,
            computedAt: stats.computedAt.millisecondsSinceEpoch,
            difficultyScore: stats.difficultyScore,
            difficultyLabel: stats.difficultyLabel.name,
            totalUnique: stats.totalUnique,
            knownUnique: stats.knownUnique,
            totalOccurrences: stats.totalOccurrences,
            episodeCount: stats.episodeCount,
            levelsJson: stats.levelsJson(),
          ),
        );
  }

  Future<void> deleteEpisodeStats(String episodeId) async {
    await (_db.delete(
      _db.jlptEpisodeStats,
    )..where((table) => table.episodeId.equals(episodeId))).go();
  }

  Future<void> deleteShowStats(String showId) async {
    await (_db.delete(
      _db.jlptShowStats,
    )..where((table) => table.showId.equals(showId))).go();
  }

  Future<int> episodeStatsCount(String showId) async {
    final row = await _db
        .customSelect(
          'SELECT COUNT(*) AS count FROM jlpt_episode_stats WHERE show_id = ?',
          variables: [Variable.withString(showId)],
        )
        .getSingle();
    return row.read<int>('count');
  }

  Future<List<JlptWordStats>> getEpisodeWords(
    String episodeId, {
    JlptLevel? level,
    bool? known,
  }) async {
    final query = _db.select(_db.jlptEpisodeWords)
      ..where((table) => table.episodeId.equals(episodeId));
    if (level == null) {
      // Caller may still want unclassified words; no filter is the default.
    } else {
      query.where((table) => table.level.equals(level.difficulty));
    }
    final rows = await query.get();
    final knownSet = await getKnownExpressions();
    final words = [
      for (final row in rows)
        JlptWordStats(
          expression: row.expression,
          reading: row.reading,
          level: JlptLevel.fromDifficulty(row.level),
          occurrences: row.occurrences,
          known: knownSet.contains(row.expression),
          exampleSentence: row.exampleSentence,
          exampleSurface: row.exampleSurface,
        ),
    ];
    return _filterKnown(words, known);
  }

  Future<List<JlptWordStats>> getShowWords(
    String showId, {
    JlptLevel? level,
    bool? known,
  }) async {
    final where = <String>['e.show_id = ?'];
    final variables = <Variable<Object>>[Variable.withString(showId)];
    if (level != null) {
      where.add('w.level = ?');
      variables.add(Variable.withInt(level.difficulty));
    }
    final rows = await _db.customSelect('''
SELECT
  w.expression AS expression,
  MAX(w.reading) AS reading,
  MAX(w.level) AS level,
  SUM(w.occurrences) AS occurrences,
  MAX(w.example_sentence) AS example_sentence,
  MAX(w.example_surface) AS example_surface,
  EXISTS(
    SELECT 1 FROM known_words k WHERE k.expression = w.expression
  ) AS known
FROM jlpt_episode_words w
JOIN library_episodes e ON e.id = w.episode_id
WHERE ${where.join(' AND ')}
GROUP BY w.expression
ORDER BY occurrences DESC, expression ASC
''', variables: variables).get();
    final words = [
      for (final row in rows)
        JlptWordStats(
          expression: row.read<String>('expression'),
          reading: row.readNullable<String>('reading'),
          level: JlptLevel.fromDifficulty(row.readNullable<int>('level')),
          occurrences: row.read<int>('occurrences'),
          known: row.read<int>('known') == 1,
          exampleSentence: row.readNullable<String>('example_sentence'),
          exampleSurface: row.readNullable<String>('example_surface'),
        ),
    ];
    return _filterKnown(words, known);
  }

  Future<Set<String>> getKnownExpressions() async {
    final rows = await _db.select(_db.knownWords).get();
    return rows.map((row) => row.expression).toSet();
  }

  /// Dictionary terms for the given expressions from enabled sources.
  Future<Map<String, JlptTerm>> getTermsForExpressions(
    Iterable<String> expressions,
  ) async {
    final values = expressions
        .map((expression) => expression.trim())
        .where((expression) => expression.isNotEmpty)
        .toSet()
        .toList(growable: false);
    final result = <String, JlptTerm>{};
    for (var start = 0; start < values.length; start += 400) {
      final end = min(start + 400, values.length);
      final chunk = values.sublist(start, end);
      final placeholders = List.filled(chunk.length, '?').join(', ');
      final rows = await _db.customSelect('''
SELECT
  t.expression AS expression,
  t.reading AS reading,
  t.definition_tags AS definition_tags,
  t.rules AS rules,
  t.term_tags AS term_tags,
  t.glossary_json AS glossary_json,
  t.score AS score,
  s.name AS source_name,
  s.priority AS priority
FROM dict_terms t
JOIN dictionary_sources s ON s.id = t.source_id
WHERE s.enabled = 1 AND t.expression IN ($placeholders)
ORDER BY s.priority ASC, t.score DESC
''', variables: chunk.map(Variable.withString).toList()).get();
      for (final row in rows) {
        final term = _termFromRow(row);
        if (term == null) {
          continue;
        }
        final existing = result[term.expression];
        if (existing == null || _betterTerm(term, existing)) {
          result[term.expression] = term;
        }
      }
    }
    return result;
  }

  /// Random dictionary terms at [level] used as exam distractors.
  Future<List<JlptTerm>> getRandomTermsAtLevel(
    JlptLevel level, {
    int limit = 5000,
    Random? random,
  }) async {
    final tag = level.label.toLowerCase();
    final rows = await _db
        .customSelect(
          '''
SELECT
  t.expression AS expression,
  t.reading AS reading,
  t.definition_tags AS definition_tags,
  t.rules AS rules,
  t.term_tags AS term_tags,
  t.glossary_json AS glossary_json,
  t.score AS score,
  s.name AS source_name,
  s.priority AS priority
FROM dict_terms t
JOIN dictionary_sources s ON s.id = t.source_id
WHERE s.enabled = 1
  AND (
    lower(t.definition_tags) LIKE ?
    OR lower(t.term_tags) LIKE ?
  )
ORDER BY s.priority ASC, t.score DESC
LIMIT ?
''',
          variables: [
            Variable.withString('%$tag%'),
            Variable.withString('%$tag%'),
            Variable.withInt(limit),
          ],
        )
        .get();
    final terms = <String, JlptTerm>{};
    for (final row in rows) {
      final term = _termFromRow(row);
      if (term == null || term.level != level) {
        continue;
      }
      final existing = terms[term.expression];
      if (existing == null || _betterTerm(term, existing)) {
        terms[term.expression] = term;
      }
    }
    final list = terms.values.toList(growable: false);
    return list..shuffle(random ?? Random());
  }

  Future<String> _showIdForEpisode(String episodeId) async {
    final row = await (_db.select(
      _db.libraryEpisodes,
    )..where((table) => table.id.equals(episodeId))).getSingle();
    return row.showId;
  }

  JlptTerm? _termFromRow(QueryRow row) {
    final expression = row.read<String>('expression');
    final glossary = parseGlossaryJson(row.read<String>('glossary_json'));
    final definition = glossaryDefinitionText(glossary);
    if (definition.isEmpty) {
      return null;
    }
    final tags = <String>[
      ..._splitTags(row.readNullable<String>('definition_tags')),
      ..._splitTags(row.readNullable<String>('rules')),
      ..._splitTags(row.readNullable<String>('term_tags')),
    ];
    return JlptTerm(
      expression: expression,
      reading: row.readNullable<String>('reading'),
      level: JlptLevel.fromTags(tags),
      definition: _firstSentence(definition),
      sourceName: row.read<String>('source_name'),
      score: row.read<int>('score'),
      priority: row.read<int>('priority'),
      tags: tags,
    );
  }

  static bool _betterTerm(JlptTerm candidate, JlptTerm existing) {
    if (candidate.priority != existing.priority) {
      return candidate.priority < existing.priority;
    }
    if (candidate.score != existing.score) {
      return candidate.score > existing.score;
    }
    return !existing.hasDefinition && candidate.hasDefinition;
  }

  static List<JlptWordStats> _filterKnown(
    List<JlptWordStats> words,
    bool? known,
  ) {
    if (known == null) {
      return words;
    }
    return words.where((word) => word.known == known).toList(growable: false);
  }

  static List<String> _splitTags(String? raw) {
    if (raw == null || raw.isEmpty) {
      return const [];
    }
    return raw
        .split(',')
        .map((tag) => tag.trim())
        .where((tag) => tag.isNotEmpty)
        .toList(growable: false);
  }

  static String _firstSentence(String text) {
    final line = text
        .split('\n')
        .map((part) => part.trim())
        .firstWhere((part) => part.isNotEmpty, orElse: () => '');
    return line.length <= 160 ? line : '${line.substring(0, 157)}…';
  }

  JlptScopeStats _episodeStatsFromRow(JlptEpisodeStatsRow row) {
    return JlptScopeStats(
      scopeType: JlptScopeType.episode,
      scopeId: row.episodeId,
      computedAt: DateTime.fromMillisecondsSinceEpoch(row.computedAt),
      difficultyScore: row.difficultyScore,
      difficultyLabel: _label(row.difficultyLabel),
      totalUnique: row.totalUnique,
      knownUnique: row.knownUnique,
      totalOccurrences: row.totalOccurrences,
      episodeCount: 1,
      levels: JlptScopeStats.levelsFromJson(row.levelsJson),
    );
  }

  JlptScopeStats _showStatsFromRow(JlptShowStatsRow row) {
    return JlptScopeStats(
      scopeType: JlptScopeType.show,
      scopeId: row.showId,
      computedAt: DateTime.fromMillisecondsSinceEpoch(row.computedAt),
      difficultyScore: row.difficultyScore,
      difficultyLabel: _label(row.difficultyLabel),
      totalUnique: row.totalUnique,
      knownUnique: row.knownUnique,
      totalOccurrences: row.totalOccurrences,
      episodeCount: row.episodeCount,
      levels: JlptScopeStats.levelsFromJson(row.levelsJson),
    );
  }

  static JlptDifficultyLabel _label(String raw) {
    return JlptDifficultyLabel.values.firstWhere(
      (label) => label.name == raw,
      orElse: () => JlptDifficultyLabel.moderate,
    );
  }

  static String encodeLevels(List<JlptLevelBreakdown> levels) =>
      jsonEncode(levels.map((level) => level.toJson()).toList());
}
