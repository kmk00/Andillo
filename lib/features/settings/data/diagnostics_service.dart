import 'dart:io';

import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/media/ffmpeg_locator.dart';
import 'package:andillo/core/settings/settings_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

final Provider<DiagnosticsService> diagnosticsServiceProvider =
    Provider<DiagnosticsService>((ref) {
      final databasePath = ref.watch(databaseFilePathProvider);
      return DiagnosticsService(
        ref.watch(appDatabaseProvider),
        databasePath == null ? null : File(databasePath),
      );
    });

class DiagnosticsService {
  DiagnosticsService(this._db, this._databaseFile);

  final AppDatabase _db;
  final File? _databaseFile;

  Future<Map<String, String>> collect() async {
    final locator = FfmpegLocator();
    var ffmpeg = 'not found';
    var ffmpegVersion = '—';
    try {
      final path = await locator.resolveFfmpeg();
      if (path != null) {
        ffmpeg = path;
        final version = await locator.validate();
        ffmpegVersion = version.version;
      }
    } on Object {
      ffmpeg = 'error';
    }
    final media = await _db
        .customSelect(
          'SELECT COUNT(*) AS count, COALESCE(SUM(bytes), 0) AS bytes FROM media_assets',
        )
        .getSingle();
    final dbFile = _databaseFile;
    return {
      'app': 'Andillo 0.1.0+1',
      'platform':
          '${Platform.operatingSystem} ${Platform.operatingSystemVersion}',
      'schema': '${_db.schemaVersion}',
      'database': dbFile != null && dbFile.existsSync()
          ? '${(dbFile.lengthSync() / 1024 / 1024).toStringAsFixed(1)} MB'
          : 'in-memory',
      'media':
          '${media.read<int>('count')} files, '
          '${(media.read<int>('bytes') / 1024 / 1024).toStringAsFixed(1)} MB',
      'ffmpeg': '$ffmpeg ($ffmpegVersion)',
      'data folder': dbFile == null ? '—' : p.dirname(dbFile.path),
    };
  }

  Future<String> asText() async {
    final values = await collect();
    return values.entries
        .map((entry) => '${entry.key}: ${entry.value}')
        .join('\n');
  }
}
