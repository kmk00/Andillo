import 'dart:convert';

import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/dictionary/models.dart';
import 'package:andillo/core/settings/settings_repository.dart';
import 'package:andillo/features/quiz/domain/quiz_models.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

final Provider<QuizRepository> quizRepositoryProvider =
    Provider<QuizRepository>(
      (ref) => QuizRepository(ref.watch(appDatabaseProvider)),
    );

class QuizRepository {
  QuizRepository(this._db, {Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  final AppDatabase _db;
  final Uuid _uuid;

  Future<void> saveQuiz(Quiz quiz) async {
    final configJson = quiz.config.toJson();
    await _db
        .into(_db.quizzes)
        .insertOnConflictUpdate(
          QuizzesCompanion.insert(
            id: quiz.id,
            showId: quiz.showId,
            episodeId: quiz.episodeId,
            createdAt: quiz.createdAt.millisecondsSinceEpoch,
            levelsJson: jsonEncode(configJson['levels']),
            typesJson: jsonEncode(configJson['types']),
            questionCount: quiz.config.questionCount,
            subtitleOffsetMs: Value(quiz.config.subtitleOffsetMs),
            audioTrack: Value(quiz.config.audioTrackIndex),
            questionsJson: jsonEncode([
              for (final question in quiz.questions) question.toJson(),
            ]),
            sourceTrackId: Value(
              quiz.sourceTrackId ?? quiz.config.subtitleTrackId,
            ),
          ),
        );
  }

  Future<Quiz?> getQuiz(String id) async {
    final row = await (_db.select(
      _db.quizzes,
    )..where((table) => table.id.equals(id))).getSingleOrNull();
    return row == null ? null : _quizFromRow(row);
  }

  Future<List<QuizHistoryEntry>> listForEpisode(String episodeId) async {
    final rows =
        await (_db.select(_db.quizzes)
              ..where((table) => table.episodeId.equals(episodeId))
              ..orderBy([
                (table) => OrderingTerm.desc(table.createdAt),
                (table) => OrderingTerm.asc(table.id),
              ]))
            .get();
    final entries = <QuizHistoryEntry>[];
    for (final row in rows) {
      entries.add(
        QuizHistoryEntry(
          quiz: _quizFromRow(row),
          attempts: await getAttempts(row.id),
        ),
      );
    }
    return entries;
  }

  Future<void> deleteQuiz(String id) async {
    await (_db.delete(_db.quizzes)..where((table) => table.id.equals(id))).go();
  }

  Future<List<QuizAttempt>> getAttempts(String quizId) async {
    final rows =
        await (_db.select(_db.quizAttempts)
              ..where((table) => table.quizId.equals(quizId))
              ..orderBy([
                (table) => OrderingTerm.desc(table.completedAt),
                (table) => OrderingTerm.asc(table.id),
              ]))
            .get();
    return rows.map(_attemptFromRow).toList(growable: false);
  }

  Future<QuizAttempt> saveAttempt({
    required String quizId,
    required List<QuizAnswer> answers,
    required DateTime startedAt,
    DateTime? completedAt,
    int elapsedMs = 0,
  }) async {
    final quiz = await (_db.select(
      _db.quizzes,
    )..where((table) => table.id.equals(quizId))).getSingleOrNull();
    if (quiz == null) {
      throw StateError('Quiz $quizId does not exist');
    }
    final completed = completedAt ?? DateTime.now();
    final id = _uuid.v4();
    final score = answers.where((answer) => answer.correct).length;
    final total = answers.length;
    await _db
        .into(_db.quizAttempts)
        .insert(
          QuizAttemptsCompanion.insert(
            id: id,
            quizId: quizId,
            startedAt: startedAt.millisecondsSinceEpoch,
            completedAt: completed.millisecondsSinceEpoch,
            score: score,
            total: total,
            elapsedMs: Value(elapsedMs),
            answersJson: jsonEncode([
              for (final answer in answers) answer.toJson(),
            ]),
          ),
        );
    return QuizAttempt(
      id: id,
      quizId: quizId,
      startedAt: startedAt,
      completedAt: completed,
      answers: List.unmodifiable(answers),
      elapsedMs: elapsedMs,
    );
  }

  Future<Map<String, QuizKanji>> getKanji(Iterable<String> characters) async {
    final values = characters
        .map((character) => character.trim())
        .where((character) => character.isNotEmpty)
        .toSet()
        .toList(growable: false);
    if (values.isEmpty) {
      return const {};
    }
    final best = <String, ({int priority, QuizKanji kanji})>{};
    for (var start = 0; start < values.length; start += 400) {
      final end = values.length < start + 400 ? values.length : start + 400;
      final chunk = values.sublist(start, end);
      final placeholders = List.filled(chunk.length, '?').join(', ');
      final rows = await _db.customSelect('''
SELECT
  k.character AS character,
  k.onyomi_json AS onyomi_json,
  k.kunyomi_json AS kunyomi_json,
  k.meanings_json AS meanings_json,
  s.priority AS priority
FROM dict_kanji k
JOIN dictionary_sources s ON s.id = k.source_id
WHERE s.enabled = 1 AND k.character IN ($placeholders)
ORDER BY s.priority ASC
''', variables: chunk.map(Variable.withString).toList()).get();
      for (final row in rows) {
        final character = row.read<String>('character');
        final candidate = (
          priority: row.read<int>('priority'),
          kanji: QuizKanji(
            character: character,
            meanings: _decodeStringList(
              row.readNullable<String>('meanings_json'),
            ),
            onyomi: _decodeStringList(row.readNullable<String>('onyomi_json')),
            kunyomi: _decodeStringList(
              row.readNullable<String>('kunyomi_json'),
            ),
          ),
        );
        final existing = best[character];
        if (existing == null || _betterKanji(candidate, existing)) {
          best[character] = candidate;
        }
      }
    }
    final missing = [
      for (final character in values)
        if (!(best[character]?.kanji.hasMeaning ?? false)) character,
    ];
    if (missing.isNotEmpty) {
      final fallback = await _kanjiFromTerms(missing);
      for (final entry in fallback.entries) {
        final existing = best[entry.key];
        if (existing == null || !existing.kanji.hasMeaning) {
          best[entry.key] = (
            priority: existing?.priority ?? 1000000,
            kanji: entry.value,
          );
        }
      }
    }
    return {for (final entry in best.entries) entry.key: entry.value.kanji};
  }

  /// Jitendex-style dictionaries ship terms without a kanji bank. For those
  /// installs, derive a kanji's meaning from its single-character dictionary
  /// entries (e.g. 山 -> やま "mountain") so kanji questions remain usable.
  Future<Map<String, QuizKanji>> _kanjiFromTerms(
    List<String> characters,
  ) async {
    final result = <String, QuizKanji>{};
    for (var start = 0; start < characters.length; start += 400) {
      final end = characters.length < start + 400
          ? characters.length
          : start + 400;
      final chunk = characters.sublist(start, end);
      final placeholders = List.filled(chunk.length, '?').join(', ');
      final rows = await _db.customSelect('''
SELECT
  t.expression AS character,
  t.reading AS reading,
  t.glossary_json AS glossary_json,
  s.priority AS priority,
  t.score AS score
FROM dict_terms t
JOIN dictionary_sources s ON s.id = t.source_id
WHERE s.enabled = 1 AND t.expression IN ($placeholders)
ORDER BY s.priority ASC, t.score DESC
''', variables: chunk.map(Variable.withString).toList()).get();
      for (final row in rows) {
        final character = row.read<String>('character');
        if (result.containsKey(character)) {
          continue;
        }
        final definition = glossaryDefinitionText(
          parseGlossaryJson(row.readNullable<String>('glossary_json')),
        );
        final meanings = _splitMeanings(definition);
        if (meanings.isEmpty) {
          continue;
        }
        final reading = row.readNullable<String>('reading')?.trim();
        result[character] = QuizKanji(
          character: character,
          meanings: meanings,
          kunyomi: reading == null || reading.isEmpty ? const [] : [reading],
        );
      }
    }
    return result;
  }

  static List<String> _splitMeanings(String definition) {
    final seen = <String>{};
    final meanings = <String>[];
    for (final part in definition.split(RegExp(r'\s*;\s*|\n+'))) {
      final trimmed = part.trim();
      if (trimmed.isEmpty ||
          trimmed.length > 80 ||
          trimmed.contains(RegExp('[→⟶]'))) {
        continue;
      }
      final key = trimmed.toLowerCase();
      if (seen.add(key)) {
        meanings.add(trimmed);
        if (meanings.length >= 6) {
          break;
        }
      }
    }
    return meanings;
  }

  Future<List<QuizKanji>> randomKanji({int limit = 500}) async {
    if (limit <= 0) {
      return const [];
    }
    final rows = await _db
        .customSelect(
          '''
SELECT DISTINCT k.character AS character
FROM dict_kanji k
JOIN dictionary_sources s ON s.id = k.source_id
WHERE s.enabled = 1
ORDER BY RANDOM()
LIMIT ?
''',
          variables: [Variable.withInt(limit)],
        )
        .get();
    final characters = [for (final row in rows) row.read<String>('character')];
    final kanji = await getKanji(characters);
    final result = <QuizKanji>[
      for (final character in characters)
        if (kanji[character] != null && kanji[character]!.hasMeaning)
          kanji[character]!,
    ];
    if (result.length >= limit) {
      return result;
    }
    final existingCharacters = {for (final kanji in result) kanji.character};
    final needed = limit - result.length;
    final fallbackRows = await _db
        .customSelect(
          '''
SELECT DISTINCT t.expression AS character
FROM dict_terms t
JOIN dictionary_sources s ON s.id = t.source_id
WHERE s.enabled = 1 AND length(t.expression) = 1
ORDER BY RANDOM()
LIMIT ?
''',
          variables: [Variable.withInt(needed * 3 + 50)],
        )
        .get();
    final fallbackCharacters = <String>[];
    for (final row in fallbackRows) {
      final character = row.read<String>('character');
      if (_isKanjiCharacter(character) &&
          !existingCharacters.contains(character) &&
          !fallbackCharacters.contains(character)) {
        fallbackCharacters.add(character);
        if (fallbackCharacters.length >= needed) {
          break;
        }
      }
    }
    if (fallbackCharacters.isEmpty) {
      return result;
    }
    final fallbackKanji = await getKanji(fallbackCharacters);
    for (final character in fallbackCharacters) {
      final entry = fallbackKanji[character];
      if (entry != null && entry.hasMeaning) {
        result.add(entry);
        if (result.length >= limit) {
          break;
        }
      }
    }
    return result;
  }

  static bool _isKanjiCharacter(String character) {
    if (character.length != 1) {
      return false;
    }
    final rune = character.runes.first;
    return rune >= 0x3400 && rune <= 0x9FFF;
  }

  Quiz _quizFromRow(QuizRow row) {
    return Quiz(
      id: row.id,
      showId: row.showId,
      episodeId: row.episodeId,
      createdAt: DateTime.fromMillisecondsSinceEpoch(row.createdAt),
      config: QuizConfig.fromJson({
        'levels': _decodeStringList(row.levelsJson),
        'types': _decodeStringList(row.typesJson),
        'questionCount': row.questionCount,
        'subtitleOffsetMs': row.subtitleOffsetMs,
        'audioTrackIndex': row.audioTrack,
        'subtitleTrackId': row.sourceTrackId,
      }),
      questions: _decodeQuestions(row.questionsJson),
      sourceTrackId: row.sourceTrackId,
    );
  }

  QuizAttempt _attemptFromRow(QuizAttemptRow row) {
    return QuizAttempt(
      id: row.id,
      quizId: row.quizId,
      startedAt: DateTime.fromMillisecondsSinceEpoch(row.startedAt),
      completedAt: DateTime.fromMillisecondsSinceEpoch(row.completedAt),
      answers: _decodeAnswers(row.answersJson),
      elapsedMs: row.elapsedMs,
    );
  }

  static bool _betterKanji(
    ({int priority, QuizKanji kanji}) candidate,
    ({int priority, QuizKanji kanji}) existing,
  ) {
    if (candidate.kanji.hasMeaning != existing.kanji.hasMeaning) {
      return candidate.kanji.hasMeaning;
    }
    if (candidate.priority != existing.priority) {
      return candidate.priority < existing.priority;
    }
    return candidate.kanji.meanings.length > existing.kanji.meanings.length;
  }

  static List<String> _decodeStringList(String? raw) {
    if (raw == null || raw.isEmpty) {
      return const [];
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded.whereType<String>().toList(growable: false);
      }
    } on FormatException {
      // Ignore malformed JSON and fall back to an empty list.
    }
    return const [];
  }

  static List<QuizQuestion> _decodeQuestions(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        return const [];
      }
      final questions = <QuizQuestion>[];
      for (final item in decoded) {
        if (item is! Map<String, dynamic>) {
          continue;
        }
        try {
          questions.add(QuizQuestion.fromJson(item));
        } on Object catch (_) {
          // Skip malformed question entries.
        }
      }
      return questions;
    } on Object catch (_) {
      return const [];
    }
  }

  static List<QuizAnswer> _decodeAnswers(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        return const [];
      }
      final answers = <QuizAnswer>[];
      for (final item in decoded) {
        if (item is! Map<String, dynamic>) {
          continue;
        }
        try {
          answers.add(QuizAnswer.fromJson(item));
        } on Object catch (_) {
          // Skip malformed answer entries.
        }
      }
      return answers;
    } on Object catch (_) {
      return const [];
    }
  }
}
