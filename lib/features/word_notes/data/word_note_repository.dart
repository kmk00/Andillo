import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/settings/settings_repository.dart';
import 'package:andillo/features/word_notes/domain/word_note_models.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

final Provider<WordNoteRepository> wordNoteRepositoryProvider =
    Provider<WordNoteRepository>(
      (ref) => WordNoteRepository(ref.watch(appDatabaseProvider)),
    );

/// Stores notes linked to a dictionary expression.
///
/// Word notes are independent from mined notes/cards; the lookup key is the
/// normalized expression. Backups and cloud sync copy the whole SQLite file,
/// so this table is included automatically.
class WordNoteRepository {
  WordNoteRepository(this._db, {Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  final AppDatabase _db;
  final Uuid _uuid;

  Future<List<WordNote>> listForExpression(
    String expression, {
    int limit = 50,
  }) async {
    final clean = expression.trim();
    if (clean.isEmpty) {
      return const [];
    }
    final rows =
        await (_db.select(_db.wordNotes)
              ..where((table) => table.expression.equals(clean))
              ..orderBy([
                (table) => OrderingTerm.desc(table.updatedAt),
                (table) => OrderingTerm.desc(table.createdAt),
              ])
              ..limit(limit))
            .get();
    return rows.map(_toModel).toList(growable: false);
  }

  Future<int> countForExpression(String expression) async {
    final clean = expression.trim();
    if (clean.isEmpty) {
      return 0;
    }
    final row = await _db
        .customSelect(
          'SELECT COUNT(*) AS note_count FROM word_notes WHERE expression = ?',
          variables: [Variable.withString(clean)],
        )
        .getSingle();
    return row.read<int>('note_count');
  }

  /// Expressions that already have at least one note.
  ///
  /// Used by the script view to mark mined words and filter unmined lines.
  Future<Set<String>> expressionsWithNotes() async {
    final rows = await _db.select(_db.wordNotes).get();
    return {
      for (final row in rows)
        if (row.expression.trim().isNotEmpty) row.expression.trim(),
    };
  }

  Future<WordNote?> getById(String id) async {
    final row = await (_db.select(
      _db.wordNotes,
    )..where((table) => table.id.equals(id))).getSingleOrNull();
    return row == null ? null : _toModel(row);
  }

  Future<String> create(WordNoteInput input) async {
    final expression = input.expression.trim();
    final body = input.body.trim();
    if (expression.isEmpty || body.isEmpty) {
      throw ArgumentError('Expression and body are required');
    }
    final id = _uuid.v4();
    final now = DateTime.now().millisecondsSinceEpoch;
    await _db
        .into(_db.wordNotes)
        .insert(
          WordNotesCompanion.insert(
            id: id,
            expression: expression,
            body: body,
            reading: Value(_nullable(input.reading)),
            dictionarySource: Value(_nullable(input.dictionarySource)),
            title: Value(_nullable(input.title)),
            origin: Value(input.origin.value),
            aiAction: Value(_nullable(input.aiAction)),
            aiProfileId: Value(_nullable(input.aiProfileId)),
            aiContext: Value(_nullable(input.aiContext)),
            createdAt: now,
            updatedAt: now,
          ),
        );
    return id;
  }

  Future<void> update(String id, WordNoteInput input) async {
    final body = input.body.trim();
    if (body.isEmpty) {
      throw ArgumentError('Body is required');
    }
    await (_db.update(
      _db.wordNotes,
    )..where((table) => table.id.equals(id))).write(
      WordNotesCompanion(
        expression: Value(input.expression.trim()),
        reading: Value(_nullable(input.reading)),
        dictionarySource: Value(_nullable(input.dictionarySource)),
        title: Value(_nullable(input.title)),
        body: Value(body),
        origin: Value(input.origin.value),
        aiAction: Value(_nullable(input.aiAction)),
        aiProfileId: Value(_nullable(input.aiProfileId)),
        aiContext: Value(_nullable(input.aiContext)),
        updatedAt: Value(DateTime.now().millisecondsSinceEpoch),
      ),
    );
  }

  Future<void> appendBody(String id, String extra) async {
    final existing = await getById(id);
    if (existing == null) {
      return;
    }
    final addition = extra.trim();
    if (addition.isEmpty) {
      return;
    }
    final body = existing.body.trim().isEmpty
        ? addition
        : '${existing.body.trimRight()}\n\n---\n\n$addition';
    await (_db.update(
      _db.wordNotes,
    )..where((table) => table.id.equals(id))).write(
      WordNotesCompanion(
        body: Value(body),
        updatedAt: Value(DateTime.now().millisecondsSinceEpoch),
      ),
    );
  }

  Future<void> replaceBody(String id, String body) async {
    final clean = body.trim();
    if (clean.isEmpty) {
      throw ArgumentError('Body is required');
    }
    await (_db.update(
      _db.wordNotes,
    )..where((table) => table.id.equals(id))).write(
      WordNotesCompanion(
        body: Value(clean),
        updatedAt: Value(DateTime.now().millisecondsSinceEpoch),
      ),
    );
  }

  Future<void> delete(String id) async {
    await (_db.delete(
      _db.wordNotes,
    )..where((table) => table.id.equals(id))).go();
  }

  /// Finds an AI note created by the same action for the same word.
  ///
  /// Used to offer replace/append/cancel instead of silently creating
  /// duplicates.
  Future<WordNote?> findAiDuplicate({
    required String expression,
    String? aiAction,
  }) async {
    final clean = expression.trim();
    if (clean.isEmpty) {
      return null;
    }
    final query = _db.select(_db.wordNotes)
      ..where((table) {
        var predicate =
            table.expression.equals(clean) &
            table.origin.equals(WordNoteOrigin.ai.value);
        if (aiAction != null) {
          predicate = predicate & table.aiAction.equals(aiAction);
        }
        return predicate;
      })
      ..orderBy([(table) => OrderingTerm.desc(table.updatedAt)])
      ..limit(1);
    final row = await query.getSingleOrNull();
    return row == null ? null : _toModel(row);
  }

  Future<List<String>> searchExpressions({
    required String query,
    int limit = 20,
  }) async {
    final term = query.trim();
    if (term.isEmpty) {
      return const [];
    }
    final rows = await _db
        .customSelect(
          'SELECT DISTINCT expression FROM word_notes '
          'WHERE expression LIKE ? OR reading LIKE ? OR body LIKE ? '
          'ORDER BY updated_at DESC LIMIT ?',
          variables: [
            Variable.withString('%$term%'),
            Variable.withString('%$term%'),
            Variable.withString('%$term%'),
            Variable.withInt(limit),
          ],
        )
        .get();
    return rows
        .map((row) => row.read<String>('expression'))
        .toList(growable: false);
  }

  WordNote _toModel(WordNoteRow row) {
    return WordNote(
      id: row.id,
      expression: row.expression,
      reading: row.reading,
      dictionarySource: row.dictionarySource,
      title: row.title,
      body: row.body,
      origin: WordNoteOrigin.fromValue(row.origin),
      aiAction: row.aiAction,
      aiProfileId: row.aiProfileId,
      aiContext: row.aiContext,
      createdAt: DateTime.fromMillisecondsSinceEpoch(row.createdAt),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(row.updatedAt),
    );
  }

  static String? _nullable(String? value) {
    final clean = value?.trim();
    return clean == null || clean.isEmpty ? null : clean;
  }
}
