import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/settings/settings_repository.dart';
import 'package:andillo/features/ai/domain/ai_models.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final Provider<AiContextRepository> aiContextRepositoryProvider =
    Provider<AiContextRepository>(
      (ref) => AiContextRepository(ref.watch(appDatabaseProvider)),
    );

/// Retrieves a small, local slice of the user's own notes related to the
/// current line. It never sends the whole collection to the AI provider.
class AiContextRepository {
  AiContextRepository(this._db);

  final AppDatabase _db;

  static final _japaneseRun = RegExp(r'[\u3040-\u30ff\u4e00-\u9fff々ー]{2,}');

  Future<List<AiRelatedNote>> findRelatedNotes({
    required AiContext context,
    int limit = 5,
  }) async {
    if (limit <= 0) {
      return const [];
    }
    final terms = _searchTerms(context);
    if (terms.isEmpty) {
      return const [];
    }
    final where = <String>[];
    final variables = <Variable<Object>>[];
    for (final term in terms) {
      where.add(
        '(n.expression LIKE ? OR n.reading LIKE ? OR n.sentence LIKE ?)',
      );
      variables
        ..add(Variable.withString('%$term%'))
        ..add(Variable.withString('%$term%'))
        ..add(Variable.withString('%$term%'));
    }
    variables.add(Variable.withInt(limit * 6));
    final rows = await _db.customSelect('''
SELECT n.id, n.expression, n.reading, n.sentence, n.translation,
  n.source_title, d.path AS deck_path,
  (SELECT GROUP_CONCAT(t.name, ',') FROM note_tags nt
    JOIN tags t ON t.id = nt.tag_id WHERE nt.note_id = n.id) AS tags,
  (SELECT GROUP_CONCAT(c.state, ',') FROM cards c
    WHERE c.note_id = n.id) AS states
FROM notes n
JOIN decks d ON d.id = n.deck_id
WHERE ${where.join(' OR ')}
ORDER BY n.updated_at DESC
LIMIT ?
''', variables: variables).get();

    final seen = <String>{};
    final notes = <AiRelatedNote>[];
    for (final row in await _wordNoteRows(terms, limit)) {
      final expression = row.read<String>('expression');
      final body = row.read<String>('body');
      final title = row.read<String?>('title');
      final key = 'word-note\u0000$expression\u0000$body';
      if (!seen.add(key)) {
        continue;
      }
      notes.add(
        AiRelatedNote(
          expression: expression,
          reading: row.read<String?>('reading'),
          sentence: _truncate(
            title == null || title.trim().isEmpty ? body : '$title\n$body',
            280,
          ),
          tags: const ['word_note'],
          sourceTitle: 'Word note',
          state: 'word_note',
        ),
      );
      if (notes.length >= limit) {
        return notes;
      }
    }
    for (final row in rows) {
      final id = row.read<String>('id');
      if (!seen.add(id)) {
        continue;
      }
      final tags = (row.read<String?>('tags') ?? '')
          .split(',')
          .where((tag) => tag.trim().isNotEmpty)
          .toList(growable: false);
      final states = (row.read<String?>('states') ?? '')
          .split(',')
          .where((state) => state.trim().isNotEmpty)
          .toSet();
      notes.add(
        AiRelatedNote(
          expression: row.read<String>('expression'),
          reading: row.read<String?>('reading'),
          sentence: _truncate(row.read<String>('sentence'), 240),
          translation: _truncateOrNull(row.read<String?>('translation'), 160),
          tags: tags,
          sourceTitle: row.read<String?>('source_title'),
          deckName: row.read<String>('deck_path').replaceAll('::', ' › '),
          state: _stateLabel(states),
        ),
      );
      if (notes.length >= limit) {
        break;
      }
    }
    return notes;
  }

  Future<List<QueryRow>> _wordNoteRows(List<String> terms, int limit) {
    final where = <String>[];
    final variables = <Variable<Object>>[];
    for (final term in terms) {
      where.add('(w.expression LIKE ? OR w.reading LIKE ? OR w.body LIKE ?)');
      variables
        ..add(Variable.withString('%$term%'))
        ..add(Variable.withString('%$term%'))
        ..add(Variable.withString('%$term%'));
    }
    variables.add(Variable.withInt(limit * 4));
    return _db
        .customSelect(
          'SELECT w.expression, w.reading, w.title, w.body FROM word_notes w '
          'WHERE ${where.join(' OR ')} ORDER BY w.updated_at DESC LIMIT ?',
          variables: variables,
        )
        .get();
  }

  List<String> _searchTerms(AiContext context) {
    final terms = <String>[];
    final word = context.selectedWord;
    if (word != null) {
      terms
        ..add(word.expression)
        ..add(word.matchedForm);
      if (word.reading != null) {
        terms.add(word.reading!);
      }
    }
    final runs =
        _japaneseRun
            .allMatches(context.currentLine.text)
            .map((match) => match.group(0)!)
            .toList()
          ..sort((a, b) => b.length.compareTo(a.length));
    terms.addAll(runs.take(4));
    final unique = <String>[];
    for (final term in terms) {
      final clean = term.trim();
      if (clean.length < 2 || unique.contains(clean)) {
        continue;
      }
      unique.add(clean);
      if (unique.length >= 6) {
        break;
      }
    }
    return unique;
  }

  static String _stateLabel(Set<String> states) {
    if (states.contains('new')) {
      return 'new';
    }
    if (states.contains('learning') || states.contains('relearning')) {
      return 'learning';
    }
    if (states.contains('review')) {
      return 'review';
    }
    return 'unknown';
  }

  static String _truncate(String value, int max) {
    return value.length <= max ? value : '${value.substring(0, max)}…';
  }

  static String? _truncateOrNull(String? value, int max) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }
    return _truncate(value.trim(), max);
  }
}
