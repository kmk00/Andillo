import 'dart:convert';
import 'dart:io';

import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/media/media_repository.dart';
import 'package:andillo/core/media/media_store.dart';
import 'package:andillo/features/anki/data/anki_service.dart';
import 'package:andillo/features/anki/domain/anki_models.dart';
import 'package:andillo/features/mining/data/mining_repository.dart';
import 'package:andillo/features/mining/domain/mining_models.dart';
import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';

void main() {
  test('imports decks, notes, tags, cards, scheduling and media', () async {
    final package = await _writeFixturePackage();
    final root = await Directory.systemTemp.createTemp('andillo-anki-root-');
    final database = AppDatabase.memory();
    addTearDown(() async {
      await database.close();
      if (root.existsSync()) {
        await root.delete(recursive: true);
      }
      if (package.existsSync()) {
        await package.delete();
      }
    });
    final store = MediaStore(root);
    final media = MediaRepository(database);
    final mining = MiningRepository(database);
    final service = AnkiService(database, mining, media, store);

    final preview = await service.previewImport(package);
    expect(preview.noteCount, 1);
    expect(preview.cardCount, 2);
    expect(preview.mediaReferenceCount, 2);
    expect(preview.decks.map((deck) => deck.name), ['Anime::Frieren']);
    expect(preview.tags, containsAll(['jlpt::n2', 'source::anime']));

    final result = await service.importPackage(package);
    expect(result.importedNotes, 1);
    expect(result.importedCards, 2);
    expect(result.importedMedia, 2);
    expect(result.createdDecks, 2);

    final notes = await mining.getNotes();
    expect(notes, hasLength(1));
    expect(notes.single.expression, '映画');
    expect(
      notes.single.cardTypes,
      containsAll(['sentence_recognition', 'listening']),
    );
    expect(notes.single.tags, containsAll(['jlpt::n2', 'source::anime']));

    final noteMedia = await media.mediaForNote(notes.single.id);
    expect(noteMedia.keys, containsAll(['sentence_audio', 'image']));
    expect(File(store.fileFor(noteMedia['image']!).path).existsSync(), isTrue);

    final cards = await database.select(database.cards).get();
    final review = cards.firstWhere((card) => card.state == 'review');
    expect(review.dueAt, isNotNull);
    expect(review.scheduledDays, 7);
    expect(review.reps, 5);

    final again = await service.previewImport(package);
    expect(again.duplicateNoteCount, 1);
    final skipped = await service.importPackage(package);
    expect(skipped.skippedNotes, 1);
    expect(await mining.getNotes(), hasLength(1));

    final updated = await service.importPackage(
      package,
      options: const AnkiImportOptions(
        duplicatePolicy: AnkiDuplicatePolicy.update,
      ),
    );
    expect(updated.updatedNotes, 1);
    expect(await mining.getNotes(), hasLength(1));
  });

  test('exported .apkg opens as a valid Anki collection', () async {
    final root = await Directory.systemTemp.createTemp('andillo-anki-root-');
    final database = AppDatabase.memory();
    addTearDown(() async {
      await database.close();
      if (root.existsSync()) {
        await root.delete(recursive: true);
      }
    });
    final store = MediaStore(root);
    final media = MediaRepository(database);
    final mining = MiningRepository(database);
    final service = AnkiService(database, mining, media, store);

    final deckId = await mining.ensureDefaultDeck();
    final child = await mining.createDeck('Frieren', parentId: deckId);
    await mining.createNote(
      NoteInput(
        deckId: child,
        draft: const MiningDraft(
          expression: '魔法',
          reading: 'まほう',
          sentence: '魔法を使いました。',
          translation: 'I used magic.',
          definitions: [
            MiningDefinition(
              source: 'Test',
              expression: '魔法',
              definitions: ['magic', 'spell'],
            ),
          ],
        ),
        tags: const ['jlpt::n3'],
        cardTypes: const [CardType.sentenceRecognition, CardType.listening],
      ),
    );

    final output = File(p.join(root.path, 'export.apkg'));
    final result = await service.exportDeck(output);
    expect(result.notes, 2);
    expect(result.cards, 2);
    expect(output.existsSync(), isTrue);
    expect(result.bytes, greaterThan(0));

    final archive = ZipDecoder().decodeBytes(await output.readAsBytes());
    final collection = archive.find('collection.anki2');
    expect(collection, isNotNull);
    final temp = await Directory.systemTemp.createTemp('andillo-anki-check-');
    addTearDown(() async {
      if (temp.existsSync()) {
        await temp.delete(recursive: true);
      }
    });
    final dbFile = File(p.join(temp.path, 'collection.anki2'));
    await dbFile.writeAsBytes(collection!.content);
    final db = sqlite3.open(dbFile.path);
    addTearDown(db.close);
    expect(db.select('SELECT COUNT(*) AS c FROM notes').first['c'], 2);
    expect(db.select('SELECT COUNT(*) AS c FROM cards').first['c'], 2);
    final col = db.select('SELECT models, decks FROM col').first;
    final models = jsonDecode('${col['models']}') as Map<String, dynamic>;
    final decks = jsonDecode('${col['decks']}') as Map<String, dynamic>;
    expect(models, hasLength(2));
    expect(
      decks.values.map((deck) => (deck as Map)['name']),
      containsAll(['Anime', 'Anime::Frieren']),
    );

    final reimportRoot = await Directory.systemTemp.createTemp(
      'andillo-anki-re-',
    );
    final reimportDatabase = AppDatabase.memory();
    addTearDown(() async {
      await reimportDatabase.close();
      if (reimportRoot.existsSync()) {
        await reimportRoot.delete(recursive: true);
      }
    });
    final reimportService = AnkiService(
      reimportDatabase,
      MiningRepository(reimportDatabase),
      MediaRepository(reimportDatabase),
      MediaStore(reimportRoot),
    );
    final reimported = await reimportService.importPackage(output);
    expect(reimported.importedNotes, 2);
    final imported = await MiningRepository(reimportDatabase).getNotes();
    expect(imported.map((note) => note.expression), everyElement('魔法'));
    expect(
      imported.expand((note) => note.cardTypes),
      containsAll(['sentence_recognition', 'listening']),
    );
    expect(imported.expand((note) => note.tags), contains('jlpt::n3'));
  });
}

Future<File> _writeFixturePackage() async {
  final directory = await Directory.systemTemp.createTemp(
    'andillo-anki-fixture-',
  );
  final collection = File(p.join(directory.path, 'collection.anki2'));
  final db = sqlite3.open(collection.path);
  _createSchema(db);
  final now = DateTime.now();
  final crt = now.millisecondsSinceEpoch ~/ 1000 - 86400;
  final model = {
    'id': 1001,
    'name': 'Japanese Mining',
    'type': 0,
    'mod': 0,
    'usn': 0,
    'sortf': 0,
    'did': 1,
    'tmpls': [
      {
        'name': 'Recognition',
        'ord': 0,
        'qfmt': '{{Expression}}',
        'afmt': '{{FrontSide}}<hr>{{Sentence}}',
      },
      {
        'name': 'Listening',
        'ord': 1,
        'qfmt': '{{Audio}}',
        'afmt': '{{FrontSide}}<hr>{{Sentence}}',
      },
    ],
    'flds': [
      {'name': 'Expression', 'ord': 0},
      {'name': 'Reading', 'ord': 1},
      {'name': 'Sentence', 'ord': 2},
      {'name': 'Translation', 'ord': 3},
      {'name': 'Definition', 'ord': 4},
      {'name': 'Audio', 'ord': 5},
      {'name': 'Image', 'ord': 6},
    ],
    'css': '',
    'req': [
      [
        0,
        'any',
        [0],
      ],
    ],
  };
  final decks = {
    '1': {'id': 1, 'name': 'Anime::Frieren'},
  };
  db.execute(
    'INSERT INTO col (id, crt, mod, scm, ver, dty, usn, ls, conf, models, '
    'decks, dconf, tags) VALUES (1, ?, 0, 0, 11, 0, 0, 0, ?, ?, ?, ?, ?)',
    [
      crt,
      '{}',
      jsonEncode({'1001': model}),
      jsonEncode(decks),
      '{}',
      '{}',
    ],
  );
  final fields = [
    '映画',
    'えいが',
    '昨日は友達と新しい映画を見ました。',
    'I watched a new movie yesterday.',
    '<b>movie</b><br>film',
    '[sound:voice.mp3]',
    '<img src="pic.png">',
  ];
  db
    ..execute(
      'INSERT INTO notes (id, guid, mid, mod, usn, tags, flds, sfld, csum, '
      'flags, data) VALUES (1, ?, 1001, 0, 0, ?, ?, ?, 0, 0, ?)',
      [
        'anki-guid-1',
        ' jlpt::n2 source::anime ',
        fields.join('\x1f'),
        '映画',
        '',
      ],
    )
    ..execute(
      'INSERT INTO cards (id, nid, did, ord, mod, usn, type, queue, due, ivl, '
      'factor, reps, lapses, left, odue, odid, flags, data) VALUES '
      '(1, 1, 1, 0, 0, 0, 0, 0, 1, 0, 2500, 0, 0, 1001, 0, 0, 0, ?)',
      [''],
    )
    ..execute(
      'INSERT INTO cards (id, nid, did, ord, mod, usn, type, queue, due, ivl, '
      'factor, reps, lapses, left, odue, odid, flags, data) VALUES '
      '(2, 1, 1, 1, 0, 0, 2, 2, 2, 7, 2500, 5, 1, 0, 0, 0, 0, ?)',
      [''],
    )
    ..close();

  final archive = Archive();
  final dbBytes = await collection.readAsBytes();
  archive.addFile(ArchiveFile('collection.anki2', dbBytes.length, dbBytes));
  final media = {'0': 'voice.mp3', '1': 'pic.png'};
  final mediaJson = utf8.encode(jsonEncode(media));
  archive.addFile(ArchiveFile('media', mediaJson.length, mediaJson));
  final audio = utf8.encode('fake-mp3');
  archive.addFile(ArchiveFile('0', audio.length, audio));
  final image = utf8.encode('fake-png');
  archive.addFile(ArchiveFile('1', image.length, image));
  final target = File('${directory.path}.apkg');
  final bytes = ZipEncoder().encode(archive);
  await target.writeAsBytes(bytes);
  await directory.delete(recursive: true);
  return target;
}

void _createSchema(Database db) {
  db.execute('''
CREATE TABLE col (id integer primary key, crt integer not null,
  mod integer not null, scm integer not null, ver integer not null,
  dty integer not null, usn integer not null, ls integer not null,
  conf text not null, models text not null, decks text not null,
  dconf text not null, tags text not null);
CREATE TABLE notes (id integer primary key, guid text not null,
  mid integer not null, mod integer not null, usn integer not null,
  tags text not null, flds text not null, sfld integer not null,
  csum integer not null, flags integer not null, data text not null);
CREATE TABLE cards (id integer primary key, nid integer not null,
  did integer not null, ord integer not null, mod integer not null,
  usn integer not null, type integer not null, queue integer not null,
  due integer not null, ivl integer not null, factor integer not null,
  reps integer not null, lapses integer not null, left integer not null,
  odue integer not null, odid integer not null, flags integer not null,
  data text not null);
''');
}
