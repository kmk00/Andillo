import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/subtitles/models.dart';
import 'package:andillo/features/library/data/library_repository.dart';
import 'package:andillo/features/library/domain/library_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase database;
  late LibraryRepository repository;
  final now = DateTime(2026, 12, 8, 12);

  setUp(() {
    database = AppDatabase.memory();
    repository = LibraryRepository(database);
  });

  tearDown(() async {
    await database.close();
  });

  Show makeShow() {
    return Show(
      id: 'show-1',
      title: 'Frieren',
      titleNative: '葬送のフリーレン',
      anilistId: 52991,
      description: 'A journey after the journey.',
      genres: ['Adventure', 'Fantasy'],
      totalEpisodes: 28,
      seasonYear: 2023,
      format: 'TV',
      status: 'FINISHED',
      metadata: {'source': 'anilist'},
      createdAt: now,
      updatedAt: now,
    );
  }

  Episode makeEpisode() {
    return Episode(
      id: 'ep-1',
      showId: 'show-1',
      number: 1,
      title: 'The Journey Begins',
      videoPath: '/tmp/frieren-01.mkv',
      duration: const Duration(minutes: 24),
      lastPosition: const Duration(minutes: 3),
      metadata: {'source': 'youtube', 'sourceId': 'abc123'},
      addedAt: now,
      updatedAt: now,
    );
  }

  SubtitleTrack makeTrack() {
    return SubtitleTrack(
      id: 'track-1',
      episodeId: 'ep-1',
      format: SubtitleFormat.ass,
      path: '/tmp/frieren-01.ass',
      offset: const Duration(milliseconds: 250),
      isPrimary: true,
      encoding: SubtitleEncoding.shiftJis,
      createdAt: now,
    );
  }

  test('persists shows with JSON fields and finds them', () async {
    final show = makeShow();
    await repository.upsertShow(show);

    final stored = await repository.getShow(show.id);
    expect(stored, isNotNull);
    expect(stored!.title, 'Frieren');
    expect(stored.titleNative, '葬送のフリーレン');
    expect(stored.anilistId, 52991);
    expect(stored.genres, ['Adventure', 'Fantasy']);
    expect(stored.metadata['source'], 'anilist');
    expect(stored.createdAt.millisecondsSinceEpoch, now.millisecondsSinceEpoch);
    expect(await repository.getShows(), hasLength(1));
  });

  test('persists episodes and progress', () async {
    await repository.upsertShow(makeShow());
    await repository.upsertEpisode(makeEpisode());

    final stored = await repository.getEpisode('ep-1');
    expect(stored, isNotNull);
    expect(stored!.number, 1);
    expect(stored.videoPath, '/tmp/frieren-01.mkv');
    expect(stored.duration, const Duration(minutes: 24));
    expect(stored.metadata['source'], 'youtube');
    expect(stored.metadata['sourceId'], 'abc123');
    expect(stored.progress, closeTo(3 / 24, 0.0001));

    await repository.updateProgress(
      episodeId: 'ep-1',
      position: const Duration(minutes: 12),
      watched: const Duration(minutes: 15),
      finished: true,
    );

    final updated = await repository.getEpisode('ep-1');
    expect(updated!.lastPosition, const Duration(minutes: 12));
    expect(updated.watched, const Duration(minutes: 15));
    expect(updated.finished, isTrue);
  });

  test('continue watching exposes the saved position for resuming', () async {
    await repository.upsertShow(makeShow());
    await repository.upsertEpisode(makeEpisode());

    await repository.updateProgress(
      episodeId: 'ep-1',
      position: const Duration(minutes: 7, seconds: 30),
      watched: const Duration(minutes: 7, seconds: 30),
      finished: false,
    );

    final entries = await repository.continueWatching();
    expect(entries, hasLength(1));
    expect(
      entries.single.episode.lastPosition,
      const Duration(minutes: 7, seconds: 30),
    );
  });

  test(
    'clearContinuePosition removes an episode from continue watching',
    () async {
      await repository.upsertShow(makeShow());
      await repository.upsertEpisode(makeEpisode());
      await repository.updateProgress(
        episodeId: 'ep-1',
        position: const Duration(minutes: 7),
        watched: const Duration(minutes: 9),
        finished: false,
      );
      expect(await repository.continueWatching(), hasLength(1));

      await repository.clearContinuePosition('ep-1');
      expect(await repository.continueWatching(), isEmpty);
      final episode = await repository.getEpisode('ep-1');
      expect(episode!.lastPosition, Duration.zero);
      expect(episode.watched, const Duration(minutes: 9));
    },
  );

  test('persists tracks and subtitle lines atomically', () async {
    await repository.upsertShow(makeShow());
    await repository.upsertEpisode(makeEpisode());
    await repository.upsertTrack(makeTrack());

    final tracks = await repository.getTracks('ep-1');
    expect(tracks, hasLength(1));
    expect(tracks.single.format, SubtitleFormat.ass);
    expect(tracks.single.encoding, SubtitleEncoding.shiftJis);
    expect(tracks.single.offset, const Duration(milliseconds: 250));
    expect((await repository.getPrimaryTrack('ep-1'))?.id, 'track-1');

    final lines = [
      const SubtitleLine(
        index: 0,
        startMs: 200,
        endMs: 2000,
        text: 'おはよう',
        rawText: r'{\i1}おはよう{\i0}',
      ),
      const SubtitleLine(
        index: 1,
        startMs: 2200,
        endMs: 4000,
        text: '世界',
        rawText: '世界',
        style: 'Default',
      ),
    ];
    await repository.replaceLines('track-1', lines);
    expect(await repository.getLines('track-1'), hasLength(2));

    await repository.replaceLines('track-1', const []);
    expect(await repository.getLines('track-1'), isEmpty);
  });

  test('deleting an episode cascades tracks and lines', () async {
    await repository.upsertShow(makeShow());
    await repository.upsertEpisode(makeEpisode());
    await repository.upsertTrack(makeTrack());
    await repository.replaceLines('track-1', const [
      SubtitleLine(index: 0, startMs: 0, endMs: 1000, text: 'a', rawText: 'a'),
    ]);

    await repository.deleteEpisode('ep-1');

    expect(await repository.getEpisode('ep-1'), isNull);
    expect(await repository.getTracks('ep-1'), isEmpty);
    expect(await repository.getLines('track-1'), isEmpty);
  });
}
