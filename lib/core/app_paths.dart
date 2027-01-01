import 'dart:io';

import 'package:path/path.dart' as p;

class AppPaths {
  const AppPaths(this.supportDirectory);

  final Directory supportDirectory;

  String get databaseFile => p.join(supportDirectory.path, 'andillo.sqlite');

  Directory get mediaDirectory =>
      Directory(p.join(supportDirectory.path, 'media'));

  Directory get coversDirectory =>
      Directory(p.join(supportDirectory.path, 'covers'));

  Directory get backgroundsDirectory =>
      Directory(p.join(supportDirectory.path, 'backgrounds'));

  Directory get logsDirectory =>
      Directory(p.join(supportDirectory.path, 'logs'));

  Directory get backupsDirectory =>
      Directory(p.join(supportDirectory.path, 'backups'));

  Directory get quizzesDirectory =>
      Directory(p.join(supportDirectory.path, 'quizzes'));

  Future<void> ensureDirectories() async {
    await supportDirectory.create(recursive: true);
    for (final directory in <Directory>[
      mediaDirectory,
      coversDirectory,
      backgroundsDirectory,
      logsDirectory,
      backupsDirectory,
      quizzesDirectory,
    ]) {
      await directory.create(recursive: true);
    }
  }
}
