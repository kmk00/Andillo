import 'dart:io';

import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/media/media_models.dart';
import 'package:andillo/core/media/media_repository.dart';
import 'package:andillo/core/media/media_store.dart';
import 'package:andillo/features/mining/data/mining_repository.dart';
import 'package:andillo/features/mining/domain/mining_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  test('links media, tracks ref counts and garbage collects orphans', () async {
    final root = await Directory.systemTemp.createTemp('andillo-media-repo-');
    final nested = Directory(p.join(root.path, 'source'));
    await nested.create();
    final source = File(p.join(nested.path, 'clip.m4a'))
      ..writeAsBytesSync(List<int>.generate(64, (index) => index));
    final database = AppDatabase.memory();
    addTearDown(() async {
      await database.close();
      if (root.existsSync()) {
        await root.delete(recursive: true);
      }
    });

    final mining = MiningRepository(database);
    final deckId = await mining.ensureDefaultDeck();
    final first = await mining.createNote(
      NoteInput(
        deckId: deckId,
        draft: const MiningDraft(expression: 'a', sentence: 'a'),
      ),
    );
    final second = await mining.createNote(
      NoteInput(
        deckId: deckId,
        draft: const MiningDraft(expression: 'b', sentence: 'b'),
      ),
    );

    final repository = MediaRepository(database);
    final store = MediaStore(root);
    final stored = await store.storeFile(source, kind: MediaKind.audio);
    final asset = await repository.register(stored);
    final duplicate = await repository.register(stored);
    expect(duplicate.id, asset.id);

    await repository.link(first, asset.id, role: 'sentence_audio');
    await repository.link(second, asset.id, role: 'sentence_audio');
    var assetAfter = await repository.getAsset(asset.id);
    expect(assetAfter!.refCount, 2);

    final firstMedia = await repository.mediaForNote(first);
    expect(firstMedia['sentence_audio']?.id, asset.id);

    await repository.unlink(first, role: 'sentence_audio');
    assetAfter = await repository.getAsset(asset.id);
    expect(assetAfter!.refCount, 1);

    await repository.unlink(second, role: 'sentence_audio');
    assetAfter = await repository.getAsset(asset.id);
    expect(assetAfter!.refCount, 0);

    final removed = await repository.collectGarbage(
      minimumAge: Duration.zero,
      store: store,
    );
    expect(removed, 1);
    expect(await repository.getAsset(asset.id), isNull);
    expect(File(p.join(root.path, asset.relativePath)).existsSync(), isFalse);
  });
}
