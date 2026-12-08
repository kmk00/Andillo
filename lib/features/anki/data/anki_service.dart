import 'dart:convert';
import 'dart:io';

import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/media/media_models.dart';
import 'package:andillo/core/media/media_repository.dart';
import 'package:andillo/core/media/media_store.dart';
import 'package:andillo/core/settings/settings_repository.dart';
import 'package:andillo/features/anki/data/anki_package_reader.dart';
import 'package:andillo/features/anki/domain/anki_models.dart';
import 'package:andillo/features/mining/data/mining_repository.dart';
import 'package:andillo/features/mining/domain/mining_models.dart';
import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';
import 'package:uuid/uuid.dart';

final Provider<AnkiService> ankiServiceProvider = Provider<AnkiService>((ref) {
  final databasePath = ref.watch(databaseFilePathProvider);
  if (databasePath == null) {
    throw StateError('Anki import/export requires a file-backed database');
  }
  return AnkiService(
    ref.watch(appDatabaseProvider),
    ref.watch(miningRepositoryProvider),
    ref.watch(mediaRepositoryProvider),
    MediaStore(Directory(p.dirname(databasePath))),
  );
});

class AnkiService {
  AnkiService(
    this._db,
    this._mining,
    this._media,
    this._store, {
    AnkiPackageReader? reader,
    Uuid? uuid,
  }) : _reader = reader ?? AnkiPackageReader(),
       _uuid = uuid ?? const Uuid();

  final AppDatabase _db;
  final MiningRepository _mining;
  final MediaRepository _media;
  final MediaStore _store;
  final AnkiPackageReader _reader;
  final Uuid _uuid;

  Future<AnkiImportPreview> previewImport(File packageFile) async {
    final package = await _reader.read(packageFile);
    try {
      final existing = await _existingGuids();
      final mapped = _mapNotes(package);
      final duplicates = mapped.where((note) => existing.contains(note.guid));
      final deckCounts = <String, int>{};
      final tags = <String>{};
      final warnings = [
        ...package.warnings,
        ...mapped.expand((n) => n.warnings),
      ];
      for (final note in mapped) {
        deckCounts.update(
          note.deckPath,
          (value) => value + 1,
          ifAbsent: () => 1,
        );
        tags.addAll(note.tags);
      }
      final mediaRefs = mapped.fold<int>(
        0,
        (sum, note) => sum + note.mediaReferences.length,
      );
      return AnkiImportPreview(
        packageName: p.basename(packageFile.path),
        noteCount: mapped.length,
        cardCount: mapped.fold<int>(0, (sum, note) => sum + note.cards.length),
        newNoteCount: mapped.length - duplicates.length,
        duplicateNoteCount: duplicates.length,
        mediaReferenceCount: mediaRefs,
        decks: [
          for (final entry in deckCounts.entries)
            AnkiDeckPreview(name: entry.key, noteCount: entry.value),
        ]..sort((a, b) => a.name.compareTo(b.name)),
        tags: tags.toList()..sort(),
        warnings: warnings,
        unsupportedModels: mapped
            .where((note) => !note.supported)
            .map((note) => note.warning ?? note.deckPath)
            .toList(growable: false),
        hasScheduling: mapped.any(
          (note) => note.cards.any((card) => card.state != 'new'),
        ),
      );
    } finally {
      await package.dispose();
    }
  }

  Future<AnkiImportResult> importPackage(
    File packageFile, {
    AnkiImportOptions options = const AnkiImportOptions(),
  }) async {
    final package = await _reader.read(packageFile);
    try {
      final existing = await _existingGuids();
      final mapped = _mapNotes(package);
      final warnings = [...package.warnings];
      var importedNotes = 0;
      var updatedNotes = 0;
      var skippedNotes = 0;
      var importedCards = 0;
      var importedMedia = 0;
      final importedTags = <String>{};
      final decksBefore = (await _mining.getDecks()).length;

      for (final note in mapped) {
        warnings.addAll(note.warnings);
        if (!note.supported) {
          skippedNotes++;
          warnings.add(note.warning ?? 'Skipped unsupported note ${note.guid}');
          continue;
        }
        final exists = existing.contains(note.guid);
        if (exists && options.duplicatePolicy == AnkiDuplicatePolicy.skip) {
          skippedNotes++;
          continue;
        }
        final deckId = await _mining.ensureDeckPath(note.deckPath);
        final result = exists
            ? await _updateNote(note, deckId, package, options)
            : await _insertNote(note, deckId, package, options);
        importedCards += result.cards;
        importedMedia += result.media;
        importedTags.addAll(note.tags);
        if (exists) {
          updatedNotes++;
        } else {
          importedNotes++;
          existing.add(note.guid);
        }
      }

      final decksAfter = (await _mining.getDecks()).length;
      return AnkiImportResult(
        importedNotes: importedNotes,
        updatedNotes: updatedNotes,
        skippedNotes: skippedNotes,
        importedCards: importedCards,
        importedTags: importedTags.length,
        importedMedia: importedMedia,
        createdDecks: (decksAfter - decksBefore).clamp(0, decksAfter),
        warnings: warnings,
      );
    } finally {
      await package.dispose();
    }
  }

  Future<AnkiExportResult> exportDeck(
    File output, {
    AnkiExportOptions options = const AnkiExportOptions(),
  }) async {
    final decks = await _mining.getDecks();
    final selected = options.deckId == null
        ? null
        : decks.where((deck) => deck.id == options.deckId).firstOrNull;
    final notes = await _notesForExport(selected);
    if (notes.isEmpty) {
      throw const AnkiFormatException(
        'The selected deck has no notes to export.',
      );
    }

    final warnings = <String>[];
    final temp = await Directory.systemTemp.createTemp('andillo-anki-export-');
    final dbFile = File(p.join(temp.path, 'collection.anki2'));
    final crt = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final models = <CardType, _ExportModel>{};
    final deckIds = <String, int>{};
    final mediaIndex = <String, File>{};
    final archive = Archive();
    var noteId = 0;
    var cardId = 0;
    final exportedCards = <String, int>{};
    final revlog = <Map<String, Object?>>[];
    var mediaCounter = 0;

    try {
      final sqlite = sqlite3.open(dbFile.path);
      try {
        _createAnkiSchema(sqlite);
        for (final note in notes) {
          for (final card in note.cards) {
            noteId++;
            cardId++;
            exportedCards[card.id] = cardId;
            final type = CardType.fromValue(card.cardType);
            final model = models.putIfAbsent(type, () => _exportModel(type));
            final deckPath = note.deckPath;
            _ensureExportDeck(deckPath, deckIds);
            final mediaFields = <String>[];
            if (options.includeMedia) {
              for (final entry in note.media.entries) {
                final file = _store.fileFor(entry.value);
                if (!file.existsSync()) {
                  warnings.add(
                    'Missing media file: ${entry.value.relativePath}',
                  );
                  continue;
                }
                final extension = p.extension(file.path).replaceFirst('.', '');
                final ankiName =
                    'andillo-${mediaCounter++}.${extension.isEmpty ? 'bin' : extension}';
                mediaIndex[ankiName] = file;
                if (type == CardType.cloze) {
                  mediaFields.add(_mediaReference(entry.key, ankiName));
                } else {
                  mediaFields.add(_mediaReference(entry.key, ankiName));
                }
              }
            }
            final fields = _exportFields(note, card, mediaFields);
            final guid = _shortGuid('${note.note.guid}:${card.cardType}');
            final expression = _stripHtml(note.note.expression);
            sqlite.execute(
              'INSERT INTO notes (id, guid, mid, mod, usn, tags, flds, sfld, '
              'csum, flags, data) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, 0, ?)',
              [
                noteId,
                guid,
                model.id,
                DateTime.now().millisecondsSinceEpoch ~/ 1000,
                0,
                ' ${note.tags.join(' ')} ',
                fields.join('\x1f'),
                expression,
                _checksum(expression),
                '',
              ],
            );
            final scheduling = options.includeScheduling
                ? _exportScheduling(card, crt)
                : const <String, Object?>{};
            sqlite.execute(
              'INSERT INTO cards (id, nid, did, ord, mod, usn, type, queue, '
              'due, ivl, factor, reps, lapses, left, odue, odid, flags, data) '
              'VALUES (?, ?, ?, 0, ?, 0, ?, ?, ?, ?, ?, ?, ?, ?, 0, 0, 0, ?)',
              [
                cardId,
                noteId,
                deckIds[deckPath] ?? 1,
                DateTime.now().millisecondsSinceEpoch ~/ 1000,
                scheduling['type'] ?? 0,
                scheduling['queue'] ?? 0,
                scheduling['due'] ?? cardId,
                scheduling['ivl'] ?? 0,
                scheduling['factor'] ?? 2500,
                scheduling['reps'] ?? 0,
                scheduling['lapses'] ?? 0,
                scheduling['left'] ?? 0,
                '',
              ],
            );
            if (options.includeScheduling) {
              final reviews = await _reviewsForCard(card.id);
              for (final review in reviews) {
                revlog.add({
                  'id': review.id,
                  'cid': cardId,
                  'ease': review.rating,
                  'ivl': review.scheduledDays,
                  'lastIvl': review.elapsedDays,
                  'factor': 2500,
                  'time': review.durationMs ?? 0,
                  'type': review.stateBefore == 'review' ? 1 : 0,
                });
              }
            }
          }
        }

        sqlite.execute(
          'INSERT INTO col (id, crt, mod, scm, ver, dty, usn, ls, conf, '
          'models, decks, dconf, tags) VALUES (1, ?, ?, ?, 11, 0, 0, ?, ?, ?, '
          '?, ?, ?)',
          [
            crt,
            DateTime.now().millisecondsSinceEpoch,
            DateTime.now().millisecondsSinceEpoch,
            DateTime.now().millisecondsSinceEpoch,
            DateTime.now().millisecondsSinceEpoch,
            jsonEncode(_modelsJson(models)),
            jsonEncode(_decksJson(deckIds)),
            jsonEncode(_deckConfigJson()),
            jsonEncode({}),
          ],
        );
        for (final review in revlog) {
          sqlite.execute(
            'INSERT OR IGNORE INTO revlog (id, cid, usn, ease, ivl, lastIvl, '
            'factor, time, type) VALUES (?, ?, 0, ?, ?, ?, ?, ?, ?)',
            [
              review['id'],
              review['cid'],
              review['ease'],
              review['ivl'],
              review['lastIvl'],
              review['factor'],
              review['time'],
              review['type'],
            ],
          );
        }
      } finally {
        sqlite.close();
      }

      final dbBytes = await dbFile.readAsBytes();
      archive.addFile(ArchiveFile('collection.anki2', dbBytes.length, dbBytes));
      if (mediaIndex.isNotEmpty) {
        final mapping = <String, String>{};
        var index = 0;
        for (final entry in mediaIndex.entries) {
          final name = '${index++}';
          mapping[name] = entry.key;
          final bytes = await entry.value.readAsBytes();
          archive.addFile(ArchiveFile(name, bytes.length, bytes));
        }
        final mediaJson = utf8.encode(jsonEncode(mapping));
        archive.addFile(ArchiveFile('media', mediaJson.length, mediaJson));
      }
      final bytes = ZipEncoder().encode(archive);
      await output.parent.create(recursive: true);
      await output.writeAsBytes(bytes, flush: true);
      return AnkiExportResult(
        filePath: output.path,
        bytes: bytes.length,
        notes: notes.fold<int>(0, (sum, note) => sum + note.cards.length),
        cards: exportedCards.length,
        mediaFiles: mediaIndex.length,
        warnings: warnings,
      );
    } finally {
      if (temp.existsSync()) {
        await temp.delete(recursive: true);
      }
    }
  }

  Future<Set<String>> _existingGuids() async {
    final rows = await _db.select(_db.notes).get();
    return rows.map((row) => row.guid).toSet();
  }

  List<_MappedNote> _mapNotes(AnkiPackage package) {
    return package.notes
        .map((note) {
          final model = package.models[note.modelId];
          final warnings = <String>[];
          if (model == null) {
            return _MappedNote.unsupported(
              note,
              'Unknown note type ${note.modelId}',
            );
          }
          final fieldMap = <String, String>{};
          for (var index = 0; index < note.fields.length; index++) {
            final name = model.fieldNameAt(index);
            if (name != null) {
              fieldMap[name.trim().toLowerCase()] = note.fields[index];
            }
          }
          String? pick(List<String> names) {
            for (final name in names) {
              final value = fieldMap[name];
              if (value != null && value.trim().isNotEmpty) {
                return value;
              }
            }
            return null;
          }

          final expressionRaw =
              pick(const [
                'expression',
                'word',
                'vocab',
                'vocabulary',
                'japanese',
                'target',
                'kanji',
                'front',
                'text',
              ]) ??
              (note.fields.isNotEmpty ? note.fields.first : '');
          final expression = _stripHtml(_stripCloze(expressionRaw)).trim();
          if (expression.isEmpty) {
            return _MappedNote.unsupported(
              note,
              'Note ${note.guid} has no usable expression field',
            );
          }
          final reading = pick(const ['reading', 'furigana', 'kana', 'yomi']);
          final sentence =
              pick(const [
                'sentence',
                'context',
                'example',
                'example sentence',
              ]) ??
              expression;
          final translation = pick(const [
            'translation',
            'meaning',
            'english',
            'back',
          ]);
          final notes = pick(const ['notes', 'note', 'extra']);
          final rawDefinitions = <String>[];
          for (final name in const [
            'definition',
            'definitions',
            'meaning',
            'gloss',
            'glossary',
            'back',
          ]) {
            final raw = fieldMap[name];
            if (raw == null || raw.trim().isEmpty) {
              continue;
            }
            rawDefinitions.addAll(
              _stripHtml(raw)
                  .split(RegExp(r'<br\s*/?>|\n'))
                  .map((entry) => entry.trim())
                  .where((entry) => entry.isNotEmpty),
            );
          }
          final definitions = <String>{
            ...rawDefinitions,
            if (translation != null && translation.trim().isNotEmpty)
              _stripHtml(translation).trim(),
          }.toList(growable: false);

          final deckId = note.cards.isEmpty ? 0 : note.cards.first.deckId;
          final deckName = package.decks[deckId]?.name ?? 'Anki';
          final mediaReferences = <String>{
            for (final value in note.fields) ..._mediaReferences(value),
          };
          final cards = <_MappedCard>[];
          final seenTypes = <CardType>{};
          for (final card in note.cards) {
            final type = _cardType(model, card.ord);
            if (!seenTypes.add(type)) {
              continue;
            }
            cards.add(
              _MappedCard(
                ankiId: card.id,
                cardType: type,
                card: card,
                state: _cardState(card),
              ),
            );
          }
          if (cards.isEmpty) {
            final type = model.isCloze
                ? CardType.cloze
                : CardType.sentenceRecognition;
            cards.add(
              _MappedCard(ankiId: 0, cardType: type, card: null, state: 'new'),
            );
          }
          return _MappedNote(
            note: note,
            model: model,
            guid: note.guid.isEmpty ? _uuid.v4() : note.guid,
            expression: expression,
            reading: reading == null ? null : _stripHtml(reading).trim(),
            sentence: _stripHtml(_stripCloze(sentence)).trim(),
            translation: translation == null
                ? null
                : _stripHtml(translation).trim(),
            notes: notes == null ? null : _stripHtml(notes).trim(),
            definitions: definitions,
            tags: note.tags,
            deckPath: deckName.replaceAll(r'\', '::'),
            mediaReferences: mediaReferences.toList(growable: false),
            cards: cards,
            supported: true,
            warnings: warnings,
          );
        })
        .toList(growable: false);
  }

  Future<_ImportNoteResult> _insertNote(
    _MappedNote note,
    String deckId,
    AnkiPackage package,
    AnkiImportOptions options,
  ) async {
    final id = _uuid.v4();
    final now = DateTime.now().millisecondsSinceEpoch;
    await _db.transaction(() async {
      await _db
          .into(_db.notes)
          .insert(
            NotesCompanion.insert(
              id: id,
              deckId: deckId,
              expression: note.expression,
              reading: Value(note.reading),
              sentence: note.sentence.isEmpty ? note.expression : note.sentence,
              translation: Value(note.translation),
              definitionJson: Value(_definitionJson(note)),
              notes: Value(note.notes),
              cardConfigJson: Value(
                jsonEncode({
                  'cards': [for (final card in note.cards) card.cardType.value],
                }),
              ),
              guid: note.guid,
              createdAt: now,
              updatedAt: now,
            ),
          );
      for (final card in note.cards) {
        await _db
            .into(_db.cards)
            .insert(
              CardsCompanion.insert(
                id: _uuid.v4(),
                noteId: id,
                cardType: card.cardType.value,
                state: Value(card.state),
                dueAt: Value(_dueAt(card, package, options)),
                scheduledDays: Value(card.card?.interval ?? 0),
                reps: Value(card.card?.reps ?? 0),
                lapses: Value(card.card?.lapses ?? 0),
                suspended: Value(card.card?.queue == -1),
                createdAt: now,
                updatedAt: now,
              ),
              mode: InsertMode.insertOrIgnore,
            );
      }
    });
    for (final rawTag in note.tags) {
      await _linkTag(id, rawTag);
    }
    final media = await _importMedia(note, id, package);
    return _ImportNoteResult(cards: note.cards.length, media: media);
  }

  Future<_ImportNoteResult> _updateNote(
    _MappedNote note,
    String deckId,
    AnkiPackage package,
    AnkiImportOptions options,
  ) async {
    final existing = await (_db.select(
      _db.notes,
    )..where((table) => table.guid.equals(note.guid))).getSingleOrNull();
    if (existing == null) {
      return await _insertNote(note, deckId, package, options);
    }
    final now = DateTime.now().millisecondsSinceEpoch;
    await (_db.update(
      _db.notes,
    )..where((table) => table.id.equals(existing.id))).write(
      NotesCompanion(
        deckId: Value(deckId),
        expression: Value(note.expression),
        reading: Value(note.reading),
        sentence: Value(
          note.sentence.isEmpty ? note.expression : note.sentence,
        ),
        translation: Value(note.translation),
        definitionJson: Value(_definitionJson(note)),
        notes: Value(note.notes),
        updatedAt: Value(now),
      ),
    );
    final existingCards = await (_db.select(
      _db.cards,
    )..where((table) => table.noteId.equals(existing.id))).get();
    final existingTypes = existingCards.map((card) => card.cardType).toSet();
    var added = 0;
    for (final card in note.cards) {
      if (existingTypes.contains(card.cardType.value)) {
        continue;
      }
      await _db
          .into(_db.cards)
          .insert(
            CardsCompanion.insert(
              id: _uuid.v4(),
              noteId: existing.id,
              cardType: card.cardType.value,
              state: Value(card.state),
              dueAt: Value(_dueAt(card, package, options)),
              scheduledDays: Value(card.card?.interval ?? 0),
              reps: Value(card.card?.reps ?? 0),
              lapses: Value(card.card?.lapses ?? 0),
              suspended: Value(card.card?.queue == -1),
              createdAt: now,
              updatedAt: now,
            ),
            mode: InsertMode.insertOrIgnore,
          );
      added++;
    }
    await (_db.delete(
      _db.noteTags,
    )..where((table) => table.noteId.equals(existing.id))).go();
    for (final rawTag in note.tags) {
      await _linkTag(existing.id, rawTag);
    }
    final media = await _importMedia(note, existing.id, package);
    return _ImportNoteResult(cards: added, media: media);
  }

  Future<int> _importMedia(
    _MappedNote note,
    String noteId,
    AnkiPackage package,
  ) async {
    var imported = 0;
    final usedRoles = <String>{};
    for (final reference in note.mediaReferences) {
      final file = package.mediaFiles[reference];
      if (file == null) {
        note.warnings.add('Media not found in package: $reference');
        continue;
      }
      final kind = _kindFor(reference);
      if (kind == null) {
        continue;
      }
      final role = switch (kind) {
        MediaKind.image => 'image',
        MediaKind.audio => 'sentence_audio',
        MediaKind.video => 'video',
      };
      if (!usedRoles.add(role)) {
        // NoteMedia allows only one file per role.
        continue;
      }
      try {
        final stored = await _store.storeFile(
          file,
          kind: kind,
          extension: p.extension(reference).replaceFirst('.', ''),
          mime: _mimeFor(reference, kind),
        );
        final asset = await _media.register(stored);
        await _media.link(noteId, asset.id, role: role);
        imported++;
      } on Object catch (error) {
        note.warnings.add('Could not import media $reference: $error');
      }
    }
    return imported;
  }

  Future<void> _linkTag(String noteId, String rawTag) async {
    final name = rawTag.trim();
    if (name.isEmpty) {
      return;
    }
    final existing = await (_db.select(
      _db.tags,
    )..where((table) => table.name.equals(name))).getSingleOrNull();
    final tagId =
        existing?.id ??
        await () async {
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
        }();
    await _db
        .into(_db.noteTags)
        .insert(
          NoteTagsCompanion.insert(noteId: noteId, tagId: tagId),
          mode: InsertMode.insertOrIgnore,
        );
  }

  int? _dueAt(
    _MappedCard card,
    AnkiPackage package,
    AnkiImportOptions options,
  ) {
    if (!options.importScheduling || card.card == null) {
      return null;
    }
    final anki = card.card!;
    switch (anki.type) {
      case 2:
      case 3:
        final days = anki.due;
        final epochSeconds = package.collectionCreatedAt + days * 86400;
        return epochSeconds * 1000;
      case 1:
        return anki.due > 1000000000 ? anki.due * 1000 : null;
      default:
        return null;
    }
  }

  String _definitionJson(_MappedNote note) {
    return jsonEncode([
      {
        'source': 'Anki: ${note.model.name}',
        'expression': note.expression,
        'reading': note.reading,
        'definitions': note.definitions,
      },
    ]);
  }

  CardType _cardType(AnkiModel model, int ord) {
    if (model.isCloze) {
      return CardType.cloze;
    }
    final name = (model.templateNameAt(ord) ?? '').toLowerCase();
    if (name.contains('listen') || name.contains('audio')) {
      return CardType.listening;
    }
    if (name.contains('word') || name.contains('vocab')) {
      return CardType.wordRecognition;
    }
    if (name.contains('cloze')) {
      return CardType.cloze;
    }
    return CardType.sentenceRecognition;
  }

  String _cardState(AnkiCard card) {
    if (card.type == 2) {
      return 'review';
    }
    if (card.type == 3) {
      return 'relearning';
    }
    if (card.type == 1) {
      return 'learning';
    }
    return 'new';
  }

  Future<List<_ExportNote>> _notesForExport(DeckNode? deck) async {
    final rows = await _db.customSelect(
      '''
SELECT n.*, d.path AS deck_path
FROM notes n
JOIN decks d ON d.id = n.deck_id
${deck == null ? '' : 'WHERE (d.id = ? OR d.path LIKE ?)'}
ORDER BY d.path, n.created_at
''',
      variables: deck == null
          ? const []
          : [
              Variable.withString(deck.id),
              Variable.withString('${deck.path}::%'),
            ],
    ).get();
    final notes = <_ExportNote>[];
    for (final row in rows) {
      final noteId = row.read<String>('id');
      final cards = await (_db.select(
        _db.cards,
      )..where((table) => table.noteId.equals(noteId))).get();
      if (cards.isEmpty) {
        continue;
      }
      final tags = await _db
          .customSelect(
            'SELECT t.name FROM tags t JOIN note_tags nt ON nt.tag_id = t.id '
            'WHERE nt.note_id = ? ORDER BY t.name',
            variables: [Variable.withString(noteId)],
          )
          .get();
      final mediaRows = await _db
          .customSelect(
            'SELECT role, ma.* FROM note_media nm '
            'JOIN media_assets ma ON ma.id = nm.media_id WHERE nm.note_id = ?',
            variables: [Variable.withString(noteId)],
          )
          .get();
      notes.add(
        _ExportNote(
          note: _ExportNoteData(
            guid: row.read<String>('guid'),
            expression: row.read<String>('expression'),
            reading: row.read<String?>('reading'),
            sentence: row.read<String>('sentence'),
            translation: row.read<String?>('translation'),
            definitionJson: row.read<String?>('definition_json'),
            notes: row.read<String?>('notes'),
          ),
          deckPath: row.read<String>('deck_path'),
          cards: cards,
          tags: tags.map((tag) => tag.read<String>('name')).toList(),
          media: {
            for (final media in mediaRows)
              media.read<String>('role'): MediaAsset(
                id: media.read<String>('id'),
                sha256: media.read<String>('sha256'),
                kind: MediaKind.fromValue(media.read<String>('kind')),
                mime: media.read<String>('mime'),
                relativePath: media.read<String>('relative_path'),
                bytes: media.read<int>('bytes'),
                width: media.read<int?>('width'),
                height: media.read<int?>('height'),
                durationMs: media.read<int?>('duration_ms'),
                refCount: media.read<int>('ref_count'),
                createdAt: DateTime.fromMillisecondsSinceEpoch(
                  media.read<int>('created_at'),
                ),
              ),
          },
        ),
      );
    }
    return notes;
  }

  Future<List<ReviewRow>> _reviewsForCard(String cardId) {
    return (_db.select(_db.reviews)
          ..where((table) => table.cardId.equals(cardId))
          ..orderBy([(table) => OrderingTerm.asc(table.reviewedAt)]))
        .get();
  }

  List<String> _exportFields(
    _ExportNote note,
    CardRow card,
    List<String> media,
  ) {
    final definitions = _definitions(note.note.definitionJson);
    if (CardType.fromValue(card.cardType) == CardType.cloze) {
      return [
        '{{c1::${note.note.expression}}}<br>${note.note.sentence}',
        note.note.translation ?? '',
        definitions,
        media.join(' '),
        note.note.notes ?? '',
      ];
    }
    return [
      note.note.expression,
      note.note.reading ?? '',
      note.note.sentence,
      note.note.translation ?? '',
      definitions,
      media.join(' '),
      note.note.notes ?? '',
    ];
  }

  String _definitions(String? raw) {
    if (raw == null || raw.isEmpty) {
      return '';
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        final entries = <String>[];
        for (final item in decoded) {
          if (item is Map) {
            final map = Map<String, dynamic>.from(item);
            final definitions = map['definitions'];
            if (definitions is List) {
              entries.addAll(definitions.whereType<String>());
            }
          }
        }
        return entries.join('<br>');
      }
    } on Object {
      // Fall through to raw text.
    }
    return _stripHtml(raw);
  }

  Map<String, Object?> _exportScheduling(CardRow card, int crt) {
    final state = card.state;
    final type = switch (state) {
      'review' => 2,
      'learning' => 1,
      'relearning' => 3,
      _ => 0,
    };
    final queue = card.suspended ? -1 : type;
    final dueAt = card.dueAt;
    final due = switch (type) {
      2 when dueAt != null => ((dueAt / 1000 - crt) / 86400).floor().clamp(
        0,
        36500,
      ),
      1 || 3 when dueAt != null => dueAt ~/ 1000,
      _ => card.reps,
    };
    return {
      'type': type,
      'queue': queue,
      'due': due,
      'ivl': card.scheduledDays,
      'factor': 2500,
      'reps': card.reps,
      'lapses': card.lapses,
      'left': type == 0 ? 1001 : 0,
    };
  }

  int _ensureExportDeck(String deckPath, Map<String, int> deckIds) {
    final segments = deckPath
        .split('::')
        .map((segment) => segment.trim())
        .where((segment) => segment.isNotEmpty)
        .toList(growable: false);
    var current = '';
    var lastId = 1;
    for (final segment in segments) {
      current = current.isEmpty ? segment : '$current::$segment';
      lastId = deckIds.putIfAbsent(current, () => deckIds.length + 1);
      deckIds.putIfAbsent('__name__$current', () => 0);
    }
    return lastId;
  }

  Map<String, dynamic> _modelsJson(Map<CardType, _ExportModel> models) {
    return {
      for (final entry in models.entries) '${entry.value.id}': entry.value.json,
    };
  }

  Map<String, dynamic> _decksJson(Map<String, int> deckIds) {
    final result = <String, dynamic>{};
    for (final entry in deckIds.entries) {
      if (entry.key.startsWith('__name__')) {
        continue;
      }
      result['${entry.value}'] = {
        'id': entry.value,
        'name': entry.key,
        'mod': DateTime.now().millisecondsSinceEpoch ~/ 1000,
        'usn': 0,
        'desc': '',
        'dyn': 0,
        'collapsed': false,
        'browserCollapsed': false,
        'newToday': [0, 0],
        'revToday': [0, 0],
        'lrnToday': [0, 0],
        'timeToday': [0, 0],
        'conf': 1,
        'extendNew': 10,
        'extendRev': 50,
      };
    }
    if (result.isEmpty) {
      result['1'] = {
        'id': 1,
        'name': 'Default',
        'mod': 0,
        'usn': 0,
        'desc': '',
        'dyn': 0,
        'collapsed': false,
        'browserCollapsed': false,
        'newToday': [0, 0],
        'revToday': [0, 0],
        'lrnToday': [0, 0],
        'timeToday': [0, 0],
        'conf': 1,
        'extendNew': 10,
        'extendRev': 50,
      };
    }
    return result;
  }

  Map<String, dynamic> _deckConfigJson() {
    return {
      '1': {
        'id': 1,
        'name': 'Default',
        'mod': 0,
        'usn': 0,
        'maxTaken': 60,
        'autoplay': true,
        'timer': 0,
        'replayq': true,
        'new': {
          'delays': [1, 10],
          'ints': [1, 4, 0],
          'initialFactor': 2500,
          'order': 1,
          'perDay': 20,
          'bury': false,
        },
        'rev': {
          'perDay': 200,
          'ease4': 1.3,
          'fuzz': 0.05,
          'ivlFct': 1,
          'maxIvl': 36500,
          'bury': false,
          'hardFactor': 1.2,
        },
        'lapse': {
          'delays': [10],
          'mult': 0,
          'minInt': 1,
          'leechFails': 8,
          'leechAction': 0,
        },
        'dyn': false,
      },
    };
  }

  void _createAnkiSchema(Database db) {
    db.execute('''
CREATE TABLE col (
  id integer primary key,
  crt integer not null,
  mod integer not null,
  scm integer not null,
  ver integer not null,
  dty integer not null,
  usn integer not null,
  ls integer not null,
  conf text not null,
  models text not null,
  decks text not null,
  dconf text not null,
  tags text not null
);
CREATE TABLE notes (
  id integer primary key,
  guid text not null,
  mid integer not null,
  mod integer not null,
  usn integer not null,
  tags text not null,
  flds text not null,
  sfld integer not null,
  csum integer not null,
  flags integer not null,
  data text not null
);
CREATE TABLE cards (
  id integer primary key,
  nid integer not null,
  did integer not null,
  ord integer not null,
  mod integer not null,
  usn integer not null,
  type integer not null,
  queue integer not null,
  due integer not null,
  ivl integer not null,
  factor integer not null,
  reps integer not null,
  lapses integer not null,
  left integer not null,
  odue integer not null,
  odid integer not null,
  flags integer not null,
  data text not null
);
CREATE TABLE revlog (
  id integer primary key,
  cid integer not null,
  usn integer not null,
  ease integer not null,
  ivl integer not null,
  lastIvl integer not null,
  factor integer not null,
  time integer not null,
  type integer not null
);
CREATE TABLE graves (
  usn integer not null,
  oid integer not null,
  type integer not null
);
CREATE INDEX ix_notes_usn ON notes (usn);
CREATE INDEX ix_cards_usn ON cards (usn);
CREATE INDEX ix_revlog_usn ON revlog (usn);
CREATE INDEX ix_cards_nid ON cards (nid);
CREATE INDEX ix_cards_sched ON cards (did, queue, due);
CREATE INDEX ix_revlog_cid ON revlog (cid);
''');
  }

  static _ExportModel _exportModel(CardType type) {
    if (type == CardType.cloze) {
      return _ExportModel(
        id: 4000 + type.index,
        cardType: type,
        name: 'Andillo Cloze',
        fieldNames: const [
          'Text',
          'Translation',
          'Definitions',
          'Media',
          'Notes',
        ],
        templates: const [
          _ExportTemplate(
            name: 'Cloze',
            question: '{{cloze:Text}}',
            answer: '{{cloze:Text}}<br>{{Translation}}',
          ),
        ],
        isCloze: true,
      );
    }
    final (name, templateName) = switch (type) {
      CardType.sentenceRecognition => (
        'Andillo Sentence',
        'Sentence recognition',
      ),
      CardType.listening => ('Andillo Listening', 'Listening'),
      CardType.wordRecognition => ('Andillo Word', 'Word recognition'),
      CardType.cloze => ('Andillo Cloze', 'Cloze'),
    };
    return _ExportModel(
      id: 4000 + type.index,
      cardType: type,
      name: name,
      fieldNames: const [
        'Expression',
        'Reading',
        'Sentence',
        'Translation',
        'Definitions',
        'Media',
        'Notes',
      ],
      templates: [
        _ExportTemplate(
          name: templateName,
          question: type == CardType.listening ? '{{Media}}' : '{{Expression}}',
          answer: '{{FrontSide}}<hr id=answer>{{Sentence}}<br>{{Translation}}<br>{{Definitions}}',
        ),
      ],
    );
  }

  static String _stripHtml(String value) {
    return value
        .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
        .replaceAll(RegExp('<[^>]+>'), '')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .trim();
  }

  static String _stripCloze(String value) {
    return value
        .replaceAllMapped(
          RegExp(r'\{\{c\d+::(.*?)(?:::[^}]*)?\}\}', dotAll: true),
          (match) => match.group(1) ?? '',
        )
        .replaceAll(RegExp(r'\{\{.*?\}\}'), '');
  }

  static List<String> _mediaReferences(String value) {
    final references = <String>{};
    for (final match in RegExp(
      r'\[sound:([^\]]+)\]',
      caseSensitive: false,
    ).allMatches(value)) {
      references.add(match.group(1)!);
    }
    for (final match in RegExp(
      r'''<img[^>]+src\s*=\s*["']([^"']+)["']''',
      caseSensitive: false,
    ).allMatches(value)) {
      references.add(match.group(1)!);
    }
    return references.toList(growable: false);
  }

  static String _mediaReference(String role, String ankiName) {
    if (role == 'image') {
      return '<img src="$ankiName">';
    }
    return '[sound:$ankiName]';
  }

  static MediaKind? _kindFor(String name) {
    final extension = p.extension(name).toLowerCase();
    return switch (extension) {
      '.jpg' ||
      '.jpeg' ||
      '.png' ||
      '.gif' ||
      '.webp' ||
      '.avif' ||
      '.svg' => MediaKind.image,
      '.mp3' ||
      '.ogg' ||
      '.oga' ||
      '.wav' ||
      '.m4a' ||
      '.flac' ||
      '.aac' => MediaKind.audio,
      '.mp4' || '.webm' || '.mkv' || '.mov' || '.m4v' => MediaKind.video,
      _ => null,
    };
  }

  static String _mimeFor(String name, MediaKind kind) {
    return switch (p.extension(name).toLowerCase()) {
      '.png' => 'image/png',
      '.gif' => 'image/gif',
      '.webp' => 'image/webp',
      '.avif' => 'image/avif',
      '.svg' => 'image/svg+xml',
      '.mp3' => 'audio/mpeg',
      '.ogg' || '.oga' => 'audio/ogg',
      '.wav' => 'audio/wav',
      '.flac' => 'audio/flac',
      '.aac' => 'audio/aac',
      '.mp4' || '.m4v' => 'video/mp4',
      '.webm' => 'video/webm',
      '.mkv' => 'video/x-matroska',
      '.mov' => 'video/quicktime',
      _ => kind.mime,
    };
  }

  static int _checksum(String value) {
    final digest = sha1.convert(utf8.encode(_stripHtml(value))).toString();
    return int.parse(digest.substring(0, 8), radix: 16);
  }

  static String _shortGuid(String value) {
    return sha1.convert(utf8.encode(value)).toString().substring(0, 16);
  }
}

class _MappedNote {
  _MappedNote({
    required this.note,
    required this.model,
    required this.guid,
    required this.expression,
    required this.reading,
    required this.sentence,
    required this.translation,
    required this.notes,
    required this.definitions,
    required this.tags,
    required this.deckPath,
    required this.mediaReferences,
    required this.cards,
    required this.supported,
    required this.warnings,
  });

  factory _MappedNote.unsupported(AnkiNote note, String warning) {
    return _MappedNote(
      note: note,
      model: const AnkiModel(
        id: 0,
        name: 'Unsupported',
        type: 0,
        fields: [],
        templates: [],
      ),
      guid: note.guid,
      expression: '',
      reading: null,
      sentence: '',
      translation: null,
      notes: null,
      definitions: const [],
      tags: const [],
      deckPath: 'Anki',
      mediaReferences: const [],
      cards: const [],
      supported: false,
      warnings: [warning],
    );
  }

  final AnkiNote note;
  final AnkiModel model;
  final String guid;
  final String expression;
  final String? reading;
  final String sentence;
  final String? translation;
  final String? notes;
  final List<String> definitions;
  final List<String> tags;
  final String deckPath;
  final List<String> mediaReferences;
  final List<_MappedCard> cards;
  final bool supported;
  final List<String> warnings;

  String? get warning => warnings.isEmpty ? null : warnings.join('; ');
}

class _MappedCard {
  const _MappedCard({
    required this.ankiId,
    required this.cardType,
    required this.card,
    required this.state,
  });

  final int ankiId;
  final CardType cardType;
  final AnkiCard? card;
  final String state;
}

class _ImportNoteResult {
  const _ImportNoteResult({required this.cards, required this.media});

  final int cards;
  final int media;
}

class _ExportNote {
  const _ExportNote({
    required this.note,
    required this.deckPath,
    required this.cards,
    required this.tags,
    required this.media,
  });

  final _ExportNoteData note;
  final String deckPath;
  final List<CardRow> cards;
  final List<String> tags;
  final Map<String, MediaAsset> media;
}

class _ExportNoteData {
  const _ExportNoteData({
    required this.guid,
    required this.expression,
    required this.reading,
    required this.sentence,
    required this.translation,
    required this.definitionJson,
    required this.notes,
  });

  final String guid;
  final String expression;
  final String? reading;
  final String sentence;
  final String? translation;
  final String? definitionJson;
  final String? notes;
}

class _ExportModel {
  const _ExportModel({
    required this.id,
    required this.cardType,
    required this.name,
    required this.fieldNames,
    required this.templates,
    this.isCloze = false,
  });

  final int id;
  final CardType cardType;
  final String name;
  final List<String> fieldNames;
  final List<_ExportTemplate> templates;
  final bool isCloze;

  Map<String, dynamic> get json => {
    'id': id,
    'name': name,
    'type': isCloze ? 1 : 0,
    'mod': 0,
    'usn': 0,
    'sortf': 0,
    'did': 1,
    'tmpls': [
      for (var index = 0; index < templates.length; index++)
        {
          'name': templates[index].name,
          'ord': index,
          'qfmt': templates[index].question,
          'afmt': templates[index].answer,
          'bqfmt': '',
          'bafmt': '',
          'did': null,
          'bfont': '',
          'bsize': 0,
        },
    ],
    'flds': [
      for (var index = 0; index < fieldNames.length; index++)
        {
          'name': fieldNames[index],
          'ord': index,
          'sticky': false,
          'rtl': false,
          'font': 'Arial',
          'size': 20,
          'media': <String>[],
        },
    ],
    'css':
        '.card { font-family: arial; font-size: 20px; text-align: center; '
        'color: black; background-color: white; }',
    'latexPre': '',
    'latexPost': '',
    'latexsvg': false,
    'req': [
      [
        0,
        'any',
        [0],
      ],
    ],
    'tags': <String>[],
    'vers': <String>[],
  };
}

class _ExportTemplate {
  const _ExportTemplate({
    required this.name,
    required this.question,
    required this.answer,
  });

  final String name;
  final String question;
  final String answer;
}
