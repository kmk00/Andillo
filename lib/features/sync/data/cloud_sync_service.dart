import 'dart:io';

import 'package:andillo/core/settings/settings_repository.dart';
import 'package:andillo/features/settings/data/backup_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

final Provider<CloudSyncService> cloudSyncServiceProvider =
    Provider<CloudSyncService>(
      (ref) => CloudSyncService(
        backups: ref.watch(backupServiceProvider),
        settings: ref.watch(settingsRepositoryProvider),
      ),
    );

const syncFileNameSettingKey = 'sync.filename';
const defaultSyncFileName = 'andillo-sync.zip';

const _syncFolderKey = 'sync.folder';
const _syncBackendKey = 'sync.backend';
const _syncLastUploadKey = 'sync.lastUploadAt';

enum SyncBackend { folder, webdav }

class CloudSyncStatus {
  const CloudSyncStatus({
    required this.folderPath,
    required this.remoteFile,
    required this.remoteUpdatedAt,
    required this.localUpdatedAt,
    required this.lastUploadAt,
  });

  final String? folderPath;
  final File? remoteFile;
  final DateTime? remoteUpdatedAt;
  final DateTime? localUpdatedAt;
  final DateTime? lastUploadAt;

  bool get configured => folderPath != null && folderPath!.isNotEmpty;
  bool get hasRemote => remoteUpdatedAt != null;

  bool get localIsNewer {
    final remote = remoteUpdatedAt;
    final local = localUpdatedAt;
    if (remote == null) {
      return true;
    }
    if (local == null) {
      return false;
    }
    return local.isAfter(remote);
  }
}

/// Lightweight cloud-folder sync.
///
/// The user points the app at a folder synchronized by their cloud provider
/// (Nextcloud, Dropbox, Google Drive, etc.). Upload creates a complete Andillo
/// backup in that folder; restore stages it for the next application start.
///
/// This is intentionally a snapshot sync, not a real-time multi-writer merge.
class CloudSyncService {
  CloudSyncService({required this.backups, required this.settings});

  final BackupService backups;
  final SettingsRepository settings;

  Future<SyncBackend> backend() async {
    final value = await settings.getString(_syncBackendKey);
    return value == SyncBackend.webdav.name
        ? SyncBackend.webdav
        : SyncBackend.folder;
  }

  Future<void> setBackend(SyncBackend value) {
    return settings.setString(_syncBackendKey, value.name);
  }

  Future<String?> folderPath() async {
    final value = await settings.getString(_syncFolderKey);
    if (value == null || value.trim().isEmpty) {
      return null;
    }
    return value;
  }

  Future<void> setFolder(String? path) async {
    if (path == null || path.trim().isEmpty) {
      await settings.remove(_syncFolderKey);
      return;
    }
    await settings.setString(_syncFolderKey, path.trim());
  }

  Future<String> fileName() async {
    final value = await settings.getString(syncFileNameSettingKey);
    if (value == null || value.trim().isEmpty) {
      return defaultSyncFileName;
    }
    return value;
  }

  Future<void> setFileName(String value) async {
    final clean = value.trim();
    if (clean.isEmpty) {
      await settings.remove(syncFileNameSettingKey);
      return;
    }
    await settings.setString(syncFileNameSettingKey, clean);
  }

  Future<CloudSyncStatus> status() async {
    final folder = await folderPath();
    final remote = folder == null
        ? null
        : File(p.join(folder, await fileName()));
    final remoteUpdated = remote?.existsSync() == true
        ? remote!.lastModifiedSync()
        : null;
    final local = File(backups.databasePath);
    final lastUploadRaw = await settings.getString(_syncLastUploadKey);
    final lastUpload = lastUploadRaw == null
        ? null
        : DateTime.tryParse(lastUploadRaw);
    return CloudSyncStatus(
      folderPath: folder,
      remoteFile: remote?.existsSync() == true ? remote : null,
      remoteUpdatedAt: remoteUpdated,
      localUpdatedAt: local.existsSync() ? local.lastModifiedSync() : null,
      lastUploadAt: lastUpload,
    );
  }

  Future<BackupResult> upload() async {
    final folder = await folderPath();
    if (folder == null || folder.trim().isEmpty) {
      throw StateError('Cloud sync folder is not configured');
    }
    final directory = Directory(folder);
    await directory.create(recursive: true);
    final target = File(p.join(directory.path, await fileName()));
    final result = await backups.create(output: target);
    await settings.setString(
      _syncLastUploadKey,
      DateTime.now().toIso8601String(),
    );
    return result;
  }

  /// Copies the remote snapshot into local backups and stages its restore for
  /// the next application start.
  Future<File> stageRestore() async {
    final syncStatus = await status();
    final remote = syncStatus.remoteFile;
    if (remote == null) {
      throw StateError('No cloud snapshot found');
    }
    final local = File(
      p.join(
        backups.supportDirectory.path,
        'backups',
        'andillo-cloud-${DateTime.now().millisecondsSinceEpoch}.zip',
      ),
    );
    await local.parent.create(recursive: true);
    await remote.copy(local.path);
    await backups.stageRestore(local);
    return local;
  }
}
