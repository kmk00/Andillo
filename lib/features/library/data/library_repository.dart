import 'dart:convert';
import 'dart:io';

import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/settings/settings_repository.dart';
import 'package:andillo/core/subtitles/models.dart';
import 'package:andillo/core/subtitles/subtitle_loader.dart';
import 'package:andillo/features/library/domain/library_models.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final Provider<LibraryRepository> libraryRepositoryProvider =
    Provider<LibraryRepository>(
      (ref) => LibraryRepository(ref.watch(appDatabaseProvider)),
    );

class LibraryRepository {
  LibraryRepository(this._db);

  final AppDatabase _db;

  Future<List<Show>> getShows() async {
    final rows = await (_db.select(
      _db.libraryShows,
    )..orderBy([(table) => OrderingTerm.desc(table.updatedAt)])).get();
    return rows.map(_showFromRow).toList(growable: false);
  }

  Future<List<LibraryShowSummary>> getSummaries() async {
    final shows = await getShows();
    final summaries = <LibraryShowSummary>[];
    for (final show in shows) {
      final episodes = await getEpisodes(show.id);
      final watched = episodes.where((episode) => episode.finished).length;
      Episode? next;
      for (final episode in episodes) {
        if (!episode.finished) {
          next = episode;
          break;
        }
      }
      final progress = episodes.isEmpty ? 0.0 : watched / episodes.length;
      summaries.add(
        LibraryShowSummary(
          show: show,
          episodeCount: episodes.length,
          watchedCount: watched,
          progress: progress,
          nextEpisode: next,
        ),
      );
    }
    return summaries;
  }

  Future<List<ContinueWatchingEntry>> continueWatching({int limit = 5}) async {
    final rows = await _db
        .customSelect(
          '''
SELECT e.id AS episode_id, s.id AS show_id
FROM library_episodes e
JOIN library_shows s ON s.id = e.show_id
WHERE e.finished = 0
  AND e.last_position_ms > 0
ORDER BY e.updated_at DESC
LIMIT ?
''',
          variables: [Variable.withInt(limit)],
        )
        .get();
    final entries = <ContinueWatchingEntry>[];
    for (final row in rows) {
      final episode = await getEpisode(row.read<String>('episode_id'));
      final show = await getShow(row.read<String>('show_id'));
      if (episode != null && show != null) {
        entries.add(ContinueWatchingEntry(show: show, episode: episode));
      }
    }
    return entries;
  }

  Future<Show?> findShowByTitle(String title) async {
    final clean = title.trim().toLowerCase();
    if (clean.isEmpty) {
      return null;
    }
    final rows = await _db.select(_db.libraryShows).get();
    for (final row in rows) {
      final show = _showFromRow(row);
      if (show.title.toLowerCase() == clean ||
          (show.titleRomaji?.toLowerCase() == clean) ||
          (show.titleNative?.toLowerCase() == clean)) {
        return show;
      }
    }
    return null;
  }

  Future<Show?> findShowByAniListId(int id) async {
    final row = await (_db.select(
      _db.libraryShows,
    )..where((table) => table.anilistId.equals(id))).getSingleOrNull();
    return row == null ? null : _showFromRow(row);
  }

  Future<Episode?> findEpisodeByPath(String path) async {
    final row = await (_db.select(
      _db.libraryEpisodes,
    )..where((table) => table.videoPath.equals(path))).getSingleOrNull();
    return row == null ? null : _episodeFromRow(row);
  }

  Future<void> updateEpisodeThumbnail(String id, String? path) async {
    await (_db.update(
      _db.libraryEpisodes,
    )..where((table) => table.id.equals(id))).write(
      LibraryEpisodesCompanion(
        thumbnailPath: Value(path),
        updatedAt: Value(_ms(DateTime.now())),
      ),
    );
  }

  Future<void> updateEpisodePath(String id, String path) async {
    await (_db.update(
      _db.libraryEpisodes,
    )..where((table) => table.id.equals(id))).write(
      LibraryEpisodesCompanion(
        videoPath: Value(path),
        updatedAt: Value(_ms(DateTime.now())),
      ),
    );
  }

  Future<List<Episode>> getMissingEpisodes() async {
    final episodes = await _db.select(_db.libraryEpisodes).get();
    return episodes
        .map(_episodeFromRow)
        .where((episode) => !File(episode.videoPath).existsSync())
        .toList(growable: false);
  }

  Future<Show?> getShow(String id) async {
    final row = await (_db.select(
      _db.libraryShows,
    )..where((table) => table.id.equals(id))).getSingleOrNull();
    return row == null ? null : _showFromRow(row);
  }

  Future<void> upsertShow(Show show) async {
    await _db
        .into(_db.libraryShows)
        .insertOnConflictUpdate(
          LibraryShowsCompanion.insert(
            id: show.id,
            title: show.title,
            titleRomaji: Value(show.titleRomaji),
            titleNative: Value(show.titleNative),
            anilistId: Value(show.anilistId),
            coverPath: Value(show.coverPath),
            bannerPath: Value(show.bannerPath),
            description: Value(show.description),
            genresJson: Value(jsonEncode(show.genres)),
            totalEpisodes: Value(show.totalEpisodes),
            seasonYear: Value(show.seasonYear),
            format: Value(show.format),
            status: Value(show.status),
            metadataJson: Value(
              show.metadata.isEmpty ? null : jsonEncode(show.metadata),
            ),
            createdAt: _ms(show.createdAt),
            updatedAt: _ms(show.updatedAt),
          ),
        );
  }

  Future<void> deleteShow(String id) async {
    await (_db.delete(
      _db.libraryShows,
    )..where((table) => table.id.equals(id))).go();
  }

  Future<List<Episode>> getEpisodes(String showId) async {
    final rows =
        await (_db.select(_db.libraryEpisodes)
              ..where((table) => table.showId.equals(showId))
              ..orderBy([(table) => OrderingTerm.asc(table.number)]))
            .get();
    return rows.map(_episodeFromRow).toList(growable: false);
  }

  Future<Episode?> getEpisode(String id) async {
    final row = await (_db.select(
      _db.libraryEpisodes,
    )..where((table) => table.id.equals(id))).getSingleOrNull();
    return row == null ? null : _episodeFromRow(row);
  }

  Future<void> upsertEpisode(Episode episode) async {
    await _db
        .into(_db.libraryEpisodes)
        .insertOnConflictUpdate(
          LibraryEpisodesCompanion.insert(
            id: episode.id,
            showId: episode.showId,
            number: Value(episode.number),
            title: Value(episode.title),
            videoPath: episode.videoPath,
            videoHash: Value(episode.videoHash),
            thumbnailPath: Value(episode.thumbnailPath),
            durationMs: Value(episode.duration?.inMilliseconds),
            lastPositionMs: Value(episode.lastPosition.inMilliseconds),
            watchedMs: Value(episode.watched.inMilliseconds),
            finished: Value(episode.finished),
            metadataJson: Value(
              episode.metadata.isEmpty ? null : jsonEncode(episode.metadata),
            ),
            addedAt: _ms(episode.addedAt),
            updatedAt: _ms(episode.updatedAt),
          ),
        );
  }

  Future<void> clearContinuePosition(String episodeId) async {
    await (_db.update(
      _db.libraryEpisodes,
    )..where((table) => table.id.equals(episodeId))).write(
      LibraryEpisodesCompanion(
        lastPositionMs: const Value(0),
        updatedAt: Value(_ms(DateTime.now())),
      ),
    );
  }

  Future<void> updateProgress({
    required String episodeId,
    required Duration position,
    required Duration watched,
    required bool finished,
  }) async {
    await (_db.update(
      _db.libraryEpisodes,
    )..where((table) => table.id.equals(episodeId))).write(
      LibraryEpisodesCompanion(
        lastPositionMs: Value(position.inMilliseconds),
        watchedMs: Value(watched.inMilliseconds),
        finished: Value(finished),
        updatedAt: Value(_ms(DateTime.now())),
      ),
    );
  }

  Future<void> deleteEpisode(String id) async {
    await (_db.delete(
      _db.libraryEpisodes,
    )..where((table) => table.id.equals(id))).go();
  }

  Future<List<SubtitleTrack>> getTracks(String episodeId) async {
    final rows =
        await (_db.select(_db.subtitleTracks)
              ..where((table) => table.episodeId.equals(episodeId))
              ..orderBy([
                (table) => OrderingTerm.desc(table.isPrimary),
                (table) => OrderingTerm.asc(table.createdAt),
              ]))
            .get();
    return rows.map(_trackFromRow).toList(growable: false);
  }

  Future<SubtitleTrack?> getPrimaryTrack(String episodeId) async {
    final row =
        await (_db.select(_db.subtitleTracks)
              ..where(
                (table) =>
                    table.episodeId.equals(episodeId) &
                    table.isPrimary.equals(true),
              )
              ..limit(1))
            .getSingleOrNull();
    if (row != null) {
      return _trackFromRow(row);
    }
    // Older imports (and some YouTube captions) created tracks without the
    // primary flag. Fall back to the first track so they remain usable.
    final first =
        await (_db.select(_db.subtitleTracks)
              ..where((table) => table.episodeId.equals(episodeId))
              ..orderBy([(table) => OrderingTerm.asc(table.createdAt)])
              ..limit(1))
            .getSingleOrNull();
    return first == null ? null : _trackFromRow(first);
  }

  Future<void> upsertTrack(SubtitleTrack track) async {
    await _db
        .into(_db.subtitleTracks)
        .insertOnConflictUpdate(
          SubtitleTracksCompanion.insert(
            id: track.id,
            episodeId: track.episodeId,
            language: Value(track.language),
            format: track.format.name,
            path: track.path,
            offsetMs: Value(track.offset.inMilliseconds),
            isPrimary: Value(track.isPrimary),
            encoding: Value(track.encoding.name),
            metaJson: Value(
              track.metadata.isEmpty ? null : jsonEncode(track.metadata),
            ),
            createdAt: _ms(track.createdAt),
          ),
        );
  }

  Future<void> deleteTrack(String id) async {
    await (_db.delete(
      _db.subtitleTracks,
    )..where((table) => table.id.equals(id))).go();
  }

  Future<List<SubtitleLine>> getLines(String trackId) async {
    final rows =
        await (_db.select(_db.subtitleLines)
              ..where((table) => table.trackId.equals(trackId))
              ..orderBy([(table) => OrderingTerm.asc(table.lineIndex)]))
            .get();
    return rows.map(_lineFromRow).toList(growable: false);
  }

  /// Returns cached subtitle lines, parsing and persisting the subtitle file
  /// on first use. Older imports only stored the track path, which made the
  /// script view and JLPT analysis report "no subtitles".
  Future<List<SubtitleLine>> ensureLines(SubtitleTrack track) async {
    final existing = await getLines(track.id);
    if (existing.isNotEmpty) {
      return existing;
    }
    final file = File(track.path);
    if (!file.existsSync()) {
      return const [];
    }
    try {
      final document = await SubtitleLoader.load(track.path);
      if (document.lines.isNotEmpty) {
        await replaceLines(track.id, document.lines);
      }
      return document.lines;
    } on Object {
      return const [];
    }
  }

  Future<void> replaceLines(String trackId, List<SubtitleLine> lines) async {
    await _db.transaction(() async {
      await (_db.delete(
        _db.subtitleLines,
      )..where((table) => table.trackId.equals(trackId))).go();

      if (lines.isEmpty) {
        return;
      }

      await _db.batch((batch) {
        batch.insertAll(_db.subtitleLines, [
          for (final line in lines)
            SubtitleLinesCompanion.insert(
              trackId: trackId,
              lineIndex: line.index,
              startMs: line.startMs,
              endMs: line.endMs,
              lineText: line.text,
              rawText: line.rawText,
              style: Value(line.style),
              isSign: Value(line.isSign),
              translation: const Value(null),
              metaJson: const Value(null),
            ),
        ]);
      });
    });
  }

  Show _showFromRow(LibraryShowRow row) {
    return Show(
      id: row.id,
      title: row.title,
      titleRomaji: row.titleRomaji,
      titleNative: row.titleNative,
      anilistId: row.anilistId,
      coverPath: row.coverPath,
      bannerPath: row.bannerPath,
      description: row.description,
      genres: _stringList(row.genresJson),
      totalEpisodes: row.totalEpisodes,
      seasonYear: row.seasonYear,
      format: row.format,
      status: row.status,
      metadata: _jsonMap(row.metadataJson),
      createdAt: _date(row.createdAt),
      updatedAt: _date(row.updatedAt),
    );
  }

  Episode _episodeFromRow(LibraryEpisodeRow row) {
    return Episode(
      id: row.id,
      showId: row.showId,
      number: row.number,
      title: row.title,
      videoPath: row.videoPath,
      videoHash: row.videoHash,
      thumbnailPath: row.thumbnailPath,
      duration: row.durationMs == null
          ? null
          : Duration(milliseconds: row.durationMs!),
      lastPosition: Duration(milliseconds: row.lastPositionMs),
      watched: Duration(milliseconds: row.watchedMs),
      finished: row.finished,
      metadata: _jsonMap(row.metadataJson),
      addedAt: _date(row.addedAt),
      updatedAt: _date(row.updatedAt),
    );
  }

  SubtitleTrack _trackFromRow(SubtitleTrackRow row) {
    return SubtitleTrack(
      id: row.id,
      episodeId: row.episodeId,
      language: row.language,
      format: _formatFromName(row.format),
      path: row.path,
      offset: Duration(milliseconds: row.offsetMs),
      isPrimary: row.isPrimary,
      encoding: SubtitleEncoding.fromName(row.encoding),
      metadata: _jsonMap(row.metaJson),
      createdAt: _date(row.createdAt),
    );
  }

  SubtitleLine _lineFromRow(SubtitleLineRow row) {
    return SubtitleLine(
      index: row.lineIndex,
      startMs: row.startMs,
      endMs: row.endMs,
      text: row.lineText,
      rawText: row.rawText,
      style: row.style,
      isSign: row.isSign,
    );
  }

  static SubtitleFormat _formatFromName(String name) {
    return SubtitleFormat.values.firstWhere(
      (format) => format.name == name,
      orElse: () => SubtitleFormat.ass,
    );
  }

  static int _ms(DateTime value) => value.millisecondsSinceEpoch;

  static DateTime _date(int value) =>
      DateTime.fromMillisecondsSinceEpoch(value);

  static List<String> _stringList(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded.whereType<String>().toList(growable: false);
      }
    } on FormatException {
      // Corrupt fixture data should not break the library.
    }
    return const [];
  }

  static Map<String, dynamic> _jsonMap(String? raw) {
    if (raw == null) {
      return const {};
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
    } on FormatException {
      // Ignore corrupt metadata.
    }
    return const {};
  }
}
