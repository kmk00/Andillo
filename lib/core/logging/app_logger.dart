import 'dart:io';

import 'package:logging/logging.dart';
import 'package:path/path.dart' as p;

class AppLogger {
  static const int _maxLogBytes = 5 * 1024 * 1024;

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
    final rotated = File('${file.path}.1');
    if (rotated.existsSync()) {
      rotated.deleteSync();
    }
    file.renameSync(rotated.path);
  }
}
