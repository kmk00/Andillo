import 'dart:io';

import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/media/media_models.dart';
import 'package:andillo/core/media/media_store.dart';
import 'package:andillo/core/settings/settings_repository.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

final Provider<MediaRepository> mediaRepositoryProvider =
    Provider<MediaRepository>(
      (ref) => MediaRepository(ref.watch(appDatabaseProvider)),
    );

final Provider<MediaStore> mediaStoreProvider = Provider<MediaStore>((ref) {
  final databasePath = ref.watch(databaseFilePathProvider);
  if (databasePath == null) {
    throw StateError('MediaStore requires a file-backed database');
  }
  return MediaStore(Directory(p.dirname(databasePath)));
});

class MediaRepository {
  MediaRepository(this._db, {Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  final AppDatabase _db;
  final Uuid _uuid;

  Future<MediaAsset?> getBySha(String sha256) async {
    final row = await (_db.select(
      _db.mediaAssets,
    )..where((table) => table.sha256.equals(sha256))).getSingleOrNull();
    return row == null ? null : _fromRow(row);
  }

  Future<List<MediaAsset>> allAssets() async {
    final rows = await _db.select(_db.mediaAssets).get();
    return rows.map(_fromRow).toList(growable: false);
  }

  Future<MediaAsset?> getAsset(String id) async {
    final row = await (_db.select(
      _db.mediaAssets,
    )..where((table) => table.id.equals(id))).getSingleOrNull();
    return row == null ? null : _fromRow(row);
  }

  Future<MediaAsset> register(StoredMedia media) async {
    final existing = await getBySha(media.sha256);
    if (existing != null) {
      return existing;
    }
    final id = _uuid.v4();
    await _db
        .into(_db.mediaAssets)
        .insert(
          MediaAssetsCompanion.insert(
            id: id,
            sha256: media.sha256,
            kind: media.kind.value,
            mime: media.mime,
            relativePath: media.relativePath,
            bytes: media.bytes,
            width: Value(media.width),
            height: Value(media.height),
            durationMs: Value(media.durationMs),
            createdAt: DateTime.now().millisecondsSinceEpoch,
          ),
        );
    return (await getAsset(id))!;
  }

  Future<void> link(
    String noteId,
    String mediaId, {
    required String role,
  }) async {
    await _db.transaction(() async {
      final existing =
          await (_db.select(_db.noteMedia)..where(
                (table) =>
                    table.noteId.equals(noteId) & table.role.equals(role),
              ))
              .getSingleOrNull();
      if (existing?.mediaId == mediaId) {
        return;
      }
      if (existing != null) {
        await _decrement(existing.mediaId);
      }
      await _db
          .into(_db.noteMedia)
          .insert(
            NoteMediaCompanion.insert(
              noteId: noteId,
              mediaId: mediaId,
              role: role,
              createdAt: DateTime.now().millisecondsSinceEpoch,
            ),
            mode: InsertMode.insertOrReplace,
          );
      await _increment(mediaId);
    });
  }

  Future<void> unlink(String noteId, {required String role}) async {
    await _db.transaction(() async {
      final existing =
          await (_db.select(_db.noteMedia)..where(
                (table) =>
                    table.noteId.equals(noteId) & table.role.equals(role),
              ))
              .getSingleOrNull();
      if (existing == null) {
        return;
      }
      await (_db.delete(_db.noteMedia)..where(
            (table) => table.noteId.equals(noteId) & table.role.equals(role),
          ))
          .go();
      await _decrement(existing.mediaId);
    });
  }

  Future<Map<String, MediaAsset>> mediaForNote(String noteId) async {
    final rows = await _db
        .customSelect(
          '''
SELECT ma.*, nm.role AS role
FROM media_assets ma
JOIN note_media nm ON nm.media_id = ma.id
WHERE nm.note_id = ?
''',
          variables: [Variable.withString(noteId)],
        )
        .get();
    final result = <String, MediaAsset>{};
    for (final row in rows) {
      final media = MediaAsset(
        id: row.read<String>('id'),
        sha256: row.read<String>('sha256'),
        kind: MediaKind.fromValue(row.read<String>('kind')),
        mime: row.read<String>('mime'),
        relativePath: row.read<String>('relative_path'),
        bytes: row.read<int>('bytes'),
        width: row.read<int?>('width'),
        height: row.read<int?>('height'),
        durationMs: row.read<int?>('duration_ms'),
        refCount: row.read<int>('ref_count'),
        createdAt: DateTime.fromMillisecondsSinceEpoch(
          row.read<int>('created_at'),
        ),
      );
      result[row.read<String>('role')] = media;
    }
    return result;
  }

  Future<void> reconcileRefCounts() async {
    await _db.customStatement('''
UPDATE media_assets
SET ref_count = (
  SELECT COUNT(*) FROM note_media WHERE note_media.media_id = media_assets.id
)
''');
  }

  Future<int> collectGarbage({
    Duration minimumAge = const Duration(hours: 24),
    MediaStore? store,
  }) async {
    await reconcileRefCounts();
    final cutoff = DateTime.now().subtract(minimumAge).millisecondsSinceEpoch;
    final rows =
        await (_db.select(_db.mediaAssets)..where(
              (table) =>
                  table.refCount.equals(0) &
                  table.createdAt.isSmallerThanValue(cutoff),
            ))
            .get();
    var removed = 0;
    for (final row in rows) {
      final asset = _fromRow(row);
      if (store != null) {
        await store.deleteAssetFile(asset);
      }
      await (_db.delete(
        _db.mediaAssets,
      )..where((table) => table.id.equals(row.id))).go();
      removed++;
    }
    return removed;
  }

  Future<void> _increment(String mediaId) async {
    await _db.customStatement(
      'UPDATE media_assets SET ref_count = ref_count + 1 WHERE id = ?',
      [mediaId],
    );
  }

  Future<void> _decrement(String mediaId) async {
    await _db.customStatement(
      'UPDATE media_assets SET ref_count = MAX(ref_count - 1, 0) WHERE id = ?',
      [mediaId],
    );
  }

  MediaAsset _fromRow(MediaAssetRow row) {
    return MediaAsset(
      id: row.id,
      sha256: row.sha256,
      kind: MediaKind.fromValue(row.kind),
      mime: row.mime,
      relativePath: row.relativePath,
      bytes: row.bytes,
      width: row.width,
      height: row.height,
      durationMs: row.durationMs,
      refCount: row.refCount,
      createdAt: DateTime.fromMillisecondsSinceEpoch(row.createdAt),
    );
  }
}
