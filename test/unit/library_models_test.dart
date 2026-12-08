import 'package:andillo/core/subtitles/models.dart';
import 'package:andillo/features/library/domain/library_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 12, 8, 12);

  test('Show validates title and copies fields', () {
    expect(
      () => Show(id: 'show', title: ' ', createdAt: now, updatedAt: now),
      throwsArgumentError,
    );

    final show = Show(
      id: 'show',
      title: 'Frieren',
      createdAt: now,
      updatedAt: now,
      genres: ['Fantasy'],
      metadata: {'anilist': 52991},
    );
    final updated = show.copyWith(title: 'Sousou no Frieren');

    expect(updated.id, 'show');
    expect(updated.title, 'Sousou no Frieren');
    expect(show.genres, ['Fantasy']);
    expect(updated.metadata['anilist'], 52991);
  });

  test('Episode validates paths and calculates progress', () {
    expect(
      () => Episode(
        id: 'ep',
        showId: 'show',
        videoPath: '',
        addedAt: now,
        updatedAt: now,
      ),
      throwsArgumentError,
    );
    expect(
      () => Episode(
        id: 'ep',
        showId: 'show',
        videoPath: '/tmp/video.mkv',
        number: -1,
        addedAt: now,
        updatedAt: now,
      ),
      throwsArgumentError,
    );

    final episode = Episode(
      id: 'ep',
      showId: 'show',
      videoPath: '/tmp/video.mkv',
      duration: const Duration(minutes: 10),
      lastPosition: const Duration(minutes: 2, seconds: 30),
      addedAt: now,
      updatedAt: now,
    );

    expect(episode.progress, closeTo(0.25, 0.0001));
  });

  test('SubtitleTrack validates path and maps format/encoding', () {
    expect(
      () => SubtitleTrack(
        id: 'track',
        episodeId: 'ep',
        format: SubtitleFormat.ass,
        path: '',
        createdAt: now,
      ),
      throwsArgumentError,
    );

    final track = SubtitleTrack(
      id: 'track',
      episodeId: 'ep',
      format: SubtitleFormat.ass,
      path: '/tmp/subs.ass',
      offset: const Duration(milliseconds: 250),
      isPrimary: true,
      encoding: SubtitleEncoding.shiftJis,
      createdAt: now,
    );

    expect(track.format, SubtitleFormat.ass);
    expect(track.encoding, SubtitleEncoding.shiftJis);
    expect(SubtitleEncoding.fromName('eucJp'), SubtitleEncoding.eucJp);
    expect(SubtitleEncoding.fromName(null), SubtitleEncoding.utf8);
  });
}
