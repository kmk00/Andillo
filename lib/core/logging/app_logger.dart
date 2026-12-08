import 'dart:io';

import 'package:logging/logging.dart';
import 'package:path/path.dart' as p;

class AppLogger {
  static const int _maxLogBytes = 5 * 1024 * 1024;
  static const int _maxBackups = 4;

  static Future<void> initialize(Directory logDirectory) async {
    await logDirectory.create(recursive: true);
    final logFile = File(p.join(logDirectory.path, 'andillo.log'));
    await _rotateIfNeeded(logFile);

    Logger.root.level = Level.INFO;
    Logger.root.onRecord.listen((record) {
      final buffer = StringBuffer()
        ..write(record.time.toIso8601String())
        ..write(' [')
        ..write(record.level.name)
        ..write('] ')
        ..write(record.loggerName)
        ..write(': ')
        ..write(record.message);
      if (record.error != null) {
        buffer.write(' | error=${record.error}');
      }
      if (record.stackTrace != null) {
        buffer
          ..write('\n')
          ..write(record.stackTrace);
      }
      buffer.writeln();
      try {
        logFile.writeAsStringSync(
          buffer.toString(),
          mode: FileMode.append,
          flush: true,
        );
      } on FileSystemException {
        // Logging must never take the app down.
      }
    });

    Logger('Andillo').info('Logging initialized: ${logFile.path}');
  }

  static Future<void> _rotateIfNeeded(File file) async {
    if (!file.existsSync()) {
      return;
    }
    if (file.lengthSync() < _maxLogBytes) {
      return;
    }
    final oldest = File('${file.path}.$_maxBackups');
    if (oldest.existsSync()) {
      oldest.deleteSync();
    }
    for (var index = _maxBackups - 1; index >= 1; index--) {
      final source = File('${file.path}.$index');
      if (source.existsSync()) {
        source.renameSync('${file.path}.${index + 1}');
      }
    }
    file.renameSync('${file.path}.1');
  }

  /// Exposed for rotation tests without writing 5 MB of log output.
  static Future<void> rotateForTesting(
    File file, {
    int maxBytes = _maxLogBytes,
  }) async {
    if (file.existsSync() && file.lengthSync() >= maxBytes) {
      final oldest = File('${file.path}.$_maxBackups');
      if (oldest.existsSync()) {
        oldest.deleteSync();
      }
      for (var index = _maxBackups - 1; index >= 1; index--) {
        final source = File('${file.path}.$index');
        if (source.existsSync()) {
          source.renameSync('${file.path}.${index + 1}');
        }
      }
      file.renameSync('${file.path}.1');
    }
  }
}
