import 'dart:io';

import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/media/clip_generator.dart';
import 'package:andillo/core/media/ffmpeg_locator.dart';
import 'package:andillo/core/media/ffmpeg_runner.dart';
import 'package:andillo/core/media/media_job_service.dart';
import 'package:andillo/core/media/media_models.dart';
import 'package:andillo/core/media/media_probe.dart';
import 'package:andillo/core/media/media_repository.dart';
import 'package:andillo/core/media/media_store.dart';
import 'package:andillo/features/mining/data/mining_repository.dart';
import 'package:andillo/features/mining/domain/mining_models.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fixtures.dart';

void main() {
  setUpAll(ensureFixtures);

  test('enqueues and processes an audio job with dedupe/link', () async {
    final root = await Directory.systemTemp.createTemp('andillo-jobs-');
    final database = AppDatabase.memory();
    addTearDown(() async {
      await database.close();
      if (root.existsSync()) {
        await root.delete(recursive: true);
      }
    });

    final mining = MiningRepository(database);
    final deckId = await mining.ensureDefaultDeck();
    final noteId = await mining.createNote(
      NoteInput(
        deckId: deckId,
        draft: const MiningDraft(
          expression: '映画',
          sentence: '昨日は友達と新しい映画を見ました。',
          sourcePath: mediaFixture,
          sourceTimestampMs: 1000,
          sentenceEndMs: 2500,
        ),
      ),
    );

    final locator = FfmpegLocator();
    final generator = ClipGenerator(
      runner: FfmpegRunner(locator),
      probe: MediaProbe(locator),
      workDirectory: root,
    );
    final mediaRepository = MediaRepository(database);
    final service = MediaJobService(
      database,
      mediaRepository,
      MediaStore(root),
      generator: generator,
      autoStart: false,
    );

    final ids = await service.enqueueNote(
      noteId: noteId,
      payload: const MediaJobPayload(
        sourcePath: mediaFixture,
        startMs: 1000,
        endMs: 2500,
        role: 'sentence_audio',
      ),
      includeImage: false,
      includeVideo: false,
    );
    expect(ids, hasLength(1));

    await service.processQueue();

    final jobs = await service.getJobs(noteId: noteId);
    expect(jobs, hasLength(1));
    expect(jobs.single.status, MediaJobStatus.done);
    expect(jobs.single.progress, 1);

    final media = await mediaRepository.mediaForNote(noteId);
    expect(media['sentence_audio'], isNotNull);
    expect(media['sentence_audio']!.kind, MediaKind.audio);
    expect(
      File('${root.path}/${media['sentence_audio']!.relativePath}')
          .existsSync(),
      isTrue,
    );
    expect(media['sentence_audio']!.refCount, 1);
  });

  test('processQueue recovers a job left in running state', () async {
    final root = await Directory.systemTemp.createTemp('andillo-jobs-');
    final database = AppDatabase.memory();
    addTearDown(() async {
      await database.close();
      if (root.existsSync()) {
        await root.delete(recursive: true);
      }
    });
    final locator = FfmpegLocator();
    final service = MediaJobService(
      database,
      MediaRepository(database),
      MediaStore(root),
      generator: ClipGenerator(
        runner: FfmpegRunner(locator),
        probe: MediaProbe(locator),
        workDirectory: root,
      ),
      autoStart: false,
    );
    final id = await service.enqueue(
      kind: MediaKind.audio,
      payload: const MediaJobPayload(
        sourcePath: mediaFixture,
        startMs: 0,
        endMs: 1000,
        role: 'sentence_audio',
      ),
    );
    await database.customStatement(
      "UPDATE media_jobs SET status = 'running', attempts = 1, progress = 0.5 "
      "WHERE id = '$id'",
    );

    await service.processQueue();

    final job = (await service.getJobs()).single;
    expect(job.status, MediaJobStatus.done);
    expect(job.progress, 1);
    expect(job.attempts, 2);
  });

  test('resumes running jobs and exposes retry/cancel statuses', () async {
    final root = await Directory.systemTemp.createTemp('andillo-jobs-');
    final database = AppDatabase.memory();
    addTearDown(() async {
      await database.close();
      if (root.existsSync()) {
        await root.delete(recursive: true);
      }
    });
    final locator = FfmpegLocator();
    final service = MediaJobService(
      database,
      MediaRepository(database),
      MediaStore(root),
      generator: ClipGenerator(
        runner: FfmpegRunner(locator),
        probe: MediaProbe(locator),
        workDirectory: root,
      ),
      autoStart: false,
    );

    final id = await service.enqueue(
      kind: MediaKind.audio,
      payload: const MediaJobPayload(
        sourcePath: mediaFixture,
        startMs: 0,
        endMs: 1000,
        role: 'sentence_audio',
      ),
    );
    final watched = await service.watchJobs().first.timeout(
      const Duration(seconds: 2),
    );
    expect(watched.single.id, id);
    await service.cancel(id);
    var job = (await service.getJobs()).single;
    expect(job.status, MediaJobStatus.cancelled);

    await service.retry(id);
    job = (await service.getJobs()).single;
    expect(job.status, MediaJobStatus.pending);

    await database.customStatement(
      "UPDATE media_jobs SET status = 'running' WHERE id = '$id'",
    );
    await service.resume();
    job = (await service.getJobs()).single;
    expect(job.status, isNot(MediaJobStatus.running));
  });
}
