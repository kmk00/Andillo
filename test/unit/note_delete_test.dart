import 'dart:io';

import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/media/media_models.dart';
import 'package:andillo/core/media/media_repository.dart';
import 'package:andillo/core/media/media_store.dart';
import 'package:andillo/features/mining/data/mining_repository.dart';
import 'package:andillo/features/mining/domain/mining_models.dart';
import 'package:drift/drift.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  test('deleting a note with media and cards cascades cleanly', () async {
    final root = Directory.systemTemp.createTempSync('andillo-note-delete-');
    final database = AppDatabase.memory();
    addTearDown(() async {
      await database.close();
      root.deleteSync(recursive: true);
    });
    final mining = MiningRepository(database);
    final deckId = await mining.ensureDefaultDeck();
    final noteId = await mining.createNote(
      NoteInput(
        deckId: deckId,
        draft: const MiningDraft(
          expression: '映画',
          sentence: '映画を見ました。',
          sourcePath: '/tmp/source.mkv',
          sourceTimestampMs: 1000,
          sentenceEndMs: 2000,
        ),
      ),
    );
    final store = MediaStore(root);
    final media = MediaRepository(database);
    final source = File(p.join(root.path, 'clip.m4a'))
      ..writeAsBytesSync([1, 2, 3]);
    final asset = await media.register(
      await store.storeFile(source, kind: MediaKind.audio),
    );
    await media.link(noteId, asset.id, role: 'sentence_audio');
    await database
        .into(database.mediaJobs)
        .insert(
          MediaJobsCompanion.insert(
            id: 'job-1',
            noteId: Value(noteId),
            kind: 'audio',
            payloadJson: '{}',
            createdAt: DateTime.now().millisecondsSinceEpoch,
          ),
        );

    await mining.deleteNote(noteId);

    expect(await mining.getNotes(), isEmpty);
    final cards = await database.select(database.cards).get();
    expect(cards, isEmpty);
    final links = await database.select(database.noteMedia).get();
    expect(links, isEmpty);
    final jobs = await database.select(database.mediaJobs).get();
    expect(jobs, isEmpty);
    final after = await media.getAsset(asset.id);
    expect(after?.refCount, 0);
  });
}
