import 'dart:convert';
import 'dart:io';

import 'package:andillo/features/anki/domain/anki_models.dart';
import 'package:archive/archive.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';

class AnkiModelField {
  const AnkiModelField({required this.name, required this.ord});

  final String name;
  final int ord;
}

class AnkiModelTemplate {
  const AnkiModelTemplate({required this.name, required this.ord});

  final String name;
  final int ord;
}

class AnkiModel {
  const AnkiModel({
    required this.id,
    required this.name,
    required this.type,
    required this.fields,
    required this.templates,
  });

  final int id;
  final String name;

  /// Anki model type: 0 = standard, 1 = cloze.
  final int type;
  final List<AnkiModelField> fields;
  final List<AnkiModelTemplate> templates;

  bool get isCloze => type == 1;

  String? fieldNameAt(int ord) {
    for (final field in fields) {
      if (field.ord == ord) {
        return field.name;
      }
    }
    return null;
  }

  String? templateNameAt(int ord) {
    for (final template in templates) {
      if (template.ord == ord) {
        return template.name;
      }
    }
    return null;
  }
}

class AnkiDeck {
  const AnkiDeck({required this.id, required this.name});

  final int id;
  final String name;
}

class AnkiCard {
  const AnkiCard({
    required this.id,
    required this.noteId,
    required this.deckId,
    required this.ord,
    required this.type,
    required this.queue,
    required this.due,
    required this.interval,
    required this.factor,
    required this.reps,
    required this.lapses,
    required this.left,
  });

  final int id;
  final int noteId;
  final int deckId;
  final int ord;
  final int type;
  final int queue;
  final int due;
  final int interval;
  final int factor;
  final int reps;
  final int lapses;
  final int left;
}

class AnkiNote {
  const AnkiNote({
    required this.id,
    required this.guid,
    required this.modelId,
    required this.fields,
    required this.tags,
    required this.cards,
  });

  final int id;
  final String guid;
  final int modelId;
  final List<String> fields;
  final List<String> tags;
  final List<AnkiCard> cards;
}

class AnkiPackage {
  AnkiPackage({
    required this.directory,
    required this.notes,
    required this.models,
    required this.decks,
    required this.collectionCreatedAt,
    required this.mediaFiles,
    required this.warnings,
  });

  final Directory directory;
  final List<AnkiNote> notes;
  final Map<int, AnkiModel> models;
  final Map<int, AnkiDeck> decks;

  /// Anki `col.crt`: collection creation time in epoch seconds.
  final int collectionCreatedAt;

  /// Original Anki media name -> extracted temp file.
  final Map<String, File> mediaFiles;
  final List<String> warnings;

  Future<void> dispose() async {
    if (directory.existsSync()) {
      await directory.delete(recursive: true);
    }
  }
}

/// Reads the legacy SQLite-based Anki package format (`.apkg`).
///
/// Modern Anki can also store `collection.anki21b` compressed with zstd. When
/// the `zstd` executable is available we transparently decompress it; otherwise
/// the caller gets an explicit, actionable [AnkiFormatException].
class AnkiPackageReader {
  AnkiPackageReader({this.zstdExecutable = 'zstd'});

  final String zstdExecutable;

  Future<AnkiPackage> read(File packageFile) async {
    if (!packageFile.existsSync()) {
      throw AnkiFormatException('Package not found: ${packageFile.path}');
    }
    final Archive archive;
    try {
      archive = ZipDecoder().decodeBytes(await packageFile.readAsBytes());
    } on Object catch (error) {
      throw AnkiFormatException('Not a valid .apkg ZIP file: $error');
    }

    final directory = await Directory.systemTemp.createTemp('andillo-anki-');
    try {
      final warnings = <String>[];
      final collection = await _extractCollection(archive, directory, warnings);
      final mediaFiles = await _extractMedia(archive, directory, warnings);

      final db = sqlite3.open(collection.path);
      try {
        final col = _readCollectionRow(db);
        final models = _readModels(col);
        final decks = _readDecks(col);
        final notes = _readNotes(db, models, warnings);
        return AnkiPackage(
          directory: directory,
          notes: notes,
          models: models,
          decks: decks,
          collectionCreatedAt: _int(col['crt']) ?? 0,
          mediaFiles: mediaFiles,
          warnings: warnings,
        );
      } on AnkiFormatException {
        rethrow;
      } on Object catch (error) {
        throw AnkiFormatException('Could not read Anki collection: $error');
      } finally {
        db.close();
      }
    } on Object {
      if (directory.existsSync()) {
        await directory.delete(recursive: true);
      }
      rethrow;
    }
  }

  Future<File> _extractCollection(
    Archive archive,
    Directory directory,
    List<String> warnings,
  ) async {
    const candidates = [
      'collection.anki21b',
      'collection.anki21',
      'collection.anki2',
    ];
    ArchiveFile? entry;
    String? entryName;
    for (final name in candidates) {
      final found = archive.find(name);
      if (found != null) {
        entry = found;
        entryName = name;
        break;
      }
    }
    if (entry == null || entryName == null) {
      throw const AnkiFormatException(
        'The package does not contain collection.anki2/anki21/anki21b. '
        'Only Anki collection packages are supported (not plain media ZIPs).',
      );
    }
    final target = File(p.join(directory.path, 'collection.sqlite'));
    var bytes = entry.content;
    if (entryName.endsWith('b')) {
      final compressed = File(p.join(directory.path, 'collection.anki21b'));
      await compressed.writeAsBytes(bytes, flush: true);
      final result = await Process.run(zstdExecutable, [
        '-d',
        '-q',
        '-f',
        compressed.path,
        '-o',
        target.path,
      ]);
      if (result.exitCode != 0) {
        throw AnkiFormatException(
          'This .apkg uses zstd-compressed collection.anki21b and the '
          '"$zstdExecutable" executable could not decompress it. Install zstd '
          'or export from Anki with the legacy .apkg format. '
          'Details: ${result.stderr}',
        );
      }
      bytes = await target.readAsBytes();
    }
    await target.writeAsBytes(bytes, flush: true);
    if (target.lengthSync() < 16) {
      throw const AnkiFormatException('The Anki collection is empty.');
    }
    return target;
  }

  Future<Map<String, File>> _extractMedia(
    Archive archive,
    Directory directory,
    List<String> warnings,
  ) async {
    final mediaEntry = archive.find('media');
    if (mediaEntry == null) {
      return const {};
    }
    Map<String, dynamic> mapping;
    try {
      final decoded = jsonDecode(utf8.decode(mediaEntry.content));
      if (decoded is! Map) {
        return const {};
      }
      mapping = Map<String, dynamic>.from(decoded);
    } on Object {
      warnings.add('Could not parse the Anki media index; media was skipped.');
      return const {};
    }
    final mediaDirectory = Directory(p.join(directory.path, 'media'));
    await mediaDirectory.create(recursive: true);
    final files = <String, File>{};
    for (final entry in mapping.entries) {
      final name = entry.value;
      if (name is! String || name.isEmpty) {
        continue;
      }
      final archiveEntry = archive.find(entry.key);
      if (archiveEntry == null) {
        warnings.add('Media entry missing from package: $name');
        continue;
      }
      final safeName = p.basename(name);
      if (safeName.isEmpty || safeName == '.' || safeName == '..') {
        continue;
      }
      final target = File(p.join(mediaDirectory.path, safeName));
      await target.writeAsBytes(archiveEntry.content, flush: true);
      files[name] = target;
    }
    return files;
  }

  Row _readCollectionRow(Database db) {
    final result = db.select('SELECT * FROM col LIMIT 1');
    if (result.isEmpty) {
      throw const AnkiFormatException('The Anki collection has no col row.');
    }
    return result.first;
  }

  Map<int, AnkiModel> _readModels(Row col) {
    final raw = _jsonMap(col['models']);
    final models = <int, AnkiModel>{};
    for (final entry in raw.entries) {
      final id = int.tryParse(entry.key);
      if (id == null || entry.value is! Map) {
        continue;
      }
      final model = Map<String, dynamic>.from(entry.value as Map);
      final fields = <AnkiModelField>[];
      final rawFields = model['flds'];
      if (rawFields is List) {
        for (var index = 0; index < rawFields.length; index++) {
          final rawField = rawFields[index];
          if (rawField is! Map) {
            continue;
          }
          final field = Map<String, dynamic>.from(rawField);
          fields.add(
            AnkiModelField(
              name: '${field['name'] ?? 'Field $index'}',
              ord: _int(field['ord']) ?? index,
            ),
          );
        }
      }
      final templates = <AnkiModelTemplate>[];
      final rawTemplates = model['tmpls'];
      if (rawTemplates is List) {
        for (var index = 0; index < rawTemplates.length; index++) {
          final rawTemplate = rawTemplates[index];
          if (rawTemplate is! Map) {
            continue;
          }
          final template = Map<String, dynamic>.from(rawTemplate);
          templates.add(
            AnkiModelTemplate(
              name: '${template['name'] ?? 'Card $index'}',
              ord: _int(template['ord']) ?? index,
            ),
          );
        }
      }
      fields.sort((a, b) => a.ord.compareTo(b.ord));
      templates.sort((a, b) => a.ord.compareTo(b.ord));
      models[id] = AnkiModel(
        id: id,
        name: '${model['name'] ?? 'Model $id'}',
        type: _int(model['type']) ?? 0,
        fields: fields,
        templates: templates,
      );
    }
    return models;
  }

  Map<int, AnkiDeck> _readDecks(Row col) {
    final raw = _jsonMap(col['decks']);
    final decks = <int, AnkiDeck>{};
    for (final entry in raw.entries) {
      final id = int.tryParse(entry.key);
      if (id == null || entry.value is! Map) {
        continue;
      }
      final deck = Map<String, dynamic>.from(entry.value as Map);
      final name = '${deck['name'] ?? 'Default'}'.trim();
      decks[id] = AnkiDeck(id: id, name: name.isEmpty ? 'Anki' : name);
    }
    return decks;
  }

  List<AnkiNote> _readNotes(
    Database db,
    Map<int, AnkiModel> models,
    List<String> warnings,
  ) {
    final cardsByNote = <int, List<AnkiCard>>{};
    try {
      final cards = db.select(
        'SELECT id, nid, did, ord, type, queue, due, ivl, factor, reps, '
        'lapses, left, odue, odid FROM cards',
      );
      for (final row in cards) {
        final noteId = _int(row['nid']) ?? 0;
        cardsByNote
            .putIfAbsent(noteId, () => [])
            .add(
              AnkiCard(
                id: _int(row['id']) ?? 0,
                noteId: noteId,
                deckId: _int(row['did']) ?? 0,
                ord: _int(row['ord']) ?? 0,
                type: _int(row['type']) ?? 0,
                queue: _int(row['queue']) ?? 0,
                due: _int(row['due']) ?? 0,
                interval: _int(row['ivl']) ?? 0,
                factor: _int(row['factor']) ?? 0,
                reps: _int(row['reps']) ?? 0,
                lapses: _int(row['lapses']) ?? 0,
                left: _int(row['left']) ?? 0,
              ),
            );
      }
    } on Object catch (error) {
      warnings.add('Could not read Anki cards: $error');
    }

    final notes = <AnkiNote>[];
    final rows = db.select(
      'SELECT id, guid, mid, tags, flds FROM notes ORDER BY id',
    );
    for (final row in rows) {
      final modelId = _int(row['mid']) ?? 0;
      final model = models[modelId];
      if (model == null) {
        warnings.add('Note ${row['id']} references an unknown note type.');
      }
      final rawTags = '${row['tags'] ?? ''}';
      final tags = rawTags
          .split(RegExp(r'\s+'))
          .where((tag) => tag.isNotEmpty)
          .toList(growable: false);
      notes.add(
        AnkiNote(
          id: _int(row['id']) ?? 0,
          guid: '${row['guid'] ?? ''}',
          modelId: modelId,
          fields: '${row['flds'] ?? ''}'.split('\x1f'),
          tags: tags,
          cards: cardsByNote[_int(row['id'])] ?? const [],
        ),
      );
    }
    return notes;
  }

  static Map<String, dynamic> _jsonMap(Object? raw) {
    if (raw == null) {
      return const {};
    }
    try {
      final decoded = jsonDecode('$raw');
      return decoded is Map ? Map<String, dynamic>.from(decoded) : const {};
    } on Object {
      return const {};
    }
  }

  static int? _int(Object? value) {
    if (value is int) {
      return value;
    }
    return int.tryParse('${value ?? ''}');
  }
}
