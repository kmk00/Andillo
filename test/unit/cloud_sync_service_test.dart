import 'dart:io';

import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/media/media_repository.dart';
import 'package:andillo/core/media/media_store.dart';
import 'package:andillo/core/settings/settings_repository.dart';
import 'package:andillo/features/settings/data/backup_service.dart';
import 'package:andillo/features/sync/data/cloud_sync_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  test(
    'cloud folder sync uploads, reports status and stages a restore',
    () async {
      final support = await Directory.systemTemp.createTemp('andillo-sync-');
      final remote = await Directory.systemTemp.createTemp('andillo-cloud-');
      final databasePath = p.join(support.path, 'andillo.sqlite');
      final database = AppDatabase.open(databasePath);
      addTearDown(() async {
        await database.close();
        for (final dir in [support, remote]) {
          if (dir.existsSync()) {
            await dir.delete(recursive: true);
          }
        }
      });

      final store = MediaStore(support);
      final service = CloudSyncService(
        backups: BackupService(
          supportDirectory: support,
          databasePath: databasePath,
          database: database,
          mediaRepository: MediaRepository(database),
          store: store,
        ),
        settings: SettingsRepository(database),
      );

      expect(await service.backend(), SyncBackend.folder);
      await service.setBackend(SyncBackend.webdav);
      expect(await service.backend(), SyncBackend.webdav);
      await service.setBackend(SyncBackend.folder);

      var status = await service.status();
      expect(status.configured, isFalse);
      expect(status.hasRemote, isFalse);

      await service.setFolder(remote.path);
      status = await service.status();
      expect(status.configured, isTrue);
      expect(status.hasRemote, isFalse);

      final result = await service.upload();
      expect(result.bytes, greaterThan(0));
      expect(
        File(p.join(remote.path, 'andillo-sync.zip')).existsSync(),
        isTrue,
      );

      status = await service.status();
      expect(status.hasRemote, isTrue);
      expect(status.remoteUpdatedAt, isNotNull);
      expect(status.lastUploadAt, isNotNull);

      final staged = await service.stageRestore();
      expect(staged.existsSync(), isTrue);
      expect(
        File(p.join(support.path, 'restore-staging', 'andillo.sqlite'))
            .existsSync(),
        isTrue,
      );
      expect(
        File(p.join(support.path, 'restore-pending')).existsSync(),
        isTrue,
      );
    },
  );
}
