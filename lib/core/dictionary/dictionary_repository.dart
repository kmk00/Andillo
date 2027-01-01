import 'dart:convert';

import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/dictionary/models.dart';
import 'package:andillo/core/settings/settings_repository.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

final Provider<DictionaryRepository> dictionaryRepositoryProvider =
    Provider<DictionaryRepository>(
      (ref) => DictionaryRepository(ref.watch(appDatabaseProvider)),
    );

class DictionaryRepository {
  DictionaryRepository(this._db, {Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  final AppDatabase _db;
  final Uuid _uuid;

  Future<List<DictionarySource>> getSources() async {
    final rows = await (_db.select(
      _db.dictionarySources,
    )..orderBy([(table) => OrderingTerm.asc(table.priority)])).get();
    return rows.map(_sourceFromRow).toList(growable: false);
  }

  Future<void> setEnabled(String id, {required bool enabled}) async {
    await (_db.update(_db.dictionarySources)
          ..where((table) => table.id.equals(id)))
        .write(DictionarySourcesCompanion(enabled: Value(enabled)));
  }

  Future<void> setPriority(String id, {required int priority}) async {
    await (_db.update(_db.dictionarySources)
          ..where((table) => table.id.equals(id)))
        .write(DictionarySourcesCompanion(priority: Value(priority)));
  }

  /// Moves a source up (negative delta) or down (positive delta) by swapping
  /// priorities with its neighbour.
  Future<void> moveSource(String id, {required int delta}) async {
    if (delta == 0) {
      return;
    }
    final rows = await (_db.select(
      _db.dictionarySources,
    )..orderBy([(table) => OrderingTerm.asc(table.priority)])).get();
    final index = rows.indexWhere((row) => row.id == id);
    final target = index + delta;
    if (index == -1 || target < 0 || target >= rows.length) {
      return;
    }
    final current = rows[index];
    final other = rows[target];
    await _db.transaction(() async {
      await (_db.update(_db.dictionarySources)
            ..where((table) => table.id.equals(current.id)))
          .write(DictionarySourcesCompanion(priority: Value(other.priority)));
      await (_db.update(_db.dictionarySources)
            ..where((table) => table.id.equals(other.id)))
          .write(DictionarySourcesCompanion(priority: Value(current.priority)));
    });
  }

  Future<void> deleteSource(String id) async {
    await (_db.delete(
      _db.dictionarySources,
    )..where((table) => table.id.equals(id))).go();
  }

  Future<Set<String>> getExpressions(Set<String> sourceIds) async {
    if (sourceIds.isEmpty) {
      return const {};
    }
    final rows =
        await (_db.selectOnly(_db.dictTerms)
              ..addColumns([_db.dictTerms.expression])
              ..where(_db.dictTerms.sourceId.isIn(sourceIds)))
            .get();
    return rows
        .map((row) => row.read<String>(_db.dictTerms.expression))
        .whereType<String>()
        .toSet();
  }

  /// Maps every known expression and reading to a [DictionaryPos] bitmask.
  ///
  /// Entries without part-of-speech rules keep mask `0`; they remain valid for
  /// direct surface matches but are rejected when a deinflection rule requires
  /// a specific part of speech.
  Future<Map<String, int>> getLookupFormMasks(Set<String> sourceIds) async {
    if (sourceIds.isEmpty) {
      return const {};
    }
    final rows =
        await (_db.selectOnly(_db.dictTerms)
              ..addColumns([
                _db.dictTerms.expression,
                _db.dictTerms.reading,
                _db.dictTerms.rules,
              ])
              ..where(_db.dictTerms.sourceId.isIn(sourceIds)))
            .get();
    final masks = <String, int>{};
    for (final row in rows) {
      final expression = row.rawData.readNullable<String>(
        'dict_terms.expression',
      );
      if (expression == null || expression.isEmpty) {
        continue;
      }
      final mask = DictionaryPos.maskForRuleCsv(
        row.rawData.readNullable<String>('dict_terms.rules'),
      );
      masks[expression] = (masks[expression] ?? 0) | mask;
      final reading = row.rawData.readNullable<String>('dict_terms.reading');
      if (reading != null && reading.isNotEmpty && reading != expression) {
        masks[reading] = (masks[reading] ?? 0) | mask;
      }
    }
    return masks;
  }

  Future<Map<String, List<DictTermRow>>> getTermsForExpressions(
    Iterable<String> expressions,
    Set<String> sourceIds,
  ) async {
    final values = expressions.toSet().toList(growable: false);
    final result = <String, List<DictTermRow>>{};
    for (var start = 0; start < values.length; start += 500) {
      final end = (start + 500).clamp(0, values.length);
      final chunk = values.sublist(start, end);
      final rows =
          await (_db.select(_db.dictTerms)..where(
                (table) =>
                    table.expression.isIn(chunk) &
                    table.sourceId.isIn(sourceIds),
              ))
              .get();
      for (final row in rows) {
        result.putIfAbsent(row.expression, () => []).add(row);
      }
    }
    return result;
  }

  /// Rows whose expression or reading matches any of [forms].
  ///
  /// Kana input (e.g. `ごはん` or `おかえりなさい`) should resolve to kanji
  /// dictionary entries through their readings, not just entries whose written
  /// expression is kana.
  Future<Map<String, List<DictTermRow>>> getTermsForForms(
    Iterable<String> forms,
    Set<String> sourceIds,
  ) async {
    final values = forms.toSet().toList(growable: false);
    final result = <String, List<DictTermRow>>{};
    for (var start = 0; start < values.length; start += 200) {
      final end = (start + 200).clamp(0, values.length);
      final chunk = values.sublist(start, end);
      final chunkSet = chunk.toSet();
      final rows =
          await (_db.select(_db.dictTerms)..where(
                (table) =>
                    (table.expression.isIn(chunk) | table.reading.isIn(chunk)) &
                    table.sourceId.isIn(sourceIds),
              ))
              .get();
      for (final row in rows) {
        if (chunkSet.contains(row.expression)) {
          result.putIfAbsent(row.expression, () => []).add(row);
        }
        final reading = row.reading;
        if (reading != null &&
            reading != row.expression &&
            chunkSet.contains(reading)) {
          result.putIfAbsent(reading, () => []).add(row);
        }
      }
    }
    return result;
  }

  Future<List<DictKanjiRow>> getKanjiFor(
    Iterable<String> characters,
    Set<String> sourceIds,
  ) async {
    final values = characters.toSet().toList(growable: false);
    if (values.isEmpty || sourceIds.isEmpty) {
      return const [];
    }
    final result = <DictKanjiRow>[];
    for (var start = 0; start < values.length; start += 500) {
      final end = (start + 500).clamp(0, values.length);
      final chunk = values.sublist(start, end);
      result.addAll(
        await (_db.select(_db.dictKanji)..where(
              (table) =>
                  table.character.isIn(chunk) & table.sourceId.isIn(sourceIds),
            ))
            .get(),
      );
    }
    return result;
  }

  Future<Set<String>> getKnownExpressions() async {
    final rows = await _db.select(_db.knownWords).get();
    return rows.map((row) => row.expression).toSet();
  }

  Future<void> markKnown({
    required String expression,
    String? reading,
    String source = 'manual',
  }) async {
    await _db
        .into(_db.knownWords)
        .insert(
          KnownWordsCompanion.insert(
            id: _uuid.v4(),
            expression: expression,
            reading: Value(reading),
            source: Value(source),
            createdAt: DateTime.now().millisecondsSinceEpoch,
          ),
          mode: InsertMode.insertOrIgnore,
        );
  }

  Future<void> unmarkKnown(String expression) async {
    await (_db.delete(
      _db.knownWords,
    )..where((table) => table.expression.equals(expression))).go();
  }

  DictionarySource _sourceFromRow(DictionarySourceRow row) {
    final meta = _jsonMap(row.metaJson);
    return DictionarySource(
      id: row.id,
      name: row.name,
      formatVersion: row.formatVersion,
      revision: row.revision,
      priority: row.priority,
      enabled: row.enabled,
      termCount: row.termCount,
      kanjiCount: row.kanjiCount,
      importedAt: DateTime.fromMillisecondsSinceEpoch(row.importedAt),
      attribution: meta['attribution'] as String?,
      description: meta['description'] as String?,
      frequencyMode: meta['frequencyMode'] as String?,
      metadata: meta,
    );
  }

  static Map<String, dynamic> _jsonMap(String? raw) {
    if (raw == null) {
      return const {};
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
    } on FormatException {
      // Ignore malformed source metadata.
    }
    return const {};
  }
}
