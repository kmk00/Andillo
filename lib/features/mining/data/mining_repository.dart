import 'dart:convert';

import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/settings/settings_repository.dart';
import 'package:andillo/features/mining/domain/mining_models.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

final Provider<MiningRepository> miningRepositoryProvider =
    Provider<MiningRepository>(
      (ref) => MiningRepository(ref.watch(appDatabaseProvider)),
    );

class MiningRepository {
  MiningRepository(this._db, {Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  final AppDatabase _db;
  final Uuid _uuid;

  Future<String> ensureDefaultDeck() async {
    final existing =
        await (_db.select(_db.decks)
              ..orderBy([(table) => OrderingTerm.asc(table.path)])
              ..limit(1))
            .getSingleOrNull();
    if (existing != null) {
      return existing.id;
    }
    final options = await _ensureDefaultOptions();
    final id = _uuid.v4();
    final now = DateTime.now().millisecondsSinceEpoch;
    await _db
        .into(_db.decks)
        .insert(
          DecksCompanion.insert(
            id: id,
            name: 'Anime',
            path: 'Anime',
            optionsId: options,
            sortOrder: const Value(0),
            createdAt: now,
            updatedAt: now,
          ),
        );
    return id;
  }

  Future<String> _ensureDefaultOptions() async {
    final existing = await _db.select(_db.deckOptions).getSingleOrNull();
    if (existing != null) {
      return existing.id;
    }
    final id = _uuid.v4();
    final now = DateTime.now().millisecondsSinceEpoch;
    await _db
        .into(_db.deckOptions)
        .insert(
          DeckOptionsCompanion.insert(
            id: id,
            name: 'Default',
            createdAt: now,
            updatedAt: now,
          ),
        );
    return id;
  }

  Future<List<DeckNode>> getDecks() async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final rows = await _db
        .customSelect(
          '''
SELECT d.*,
  (SELECT COUNT(*) FROM notes n WHERE n.deck_id = d.id) AS note_count,
  (SELECT COUNT(*) FROM cards c
     JOIN notes n ON n.id = c.note_id
    WHERE n.deck_id = d.id AND c.state = 'new' AND c.suspended = 0) AS new_count,
  (SELECT COUNT(*) FROM cards c
     JOIN notes n ON n.id = c.note_id
    WHERE n.deck_id = d.id AND c.state != 'new' AND c.suspended = 0
      AND c.due_at IS NOT NULL AND c.due_at <= ?) AS due_count
FROM decks d
ORDER BY d.path
''',
          variables: [Variable.withInt(now)],
        )
        .get();
    return rows
        .map((row) {
          return DeckNode(
            id: row.read<String>('id'),
            parentId: row.read<String?>('parent_id'),
            name: row.read<String>('name'),
            path: row.read<String>('path'),
            sortOrder: row.read<int>('sort_order'),
            noteCount: row.read<int>('note_count'),
            newCount: row.read<int>('new_count'),
            dueCount: row.read<int>('due_count'),
            backgroundPath: row.read<String?>('background_path'),
          );
        })
        .toList(growable: false);
  }

  Future<DeckNode?> getDeck(String id) async {
    final deck = await (_db.select(
      _db.decks,
    )..where((table) => table.id.equals(id))).getSingleOrNull();
    if (deck == null) {
      return null;
    }
    final nodes = await getDecks();
    return nodes.where((node) => node.id == id).firstOrNull;
  }

  Future<String> createDeck(String name, {String? parentId}) async {
    final clean = _cleanName(name);
    final options = await _ensureDefaultOptions();
    String? parentPath;
    if (parentId != null) {
      final parent = await (_db.select(
        _db.decks,
      )..where((table) => table.id.equals(parentId))).getSingleOrNull();
      if (parent == null) {
        throw StateError('Parent deck not found');
      }
      parentPath = parent.path;
    }
    final path = parentPath == null ? clean : '$parentPath::$clean';
    final existing = await (_db.select(
      _db.decks,
    )..where((table) => table.path.equals(path))).getSingleOrNull();
    if (existing != null) {
      return existing.id;
    }
    final sortOrder = await _nextSortOrder(parentId);
    final id = _uuid.v4();
    final now = DateTime.now().millisecondsSinceEpoch;
    await _db
        .into(_db.decks)
        .insert(
          DecksCompanion.insert(
            id: id,
            parentId: Value(parentId),
            name: clean,
            path: path,
            optionsId: options,
            sortOrder: Value(sortOrder),
            createdAt: now,
            updatedAt: now,
          ),
        );
    return id;
  }

  Future<String> ensureDeckPath(String path) async {
    final segments = path.split('::').where((part) => part.isNotEmpty);
    String? parentId;
    for (final segment in segments) {
      final nodes = await getDecks();
      final existing = nodes
          .where((node) => node.parentId == parentId && node.name == segment)
          .firstOrNull;
      parentId = existing?.id ?? await createDeck(segment, parentId: parentId);
    }
    if (parentId == null) {
      return await ensureDefaultDeck();
    }
    return parentId;
  }

  Future<void> renameDeck(String id, String name) async {
    final clean = _cleanName(name);
    final deck = await (_db.select(
      _db.decks,
    )..where((table) => table.id.equals(id))).getSingleOrNull();
    if (deck == null) {
      return;
    }
    final parentPath = deck.parentId == null
        ? null
        : (await (_db.select(_db.decks)
                    ..where((table) => table.id.equals(deck.parentId!)))
                  .getSingleOrNull())
              ?.path;
    final newPath = parentPath == null ? clean : '$parentPath::$clean';
    await _db.transaction(() async {
      await _db.customStatement(
        'UPDATE decks SET path = ? || substr(path, ?) WHERE id = ? OR path LIKE ?',
        [newPath, deck.path.length + 1, id, '${deck.path}::%'],
      );
      await (_db.update(
        _db.decks,
      )..where((table) => table.id.equals(id))).write(
        DecksCompanion(
          name: Value(clean),
          updatedAt: Value(DateTime.now().millisecondsSinceEpoch),
        ),
      );
    });
  }

  Future<void> moveDeck(String id, {String? newParentId}) async {
    final deck = await (_db.select(
      _db.decks,
    )..where((table) => table.id.equals(id))).getSingleOrNull();
    if (deck == null) {
      return;
    }
    String? parentPath;
    if (newParentId != null) {
      if (newParentId == id) {
        throw StateError('Cannot move a deck into itself');
      }
      final parent = await (_db.select(
        _db.decks,
      )..where((table) => table.id.equals(newParentId))).getSingleOrNull();
      if (parent == null) {
        throw StateError('New parent deck not found');
      }
      if (parent.path.startsWith('${deck.path}::')) {
        throw StateError('Cannot move a deck into its child');
      }
      parentPath = parent.path;
    }
    final newPath = parentPath == null
        ? deck.name
        : '$parentPath::${deck.name}';
    await _db.transaction(() async {
      await _db.customStatement(
        'UPDATE decks SET path = ? || substr(path, ?) WHERE id = ? OR path LIKE ?',
        [newPath, deck.path.length + 1, id, '${deck.path}::%'],
      );
      await (_db.update(
        _db.decks,
      )..where((table) => table.id.equals(id))).write(
        DecksCompanion(
          parentId: Value(newParentId),
          sortOrder: Value(await _nextSortOrder(newParentId)),
          updatedAt: Value(DateTime.now().millisecondsSinceEpoch),
        ),
      );
    });
  }

  Future<void> deleteDeck(String id) async {
    await (_db.delete(_db.decks)..where((table) => table.id.equals(id))).go();
    await _reconcileMediaRefCounts();
  }

  Future<void> setDeckBackground(String deckId, String? path) async {
    final trimmed = path?.trim();
    await (_db.update(
      _db.decks,
    )..where((table) => table.id.equals(deckId))).write(
      DecksCompanion(
        backgroundPath: Value(
          trimmed == null || trimmed.isEmpty ? null : trimmed,
        ),
        updatedAt: Value(DateTime.now().millisecondsSinceEpoch),
      ),
    );
  }

  Future<int> _nextSortOrder(String? parentId) async {
    final rows =
        await (_db.select(_db.decks)
              ..where(
                (table) => parentId == null
                    ? table.parentId.isNull()
                    : table.parentId.equals(parentId),
              )
              ..orderBy([(table) => OrderingTerm.desc(table.sortOrder)])
              ..limit(1))
            .get();
    return rows.isEmpty ? 0 : rows.first.sortOrder + 1;
  }

  Future<String> createNote(NoteInput input) async {
    final expression = input.draft.expression.trim();
    final sentence = input.draft.sentence.trim();
    if (expression.isEmpty || sentence.isEmpty) {
      throw ArgumentError('Expression and sentence are required');
    }
    final id = _uuid.v4();
    final now = DateTime.now().millisecondsSinceEpoch;
    final definitionJson = jsonEncode(
      input.draft.definitions.map((entry) => entry.toJson()).toList(),
    );
    final cardTypes = input.cardTypes.isEmpty
        ? const [CardType.sentenceRecognition]
        : input.cardTypes;
    final cardConfig = jsonEncode({
      'cards': cardTypes.map((type) => type.value).toList(),
      'media': {
        'audio': input.includeAudio,
        'image': input.includeImage,
        'video': input.includeVideo,
        'videoHeight': input.videoHeight,
        'paddingMs': input.paddingMs,
        'sourcePath': input.draft.sourcePath,
        'sourceEndMs': input.draft.sentenceEndMs,
        'audioTrack': input.draft.audioTrack,
      },
    });

    await _db.transaction(() async {
      await _db
          .into(_db.notes)
          .insert(
            NotesCompanion.insert(
              id: id,
              deckId: input.deckId,
              expression: expression,
              reading: Value(input.draft.reading),
              sentence: sentence,
              translation: Value(input.translation ?? input.draft.translation),
              definitionJson: Value(definitionJson),
              notes: Value(input.userNotes),
              cardConfigJson: Value(cardConfig),
              sourceTimestampMs: Value(input.draft.sourceTimestampMs),
              sourceTitle: Value(input.draft.sourceTitle),
              sourceEpisodeLabel: Value(input.draft.sourceEpisodeLabel),
              guid: _uuid.v4(),
              createdAt: now,
              updatedAt: now,
            ),
          );
      for (final type in cardTypes) {
        await _db
            .into(_db.cards)
            .insert(
              CardsCompanion.insert(
                id: _uuid.v4(),
                noteId: id,
                cardType: type.value,
                createdAt: now,
                updatedAt: now,
              ),
            );
      }
      for (final rawTag in input.tags) {
        final tag = rawTag.trim();
        if (tag.isEmpty) {
          continue;
        }
        final tagId = await _ensureTag(tag);
        await _db
            .into(_db.noteTags)
            .insert(
              NoteTagsCompanion.insert(noteId: id, tagId: tagId),
              mode: InsertMode.insertOrIgnore,
            );
      }
    });
    return id;
  }

  Future<NoteRow?> getNote(String id) async {
    return await (_db.select(
      _db.notes,
    )..where((table) => table.id.equals(id))).getSingleOrNull();
  }

  Future<List<NoteSummary>> getNotes({
    String? deckId,
    String? search,
    String? tag,
    Set<String> states = const {},
    bool? hasMedia,
    DateTime? dueBefore,
    int limit = 200,
  }) async {
    final where = <String>[];
    final variables = <Variable<Object>>[];
    if (deckId != null) {
      final deck = await (_db.select(
        _db.decks,
      )..where((table) => table.id.equals(deckId))).getSingleOrNull();
      if (deck != null) {
        where.add('(n.deck_id = ? OR d.path LIKE ?)');
        variables
          ..add(Variable.withString(deckId))
          ..add(Variable.withString('${deck.path}::%'));
      }
    }
    if (search != null && search.trim().isNotEmpty) {
      where.add(
        '(n.expression LIKE ? OR n.sentence LIKE ? OR n.translation LIKE ?)',
      );
      final term = '%${search.trim()}%';
      variables
        ..add(Variable.withString(term))
        ..add(Variable.withString(term))
        ..add(Variable.withString(term));
    }
    if (tag != null && tag.trim().isNotEmpty) {
      where.add(
        'EXISTS (SELECT 1 FROM note_tags nt JOIN tags t ON t.id = nt.tag_id '
        'WHERE nt.note_id = n.id AND t.name = ?)',
      );
      variables.add(Variable.withString(tag.trim()));
    }
    if (states.isNotEmpty) {
      final placeholders = List.filled(states.length, '?').join(', ');
      where.add(
        'EXISTS (SELECT 1 FROM cards sc WHERE sc.note_id = n.id '
        'AND sc.state IN ($placeholders))',
      );
      for (final state in states) {
        variables.add(Variable.withString(state));
      }
    }
    if (hasMedia != null) {
      where.add(
        hasMedia
            ? 'EXISTS (SELECT 1 FROM note_media nm WHERE nm.note_id = n.id)'
            : 'NOT EXISTS (SELECT 1 FROM note_media nm WHERE nm.note_id = n.id)',
      );
    }
    if (dueBefore != null) {
      where.add(
        'EXISTS (SELECT 1 FROM cards dc WHERE dc.note_id = n.id '
        'AND dc.due_at IS NOT NULL AND dc.due_at <= ?)',
      );
      variables.add(Variable.withInt(dueBefore.millisecondsSinceEpoch));
    }
    variables.add(Variable.withInt(limit));
    final rows = await _db.customSelect('''
SELECT n.* FROM notes n
JOIN decks d ON d.id = n.deck_id
${where.isEmpty ? '' : 'WHERE ${where.join(' AND ')}'}
ORDER BY n.created_at DESC
LIMIT ?
''', variables: variables).get();
    final notes = <NoteSummary>[];
    for (final row in rows) {
      final noteId = row.read<String>('id');
      notes.add(
        NoteSummary(
          id: noteId,
          deckId: row.read<String>('deck_id'),
          expression: row.read<String>('expression'),
          reading: row.read<String?>('reading'),
          sentence: row.read<String>('sentence'),
          translation: row.read<String?>('translation'),
          createdAt: DateTime.fromMillisecondsSinceEpoch(
            row.read<int>('created_at'),
          ),
          cardTypes: await _cardTypesFor(noteId),
          tags: await _tagsFor(noteId),
        ),
      );
    }
    return notes;
  }

  Future<List<String>> _cardTypesFor(String noteId) async {
    final rows = await (_db.select(
      _db.cards,
    )..where((table) => table.noteId.equals(noteId))).get();
    return rows.map((row) => row.cardType).toList(growable: false);
  }

  Future<List<String>> _tagsFor(String noteId) async {
    final rows = await _db
        .customSelect(
          'SELECT t.name FROM tags t JOIN note_tags nt ON nt.tag_id = t.id '
          'WHERE nt.note_id = ? ORDER BY t.name',
          variables: [Variable.withString(noteId)],
        )
        .get();
    return rows.map((row) => row.read<String>('name')).toList(growable: false);
  }

  Future<void> deleteNote(String id) async {
    await _db.transaction(() async {
      await (_db.delete(_db.notes)..where((table) => table.id.equals(id))).go();
      await _reconcileMediaRefCounts();
    });
  }

  /// Moves notes to [targetDeckId] while preserving cards, SRS state, tags,
  /// media and source metadata.
  ///
  /// Returns the number of notes that actually changed deck. Empty selections
  /// and notes already in the target deck are safe no-ops. A missing target
  /// deck throws a [StateError] without touching any note.
  Future<int> moveNotes(Iterable<String> noteIds, String targetDeckId) {
    final ids = noteIds.toSet();
    if (ids.isEmpty) {
      return Future.syncValue(0);
    }
    return _db.transaction(() async {
      final target = await (_db.select(
        _db.decks,
      )..where((table) => table.id.equals(targetDeckId))).getSingleOrNull();
      if (target == null) {
        throw StateError('Target deck not found');
      }
      final rows = await (_db.select(
        _db.notes,
      )..where((table) => table.id.isIn(ids))).get();
      final movedIds = rows
          .where((row) => row.deckId != targetDeckId)
          .map((row) => row.id)
          .toList(growable: false);
      if (movedIds.isEmpty) {
        return 0;
      }
      return await (_db.update(
        _db.notes,
      )..where((table) => table.id.isIn(movedIds))).write(
        NotesCompanion(
          deckId: Value(targetDeckId),
          updatedAt: Value(DateTime.now().millisecondsSinceEpoch),
        ),
      );
    });
  }

  Future<void> setNotesSuspended(
    Iterable<String> noteIds, {
    required bool suspended,
  }) async {
    final ids = noteIds.toSet();
    if (ids.isEmpty) {
      return;
    }
    await (_db.update(
      _db.cards,
    )..where((table) => table.noteId.isIn(ids))).write(
      CardsCompanion(
        suspended: Value(suspended),
        updatedAt: Value(DateTime.now().millisecondsSinceEpoch),
      ),
    );
  }

  Future<void> resetNotes(Iterable<String> noteIds) async {
    final ids = noteIds.toSet();
    if (ids.isEmpty) {
      return;
    }
    await (_db.update(
      _db.cards,
    )..where((table) => table.noteId.isIn(ids))).write(
      CardsCompanion(
        state: const Value('new'),
        dueAt: const Value(null),
        stability: const Value(null),
        difficulty: const Value(null),
        elapsedDays: const Value(0),
        scheduledDays: const Value(0),
        stepIndex: const Value(0),
        reps: const Value(0),
        lapses: const Value(0),
        lastReviewAt: const Value(null),
        buriedUntil: const Value(null),
        suspended: const Value(false),
        updatedAt: Value(DateTime.now().millisecondsSinceEpoch),
      ),
    );
  }

  Future<void> deleteNotes(Iterable<String> noteIds) async {
    final ids = noteIds.toSet();
    if (ids.isEmpty) {
      return;
    }
    await _db.transaction(() async {
      await (_db.delete(_db.notes)..where((table) => table.id.isIn(ids))).go();
      await _reconcileMediaRefCounts();
    });
  }

  Future<void> addTagsToNotes(
    Iterable<String> noteIds,
    Iterable<String> tags,
  ) async {
    final ids = noteIds.toSet();
    final cleanTags = tags
        .map((tag) => tag.trim())
        .where((tag) => tag.isNotEmpty)
        .toSet();
    if (ids.isEmpty || cleanTags.isEmpty) {
      return;
    }
    for (final tag in cleanTags) {
      final tagId = await _ensureTag(tag);
      for (final noteId in ids) {
        await _db
            .into(_db.noteTags)
            .insert(
              NoteTagsCompanion.insert(noteId: noteId, tagId: tagId),
              mode: InsertMode.insertOrIgnore,
            );
      }
    }
  }

  Future<void> removeTagsFromNotes(
    Iterable<String> noteIds,
    Iterable<String> tags,
  ) async {
    final ids = noteIds.toSet();
    final cleanTags = tags
        .map((tag) => tag.trim())
        .where((tag) => tag.isNotEmpty)
        .toSet();
    if (ids.isEmpty || cleanTags.isEmpty) {
      return;
    }
    final tagRows = await (_db.select(
      _db.tags,
    )..where((table) => table.name.isIn(cleanTags))).get();
    final tagIds = tagRows.map((row) => row.id).toSet();
    if (tagIds.isEmpty) {
      return;
    }
    await (_db.delete(_db.noteTags)
          ..where((table) => table.noteId.isIn(ids) & table.tagId.isIn(tagIds)))
        .go();
  }

  Future<String> _ensureTag(String name) async {
    final existing = await (_db.select(
      _db.tags,
    )..where((table) => table.name.equals(name))).getSingleOrNull();
    if (existing != null) {
      return existing.id;
    }
    final id = _uuid.v4();
    await _db
        .into(_db.tags)
        .insert(
          TagsCompanion.insert(
            id: id,
            name: name,
            createdAt: DateTime.now().millisecondsSinceEpoch,
          ),
          mode: InsertMode.insertOrIgnore,
        );
    final row = await (_db.select(
      _db.tags,
    )..where((table) => table.name.equals(name))).getSingle();
    return row.id;
  }

  Future<List<String>> getTags() async {
    final rows = await (_db.select(
      _db.tags,
    )..orderBy([(table) => OrderingTerm.asc(table.name)])).get();
    return rows.map((row) => row.name).toList(growable: false);
  }

  Future<void> setNoteTags(String noteId, List<String> tags) async {
    await _db.transaction(() async {
      await (_db.delete(
        _db.noteTags,
      )..where((table) => table.noteId.equals(noteId))).go();
      for (final raw in tags) {
        final name = raw.trim();
        if (name.isEmpty) {
          continue;
        }
        final tagId = await _ensureTag(name);
        await _db
            .into(_db.noteTags)
            .insert(
              NoteTagsCompanion.insert(noteId: noteId, tagId: tagId),
              mode: InsertMode.insertOrIgnore,
            );
      }
    });
  }

  Future<List<SavedFilter>> getSavedFilters() async {
    final rows = await (_db.select(
      _db.savedFilters,
    )..orderBy([(table) => OrderingTerm.asc(table.sortOrder)])).get();
    return rows
        .map(
          (row) => SavedFilter(
            id: row.id,
            name: row.name,
            query: _jsonMap(row.queryJson),
            sortOrder: row.sortOrder,
          ),
        )
        .toList(growable: false);
  }

  Future<String> saveFilter(String name, Map<String, dynamic> query) async {
    final id = _uuid.v4();
    final rows =
        await (_db.select(_db.savedFilters)
              ..orderBy([(table) => OrderingTerm.desc(table.sortOrder)])
              ..limit(1))
            .get();
    await _db
        .into(_db.savedFilters)
        .insert(
          SavedFiltersCompanion.insert(
            id: id,
            name: name,
            queryJson: jsonEncode(query),
            sortOrder: Value(rows.isEmpty ? 0 : rows.first.sortOrder + 1),
            createdAt: DateTime.now().millisecondsSinceEpoch,
          ),
        );
    return id;
  }

  Future<void> deleteFilter(String id) async {
    await (_db.delete(
      _db.savedFilters,
    )..where((table) => table.id.equals(id))).go();
  }

  Future<void> _reconcileMediaRefCounts() async {
    await _db.customStatement('''
UPDATE media_assets
SET ref_count = (
  SELECT COUNT(*) FROM note_media WHERE note_media.media_id = media_assets.id
)
''');
  }

  static Map<String, dynamic> _jsonMap(String? raw) {
    if (raw == null || raw.isEmpty) {
      return const {};
    }
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : const {};
    } on FormatException {
      return const {};
    }
  }

  static String _cleanName(String name) {
    final clean = name.trim().replaceAll('::', ' / ');
    if (clean.isEmpty) {
      throw ArgumentError('Deck name is required');
    }
    return clean;
  }
}
