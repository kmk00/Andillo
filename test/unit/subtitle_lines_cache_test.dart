import 'dart:io';

import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/subtitles/models.dart';
import 'package:andillo/features/library/data/library_repository.dart';
import 'package:andillo/features/library/domain/library_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  late AppDatabase database;
  late LibraryRepository repository;
  late Directory temp;
  final now = DateTime(2026, 12, 10, 12);

  setUp(() async {
    database = AppDatabase.memory();
    repository = LibraryRepository(database);
    temp = await Directory.systemTemp.createTemp('andillo-subs-');
    await repository.upsertShow(
      Show(id: 'show-1', title: 'Frieren', createdAt: now, updatedAt: now),
    );
    await repository.upsertEpisode(
      Episode(
        id: 'ep-1',
        showId: 'show-1',
        number: 1,
        videoPath: '/tmp/ep1.mkv',
        addedAt: now,
        updatedAt: now,
      ),
    );
  });

  tearDown(() async {
    await database.close();
    if (temp.existsSync()) {
      await temp.delete(recursive: true);
    }
  });

  test('parses and caches an external subtitle file on first use', () async {
    final file = File(p.join(temp.path, 'ep1.srt'));
    await file.writeAsString(
      '1\n'
      '00:00:01,000 --> 00:00:03,000\n'
      'こんにちは\n'
      '\n'
      '2\n'
      '00:00:04,000 --> 00:00:06,000\n'
      '映画を見た。\n',
    );
    final track = SubtitleTrack(
      id: 'track-file',
      episodeId: 'ep-1',
      format: SubtitleFormat.srt,
      path: file.path,
      isPrimary: true,
      createdAt: now,
    );
    await repository.upsertTrack(track);

    expect(await repository.getLines(track.id), isEmpty);

    final lines = await repository.ensureLines(track);
    expect(lines, hasLength(2));
    expect(lines.first.text, 'こんにちは');
    expect(lines.last.text, '映画を見た。');

    // The parsed lines are persisted for the next reader.
    expect(await repository.getLines(track.id), hasLength(2));
  });

  test(
    'falls back to the first track when no track is marked primary',
    () async {
      final track = SubtitleTrack(
        id: 'track-youtube',
        episodeId: 'ep-1',
        format: SubtitleFormat.vtt,
        path: '/tmp/missing.vtt',
        createdAt: now,
      );
      await repository.upsertTrack(track);

      final primary = await repository.getPrimaryTrack('ep-1');
      expect(primary?.id, track.id);
    },
  );

  test('returns no lines when the subtitle file is missing', () async {
    final track = SubtitleTrack(
      id: 'track-missing',
      episodeId: 'ep-1',
      format: SubtitleFormat.ass,
      path: p.join(temp.path, 'missing.ass'),
      isPrimary: true,
      createdAt: now,
    );
    await repository.upsertTrack(track);
    expect(await repository.ensureLines(track), isEmpty);
  });
}
