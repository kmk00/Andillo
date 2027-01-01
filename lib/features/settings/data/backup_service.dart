import 'dart:convert';
import 'dart:io';

import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/media/media_repository.dart';
import 'package:andillo/core/media/media_store.dart';
import 'package:andillo/core/settings/settings_repository.dart';
import 'package:archive/archive.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

final Provider<BackupService> backupServiceProvider = Provider<BackupService>((
  ref,
) {
  final databasePath = ref.watch(databaseFilePathProvider);
  if (databasePath == null) {
    throw StateError('Backups require a file-backed database');
  }
  final support = Directory(p.dirname(databasePath));
  return BackupService(
    supportDirectory: support,
    databasePath: databasePath,
    database: ref.watch(appDatabaseProvider),
    mediaRepository: ref.watch(mediaRepositoryProvider),
    store: ref.watch(mediaStoreProvider),
  );
});

class BackupResult {
  const BackupResult({required this.file, required this.bytes});

  final File file;
  final int bytes;
}

class BackupService {
  BackupService({
    required this.supportDirectory,
    required this.databasePath,
    required this.database,
    required this.mediaRepository,
    required this.store,
  });

  final Directory supportDirectory;
  final String databasePath;
  final AppDatabase database;
  final MediaRepository mediaRepository;
  final MediaStore store;

  Future<BackupResult> create({File? output}) async {
    await database.customStatement('PRAGMA wal_checkpoint(TRUNCATE)');
    final archive = Archive();
    final now = DateTime.now();
    final manifest = {
      'app': 'Andillo',
      'schemaVersion': database.schemaVersion,
      'createdAt': now.toIso8601String(),
    };
    final manifestBytes = utf8.encode(
      const JsonEncoder.withIndent('  ').convert(manifest),
    );
    archive.addFile(
      ArchiveFile('manifest.json', manifestBytes.length, manifestBytes),
    );

    final databaseFile = File(databasePath);
    if (databaseFile.existsSync()) {
      final bytes = await databaseFile.readAsBytes();
      archive.addFile(ArchiveFile('andillo.sqlite', bytes.length, bytes));
    }

    final assets = await mediaRepository.allAssets();
    for (final asset in assets) {
      final file = store.fileFor(asset);
      if (!file.existsSync()) {
        continue;
      }
      final bytes = await file.readAsBytes();
      archive.addFile(ArchiveFile(asset.relativePath, bytes.length, bytes));
    }

    for (final name in const ['covers', 'backgrounds', 'quizzes']) {
      final directory = Directory(p.join(supportDirectory.path, name));
      if (!directory.existsSync()) {
        continue;
      }
      await for (final entity in directory.list(recursive: true)) {
        if (entity is! File) {
          continue;
        }
        final relative = p.relative(entity.path, from: supportDirectory.path);
        final bytes = await entity.readAsBytes();
        archive.addFile(ArchiveFile(relative, bytes.length, bytes));
      }
    }

    final encoded = ZipEncoder().encode(archive);
    final target =
        output ??
        File(
          p.join(
            supportDirectory.path,
            'backups',
            'andillo-backup-${_stamp(now)}.zip',
          ),
        );
    await target.parent.create(recursive: true);
    await target.writeAsBytes(encoded);
    return BackupResult(file: target, bytes: encoded.length);
  }

  Future<void> restoreTo(File backup, Directory target) async {
    final archive = ZipDecoder().decodeBytes(await backup.readAsBytes());
    await target.create(recursive: true);
    for (final file in archive.files) {
      if (!file.isFile) {
        continue;
      }
      final name = p.normalize(file.name);
      if (name.startsWith('..') || p.isAbsolute(name)) {
        throw FormatException('Unsafe backup entry: ${file.name}');
      }
      final destination = File(p.join(target.path, name));
      await destination.parent.create(recursive: true);
      await destination.writeAsBytes(file.content);
    }
  }

  /// Extracts a backup into a staging folder and marks it for the next start.
  ///
  /// The running app keeps its current database; bootstrap applies the staged
  /// backup before opening SQLite.
  Future<void> stageRestore(File backup) async {
    final staging = Directory(p.join(supportDirectory.path, 'restore-staging'));
    if (staging.existsSync()) {
      await staging.delete(recursive: true);
    }
    await restoreTo(backup, staging);
    if (!File(p.join(staging.path, 'andillo.sqlite')).existsSync()) {
      await staging.delete(recursive: true);
      throw const FormatException('Backup does not contain andillo.sqlite');
    }
    File(p.join(supportDirectory.path, 'restore-pending'))
        .writeAsStringSync(backup.path);
  }

  static Future<void> applyStagedRestore(Directory supportDirectory) async {
    final marker = File(p.join(supportDirectory.path, 'restore-pending'));
    final staging = Directory(p.join(supportDirectory.path, 'restore-staging'));
    if (!marker.existsSync() || !staging.existsSync()) {
      return;
    }
    for (final name in const ['media', 'covers', 'backgrounds', 'quizzes']) {
      final current = Directory(p.join(supportDirectory.path, name));
      if (current.existsSync()) {
        await current.delete(recursive: true);
      }
      final restored = Directory(p.join(staging.path, name));
      if (restored.existsSync()) {
        await restored.rename(current.path);
      }
    }
    for (final name in const [
      'andillo.sqlite',
      'andillo.sqlite-wal',
      'andillo.sqlite-shm',
    ]) {
      final current = File(p.join(supportDirectory.path, name));
      if (current.existsSync()) {
        await current.delete();
      }
    }
    final restoredDb = File(p.join(staging.path, 'andillo.sqlite'));
    if (restoredDb.existsSync()) {
      await restoredDb.copy(p.join(supportDirectory.path, 'andillo.sqlite'));
    }
    await staging.delete(recursive: true);
    await marker.delete();
  }

  static String _stamp(DateTime value) {
    String two(int number) => number.toString().padLeft(2, '0');
    return '${value.year}${two(value.month)}${two(value.day)}-'
        '${two(value.hour)}${two(value.minute)}${two(value.second)}';
  }
}
