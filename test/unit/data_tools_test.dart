import 'dart:io';

import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/logging/app_logger.dart';
import 'package:andillo/core/media/media_models.dart';
import 'package:andillo/core/media/media_repository.dart';
import 'package:andillo/core/media/media_store.dart';
import 'package:andillo/features/ai/data/ai_conversation_repository.dart';
import 'package:andillo/features/mining/data/mining_repository.dart';
import 'package:andillo/features/mining/domain/mining_models.dart';
import 'package:andillo/features/settings/data/data_tools.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  test('media usage, verification, GC and user-data reset', () async {
    final root = Directory.systemTemp.createTempSync('andillo-data-');
    final database = AppDatabase.memory();
    addTearDown(() async {
      await database.close();
      if (root.existsSync()) {
        root.deleteSync(recursive: true);
      }
    });

    final mining = MiningRepository(database);
    final deckId = await mining.ensureDefaultDeck();
    final noteId = await mining.createNote(
      NoteInput(
        deckId: deckId,
        draft: const MiningDraft(expression: '映画', sentence: '映画。'),
      ),
    );
    final store = MediaStore(root);
    final source = File(p.join(root.path, 'clip.m4a'))
      ..writeAsBytesSync(List<int>.filled(100, 1));
    final stored = await store.storeFile(source, kind: MediaKind.audio);
    final media = MediaRepository(database);
    final asset = await media.register(stored);
    await media.link(noteId, asset.id, role: 'sentence_audio');
    final tools = DataTools(
      database,
      media,
      store,
      AiConversationRepository(database),
    );

    var usage = await tools.mediaUsage();
    expect(usage.totalCount, 1);
    expect(usage.totalBytes, 100);
    expect(await tools.verifyMedia(), isEmpty);

    File(store.fileFor(asset).path).deleteSync();
    expect(await tools.verifyMedia(), hasLength(1));

    await media.unlink(noteId, role: 'sentence_audio');
    expect(await tools.collectGarbage(), 1);
    usage = await tools.mediaUsage();
    expect(usage.totalCount, 0);

    await tools.resetUserData();
    expect(await mining.getNotes(), isEmpty);
    expect(await mining.getDecks(), isEmpty);
  });

  test('rotateForTesting keeps bounded log history', () async {
    final directory = Directory.systemTemp.createTempSync('andillo-log-');
    addTearDown(() {
      if (directory.existsSync()) {
        directory.deleteSync(recursive: true);
      }
    });
    final file = File(p.join(directory.path, 'andillo.log'))
      ..writeAsStringSync('x' * 20);
    for (var index = 1; index <= 4; index++) {
      File(p.join(directory.path, 'andillo.log.$index'))
          .writeAsStringSync('old$index');
    }
    await AppLogger.rotateForTesting(file, maxBytes: 10);
    expect(file.existsSync(), isFalse);
    expect(
      File(p.join(directory.path, 'andillo.log.1')).readAsStringSync().length,
      20,
    );
    expect(
      File(p.join(directory.path, 'andillo.log.4')).readAsStringSync(),
      'old3',
    );
    expect(File(p.join(directory.path, 'andillo.log.5')).existsSync(), isFalse);
  });
}
