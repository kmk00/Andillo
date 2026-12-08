import 'dart:io';

import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/media/media_models.dart';
import 'package:andillo/core/media/media_repository.dart';
import 'package:andillo/core/media/media_store.dart';
import 'package:andillo/core/settings/settings_repository.dart';
import 'package:andillo/features/ai/data/ai_conversation_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final Provider<DataTools> dataToolsProvider = Provider<DataTools>((ref) {
  return DataTools(
    ref.watch(appDatabaseProvider),
    ref.watch(mediaRepositoryProvider),
    ref.watch(mediaStoreProvider),
    ref.watch(aiConversationRepositoryProvider),
  );
});

class MediaUsage {
  const MediaUsage({required this.counts, required this.bytes});

  final Map<MediaKind, int> counts;
  final Map<MediaKind, int> bytes;

  int get totalCount => counts.values.fold(0, (sum, value) => sum + value);
  int get totalBytes => bytes.values.fold(0, (sum, value) => sum + value);
}

class DataTools {
  DataTools(this._db, this._media, this._store, this._ai);

  final AppDatabase _db;
  final MediaRepository _media;
  final MediaStore _store;
  final AiConversationRepository _ai;

  Future<MediaUsage> mediaUsage() async {
    final rows = await _db
        .customSelect(
          'SELECT kind, COUNT(*) AS count, COALESCE(SUM(bytes), 0) AS bytes '
          'FROM media_assets GROUP BY kind',
        )
        .get();
    final counts = <MediaKind, int>{};
    final bytes = <MediaKind, int>{};
    for (final row in rows) {
      final kind = MediaKind.fromValue(row.read<String>('kind'));
      counts[kind] = row.read<int>('count');
      bytes[kind] = row.read<int>('bytes');
    }
    return MediaUsage(counts: counts, bytes: bytes);
  }

  Future<List<String>> verifyMedia() async {
    final rows = await _db.select(_db.mediaAssets).get();
    final missing = <String>[];
    for (final row in rows) {
      final file = _store.fileFor(
        MediaAsset(
          id: row.id,
          sha256: row.sha256,
          kind: MediaKind.fromValue(row.kind),
          mime: row.mime,
          relativePath: row.relativePath,
          bytes: row.bytes,
          refCount: row.refCount,
          createdAt: DateTime.fromMillisecondsSinceEpoch(row.createdAt),
        ),
      );
      if (!file.existsSync()) {
        missing.add(row.relativePath);
      }
    }
    return missing;
  }

  Future<int> collectGarbage() async {
    return await _media.collectGarbage(
      minimumAge: Duration.zero,
      store: _store,
    );
  }

  Future<void> vacuum() async {
    await _db.customStatement('VACUUM');
  }

  Future<void> clearAiCache() => _ai.clearCache();

  Future<void> clearAiHistory() => _ai.clearHistory();

  Future<void> resetUserData() async {
    final assets = await _db.select(_db.mediaAssets).get();
    for (final row in assets) {
      final storeFile = File(
        '${_store.rootDirectory.path}/${row.relativePath}',
      );
      if (storeFile.existsSync()) {
        await storeFile.delete();
      }
    }
    await _db.transaction(() async {
      await _db.delete(_db.reviews).go();
      await _db.delete(_db.cards).go();
      await _db.delete(_db.noteTags).go();
      await _db.delete(_db.noteMedia).go();
      await _db.delete(_db.mediaJobs).go();
      await _db.delete(_db.notes).go();
      await _db.delete(_db.mediaAssets).go();
      await _db.delete(_db.decks).go();
      await _db.delete(_db.deckOptions).go();
      await _db.delete(_db.savedFilters).go();
      await _db.delete(_db.subtitleLines).go();
      await _db.delete(_db.subtitleTracks).go();
      await _db.delete(_db.libraryEpisodes).go();
      await _db.delete(_db.libraryShows).go();
      await _db.delete(_db.aiMessages).go();
      await _db.delete(_db.aiThreads).go();
      await _db.delete(_db.aiCache).go();
      await _db.delete(_db.aiProfiles).go();
      await _db.delete(_db.knownWords).go();
    });
    await _db.customStatement('VACUUM');
  }

  Future<int> databaseBytes() async {
    final path = _db.customSelect('PRAGMA database_list').get();
    final rows = await path;
    if (rows.isEmpty) {
      return 0;
    }
    final file = rows.first.read<String?>('file');
    if (file == null || file.isEmpty) {
      return 0;
    }
    final dbFile = File(file);
    return dbFile.existsSync() ? dbFile.lengthSync() : 0;
  }
}
