import 'dart:io';

import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/media/media_models.dart';
import 'package:andillo/core/media/media_repository.dart';
import 'package:andillo/core/media/media_store.dart';
import 'package:andillo/features/mining/data/mining_repository.dart';
import 'package:andillo/features/mining/domain/mining_models.dart';
import 'package:andillo/features/settings/data/backup_service.dart';
import 'package:andillo/features/word_notes/data/word_note_repository.dart';
import 'package:andillo/features/word_notes/domain/word_note_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  test('backup and restore round-trip database and media', () async {
    final support = await Directory.systemTemp.createTemp('andillo-backup-');
    final databasePath = p.join(support.path, 'andillo.sqlite');
    final database = AppDatabase.open(databasePath);
    addTearDown(() async {
      await database.close();
      if (support.existsSync()) {
        await support.delete(recursive: true);
      }
    });

    final mining = MiningRepository(database);
    final deckId = await mining.ensureDefaultDeck();
    final noteId = await mining.createNote(
      NoteInput(
        deckId: deckId,
        draft: const MiningDraft(expression: '映画', sentence: '映画を見ました。'),
      ),
    );
    await WordNoteRepository(database).create(
      const WordNoteInput(
        expression: '映画',
        reading: 'えいが',
        title: 'Mnemonic',
        body: 'A **moving** picture.',
        origin: WordNoteOrigin.ai,
        aiAction: 'explain_word',
      ),
    );
    final source = File(p.join(support.path, 'clip.m4a'))
      ..writeAsBytesSync(List<int>.generate(32, (index) => index));
    final store = MediaStore(support);
    final stored = await store.storeFile(source, kind: MediaKind.audio);
    final media = MediaRepository(database);
    final asset = await media.register(stored);
    await media.link(noteId, asset.id, role: 'sentence_audio');
    final backgrounds = Directory(p.join(support.path, 'backgrounds'))
      ..createSync(recursive: true);
    File(p.join(backgrounds.path, 'custom.png'))
        .writeAsBytesSync(const [1, 2, 3, 4]);
    final quizClips = Directory(p.join(support.path, 'quizzes', 'quiz-1'))
      ..createSync(recursive: true);
    File(p.join(quizClips.path, 'q1.mp4')).writeAsBytesSync(const [5, 6, 7, 8]);

    final service = BackupService(
      supportDirectory: support,
      databasePath: databasePath,
      database: database,
      mediaRepository: media,
      store: store,
    );
    final backup = await service.create(
      output: File(p.join(support.path, 'test.zip')),
    );
    expect(backup.bytes, greaterThan(0));
    await database.close();

    final target = await Directory.systemTemp.createTemp('andillo-restore-');
    addTearDown(() async {
      if (target.existsSync()) {
        await target.delete(recursive: true);
      }
    });
    await service.restoreTo(backup.file, target);
    final restoredDb = File(p.join(target.path, 'andillo.sqlite'));
    expect(restoredDb.existsSync(), isTrue);
    expect(File(p.join(target.path, asset.relativePath)).existsSync(), isTrue);
    expect(
      File(p.join(target.path, 'backgrounds', 'custom.png')).existsSync(),
      isTrue,
    );
    expect(
      File(p.join(target.path, 'quizzes', 'quiz-1', 'q1.mp4')).existsSync(),
      isTrue,
    );
    final restored = AppDatabase.open(restoredDb.path);
    addTearDown(restored.close);
    final notes = await MiningRepository(restored).getNotes();
    expect(notes.single.expression, '映画');
    final wordNotes = await WordNoteRepository(restored)
        .listForExpression('映画');
    expect(wordNotes, hasLength(1));
    expect(wordNotes.single.title, 'Mnemonic');
    expect(wordNotes.single.isAi, isTrue);
  });

  test('staged restore is applied on next start', () async {
    final support = await Directory.systemTemp.createTemp('andillo-stage-');
    addTearDown(() async {
      if (support.existsSync()) {
        await support.delete(recursive: true);
      }
    });
    final staging = Directory(p.join(support.path, 'restore-staging'));
    await staging.create();
    final db = File(p.join(staging.path, 'andillo.sqlite'))
      ..writeAsStringSync('staged-db');
    final mediaDir = Directory(p.join(staging.path, 'media', 'aa'))
      ..createSync(recursive: true);
    File(p.join(mediaDir.path, 'clip.m4a')).writeAsStringSync('clip');
    final stagedBackgrounds = Directory(p.join(staging.path, 'backgrounds'))
      ..createSync(recursive: true);
    File(p.join(stagedBackgrounds.path, 'custom.png'))
        .writeAsStringSync('image');
    File(p.join(support.path, 'restore-pending')).writeAsStringSync('x');
    // Simulate the current installation having old data.
    File(p.join(support.path, 'andillo.sqlite')).writeAsStringSync('old');
    Directory(p.join(support.path, 'media', 'old')).createSync(recursive: true);
    Directory(p.join(support.path, 'backgrounds', 'old'))
        .createSync(recursive: true);

    await BackupService.applyStagedRestore(support);

    expect(
      File(p.join(support.path, 'andillo.sqlite')).readAsStringSync(),
      'staged-db',
    );
    expect(
      File(p.join(support.path, 'media', 'aa', 'clip.m4a')).existsSync(),
      isTrue,
    );
    expect(
      Directory(p.join(support.path, 'media', 'old')).existsSync(),
      isFalse,
    );
    expect(
      File(p.join(support.path, 'backgrounds', 'custom.png')).existsSync(),
      isTrue,
    );
    expect(
      Directory(p.join(support.path, 'backgrounds', 'old')).existsSync(),
      isFalse,
    );
    expect(File(p.join(support.path, 'restore-pending')).existsSync(), isFalse);
    expect(staging.existsSync(), isFalse);
    expect(db.existsSync(), isFalse);
  });
}
