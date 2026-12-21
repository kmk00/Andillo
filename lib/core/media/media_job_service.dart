import 'dart:async';
import 'dart:convert';

import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/media/clip_generator.dart';
import 'package:andillo/core/media/clip_spec.dart';
import 'package:andillo/core/media/ffmpeg_locator.dart';
import 'package:andillo/core/media/ffmpeg_runner.dart';
import 'package:andillo/core/media/media_models.dart';
import 'package:andillo/core/media/media_probe.dart';
import 'package:andillo/core/media/media_repository.dart';
import 'package:andillo/core/media/media_store.dart';
import 'package:andillo/core/settings/settings_repository.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

final Provider<MediaJobService> mediaJobServiceProvider =
    Provider<MediaJobService>((ref) {
      final locator = FfmpegLocator();
      return MediaJobService(
        ref.watch(appDatabaseProvider),
        ref.watch(mediaRepositoryProvider),
        ref.watch(mediaStoreProvider),
        generator: ClipGenerator(
          runner: FfmpegRunner(locator),
          probe: MediaProbe(locator),
        ),
      );
    });

class MediaJobService {
  MediaJobService(
    this._db,
    this._media,
    this._store, {
    required this.generator,
    this.autoStart = true,
    Uuid? uuid,
  }) : _uuid = uuid ?? const Uuid();

  final AppDatabase _db;
  final MediaRepository _media;
  final MediaStore _store;
  final ClipGenerator generator;
  final bool autoStart;
  final Uuid _uuid;

  final _cancelRequests = <String>{};
  bool _draining = false;
  Future<void>? _recovering;

  Future<void> _recoverInterruptedJobs() {
    final inFlight = _recovering;
    if (inFlight != null) {
      return inFlight;
    }
    final recovery = _resetInterruptedJobs();
    _recovering = recovery;
    return recovery.whenComplete(() {
      if (identical(_recovering, recovery)) {
        _recovering = null;
      }
    });
  }

  Future<void> _resetInterruptedJobs() async {
    await (_db.update(_db.mediaJobs)
          ..where((table) => table.status.equals(MediaJobStatus.running.name)))
        .write(
          MediaJobsCompanion(
            status: Value(MediaJobStatus.pending.name),
            progress: const Value(0),
            error: const Value(null),
            startedAt: const Value(null),
          ),
        );
  }

  Future<void> resume() async {
    if (!_draining) {
      await _recoverInterruptedJobs();
    }
    if (autoStart) {
      unawaited(_drain());
    }
  }

  Future<String> enqueue({
    required MediaKind kind,
    required MediaJobPayload payload,
    String? noteId,
  }) async {
    final id = _uuid.v4();
    await _db
        .into(_db.mediaJobs)
        .insert(
          MediaJobsCompanion.insert(
            id: id,
            noteId: Value(noteId),
            kind: kind.value,
            payloadJson: jsonEncode(payload.toJson()),
            createdAt: DateTime.now().millisecondsSinceEpoch,
          ),
        );
    if (autoStart) {
      unawaited(_drain());
    }
    return id;
  }

  Future<List<String>> enqueueNote({
    required String noteId,
    required MediaJobPayload payload,
    bool includeAudio = true,
    bool includeImage = true,
    bool includeVideo = true,
    int videoHeight = 540,
    int paddingMs = 150,
  }) async {
    if (payload.sourcePath.isEmpty || payload.endMs <= payload.startMs) {
      return const [];
    }
    final ids = <String>[];
    if (includeAudio) {
      ids.add(
        await enqueue(
          noteId: noteId,
          kind: MediaKind.audio,
          payload: MediaJobPayload(
            sourcePath: payload.sourcePath,
            startMs: payload.startMs,
            endMs: payload.endMs,
            role: 'sentence_audio',
            audioTrack: payload.audioTrack,
            paddingMs: paddingMs,
          ),
        ),
      );
    }
    if (includeImage) {
      ids.add(
        await enqueue(
          noteId: noteId,
          kind: MediaKind.image,
          payload: MediaJobPayload(
            sourcePath: payload.sourcePath,
            startMs: payload.startMs,
            endMs: payload.endMs,
            role: 'image',
            audioTrack: payload.audioTrack,
            paddingMs: paddingMs,
            videoHeight: videoHeight,
          ),
        ),
      );
    }
    if (includeVideo) {
      ids.add(
        await enqueue(
          noteId: noteId,
          kind: MediaKind.video,
          payload: MediaJobPayload(
            sourcePath: payload.sourcePath,
            startMs: payload.startMs,
            endMs: payload.endMs,
            role: 'video',
            audioTrack: payload.audioTrack,
            paddingMs: paddingMs,
            videoHeight: videoHeight,
          ),
        ),
      );
    }
    return ids;
  }

  Future<List<MediaJob>> getJobs({String? noteId, int limit = 100}) async {
    final query = _db.select(_db.mediaJobs)
      ..orderBy([(table) => OrderingTerm.desc(table.createdAt)])
      ..limit(limit);
    if (noteId != null) {
      query.where((table) => table.noteId.equals(noteId));
    }
    final rows = await query.get();
    return rows.map(_fromRow).toList(growable: false);
  }

  Stream<List<MediaJob>> watchJobs({String? noteId, int limit = 100}) {
    final query = _db.select(_db.mediaJobs)
      ..orderBy([(table) => OrderingTerm.desc(table.createdAt)])
      ..limit(limit);
    if (noteId != null) {
      query.where((table) => table.noteId.equals(noteId));
    }
    return query.watch().map(
      (rows) => rows.map(_fromRow).toList(growable: false),
    );
  }

  Future<void> cancel(String id) async {
    _cancelRequests.add(id);
    await (_db.update(
      _db.mediaJobs,
    )..where((table) => table.id.equals(id))).write(
      MediaJobsCompanion(
        status: Value(MediaJobStatus.cancelled.name),
        finishedAt: Value(DateTime.now().millisecondsSinceEpoch),
      ),
    );
  }

  Future<void> retry(String id) async {
    _cancelRequests.remove(id);
    await (_db.update(
      _db.mediaJobs,
    )..where((table) => table.id.equals(id))).write(
      const MediaJobsCompanion(
        status: Value('pending'),
        progress: Value(0),
        error: Value(null),
        startedAt: Value(null),
        finishedAt: Value(null),
      ),
    );
    if (autoStart) {
      unawaited(_drain());
    }
  }

  /// Processes pending jobs until the queue is empty. Used by tests and the
  /// background drain loop.
  Future<void> processQueue() async {
    if (_draining) {
      return;
    }
    _draining = true;
    try {
      await _recoverInterruptedJobs();
      while (true) {
        final row = await _nextPending();
        if (row == null) {
          return;
        }
        await _process(row, generator);
      }
    } finally {
      _draining = false;
    }
  }

  Future<void> _drain() async {
    if (_draining) {
      return;
    }
    await processQueue();
  }

  Future<MediaJobRow?> _nextPending() async {
    final rows = await _db.customSelect('''
SELECT * FROM media_jobs
WHERE status = 'pending'
ORDER BY
  CASE kind WHEN 'audio' THEN 0 WHEN 'image' THEN 1 ELSE 2 END,
  created_at ASC
LIMIT 1
''').get();
    if (rows.isEmpty) {
      return null;
    }
    final id = rows.first.read<String>('id');
    return await (_db.select(
      _db.mediaJobs,
    )..where((table) => table.id.equals(id))).getSingle();
  }

  Future<void> _process(MediaJobRow row, ClipGenerator generator) async {
    final kind = MediaKind.fromValue(row.kind);
    final payload = MediaJobPayload.fromJson(_jsonMap(row.payloadJson));
    final startedAt = DateTime.now().millisecondsSinceEpoch;
    await (_db.update(
      _db.mediaJobs,
    )..where((table) => table.id.equals(row.id))).write(
      MediaJobsCompanion(
        status: Value(MediaJobStatus.running.name),
        progress: const Value(0),
        attempts: Value(row.attempts + 1),
        startedAt: Value(startedAt),
        error: const Value(null),
      ),
    );
    final spec = ClipSpec(
      sourcePath: payload.sourcePath,
      startMs: payload.startMs,
      endMs: payload.endMs,
      audioTrack: payload.audioTrack,
      paddingMs: payload.paddingMs,
      videoHeight: payload.videoHeight,
      crf: payload.crf,
      fade: payload.fade,
    );
    try {
      final result = switch (kind) {
        MediaKind.audio => await generator.generateAudio(
          spec,
          onProgress: (progress) => _updateProgress(row.id, progress),
          isCancelled: () => _cancelRequests.contains(row.id),
        ),
        MediaKind.image => await generator.generateImage(
          spec,
          isCancelled: () => _cancelRequests.contains(row.id),
        ),
        MediaKind.video => await generator.generateVideo(
          spec,
          onProgress: (progress) => _updateProgress(row.id, progress),
          isCancelled: () => _cancelRequests.contains(row.id),
        ),
      };
      final stored = await _store.storeFile(
        result.file,
        kind: kind,
        width: result.info.videoStreams.firstOrNull?.width,
        height: result.info.videoStreams.firstOrNull?.height,
        durationMs: result.info.durationMs,
        deleteSource: true,
      );
      final asset = await _media.register(stored);
      if (row.noteId != null) {
        await _media.link(row.noteId!, asset.id, role: payload.role);
      }
      await (_db.update(
        _db.mediaJobs,
      )..where((table) => table.id.equals(row.id))).write(
        MediaJobsCompanion(
          status: Value(MediaJobStatus.done.name),
          progress: const Value(1),
          finishedAt: Value(DateTime.now().millisecondsSinceEpoch),
        ),
      );
    } on FfmpegCancelled {
      await (_db.update(
        _db.mediaJobs,
      )..where((table) => table.id.equals(row.id))).write(
        MediaJobsCompanion(
          status: Value(MediaJobStatus.cancelled.name),
          error: const Value('Cancelled'),
          finishedAt: Value(DateTime.now().millisecondsSinceEpoch),
        ),
      );
    } on Object catch (error) {
      final attempts = row.attempts + 1;
      final retry = attempts < 3;
      await (_db.update(
        _db.mediaJobs,
      )..where((table) => table.id.equals(row.id))).write(
        MediaJobsCompanion(
          status: Value(
            retry ? MediaJobStatus.pending.name : MediaJobStatus.error.name,
          ),
          error: Value('$error'),
          finishedAt: Value(
            retry ? null : DateTime.now().millisecondsSinceEpoch,
          ),
        ),
      );
    } finally {
      _cancelRequests.remove(row.id);
    }
  }

  Future<void> _updateProgress(String id, double progress) async {
    await (_db.update(_db.mediaJobs)..where((table) => table.id.equals(id)))
        .write(MediaJobsCompanion(progress: Value(progress.clamp(0, 1))));
  }

  MediaJob _fromRow(MediaJobRow row) {
    return MediaJob(
      id: row.id,
      noteId: row.noteId,
      kind: MediaKind.fromValue(row.kind),
      status: MediaJobStatus.fromValue(row.status),
      progress: row.progress,
      attempts: row.attempts,
      error: row.error,
      payload: _jsonMap(row.payloadJson),
      createdAt: DateTime.fromMillisecondsSinceEpoch(row.createdAt),
      startedAt: row.startedAt == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(row.startedAt!),
      finishedAt: row.finishedAt == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(row.finishedAt!),
    );
  }

  static Map<String, dynamic> _jsonMap(String raw) {
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : const {};
    } on FormatException {
      return const {};
    }
  }
}
