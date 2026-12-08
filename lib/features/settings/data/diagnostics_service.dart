import 'dart:convert';
import 'dart:io';

import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/media/ffmpeg_locator.dart';
import 'package:andillo/core/settings/settings_repository.dart';
import 'package:archive/archive.dart';
import 'package:drift/drift.dart';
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

class IntegrityReport {
  const IntegrityReport({
    required this.ok,
    required this.integrity,
    required this.foreignKeys,
    required this.error,
  });

  final bool ok;
  final List<String> integrity;
  final List<String> foreignKeys;
  final String? error;

  String get summary {
    if (!ok) {
      return 'Database check failed: ${error ?? integrity.join('; ')}';
    }
    return 'Database check passed (${integrity.first})';
  }

  String asText() {
    final buffer = StringBuffer()
      ..writeln('integrity_check:')
      ..writeln('  ${integrity.join('\n  ')}')
      ..writeln('foreign_key_check:')
      ..writeln(
        '  ${foreignKeys.isEmpty ? 'no violations' : foreignKeys.join('\n  ')}',
      );
    if (error != null) {
      buffer.writeln('error: $error');
    }
    return buffer.toString();
  }
}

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
      'app': 'Andillo 1.3.0+8',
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

  Future<IntegrityReport> checkIntegrity() async {
    try {
      final integrity = await _db
          .customSelect('PRAGMA integrity_check')
          .get()
          .then(_firstColumn);
      final foreignKeys = await _db
          .customSelect('PRAGMA foreign_key_check')
          .get()
          .then(_rowsAsText);
      return IntegrityReport(
        ok: integrity.length == 1 && integrity.first == 'ok',
        integrity: integrity,
        foreignKeys: foreignKeys,
        error: null,
      );
    } on Object catch (error) {
      return IntegrityReport(
        ok: false,
        integrity: const ['unavailable'],
        foreignKeys: const [],
        error: '$error',
      );
    }
  }

  /// Builds an opt-in ZIP with diagnostics, integrity output, database counts
  /// and recent logs. It deliberately does not include the database, media
  /// files, AI keys or AI conversation history.
  Future<File> exportBundle(File output) async {
    final integrity = await checkIntegrity();
    final counts = await _tableCounts();
    final manifest = {
      'app': 'Andillo',
      'schemaVersion': _db.schemaVersion,
      'createdAt': DateTime.now().toIso8601String(),
      'privacy':
          'No database, media, AI keys or conversation history is included.',
    };
    final diagnostics = StringBuffer()
      ..writeln('Andillo diagnostic bundle')
      ..writeln('========================')
      ..writeln()
      ..writeln(await asText())
      ..writeln()
      ..writeln('counts:')
      ..writeln(
        counts.entries
            .map((entry) => '  ${entry.key}: ${entry.value}')
            .join('\n'),
      )
      ..writeln()
      ..writeln(integrity.asText());

    final archive = Archive();
    _addText(
      archive,
      'manifest.json',
      const JsonEncoder.withIndent('  ').convert(manifest),
    );
    _addText(archive, 'diagnostics.txt', diagnostics.toString());
    _addText(archive, 'integrity.txt', integrity.asText());

    final logs = _logsDirectory();
    if (logs != null && logs.existsSync()) {
      await for (final entity in logs.list()) {
        if (entity is! File || !entity.path.endsWith('.log')) {
          continue;
        }
        final bytes = await entity.readAsBytes();
        // Keep the bundle small and avoid shipping gigabytes of logs.
        final tail = bytes.length > 2 * 1024 * 1024
            ? bytes.sublist(bytes.length - 2 * 1024 * 1024)
            : bytes;
        archive.addFile(
          ArchiveFile('logs/${p.basename(entity.path)}', tail.length, tail),
        );
      }
    }

    final bytes = ZipEncoder().encode(archive);
    await output.parent.create(recursive: true);
    await output.writeAsBytes(bytes, flush: true);
    return output;
  }

  Directory? _logsDirectory() {
    final databaseFile = _databaseFile;
    if (databaseFile == null) {
      return null;
    }
    return Directory(p.join(p.dirname(databaseFile.path), 'logs'));
  }

  Future<Map<String, int>> _tableCounts() async {
    const tables = [
      'library_shows',
      'library_episodes',
      'subtitle_tracks',
      'dictionary_sources',
      'notes',
      'cards',
      'reviews',
      'media_assets',
      'media_jobs',
      'ai_profiles',
      'ai_threads',
    ];
    final counts = <String, int>{};
    for (final table in tables) {
      try {
        final row = await _db
            .customSelect('SELECT COUNT(*) AS count FROM $table')
            .getSingle();
        counts[table] = row.read<int>('count');
      } on Object {
        counts[table] = -1;
      }
    }
    return counts;
  }

  static List<String> _firstColumn(List<QueryRow> rows) {
    return rows
        .map((row) => '${row.data.values.first ?? ''}')
        .toList(growable: false);
  }

  static List<String> _rowsAsText(List<QueryRow> rows) {
    return rows
        .map(
          (row) => row.data.entries
              .map((entry) => '${entry.key}=${entry.value}')
              .join(', '),
        )
        .toList(growable: false);
  }

  static void _addText(Archive archive, String name, String value) {
    final bytes = utf8.encode(value);
    archive.addFile(ArchiveFile(name, bytes.length, bytes));
  }
}
