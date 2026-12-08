import 'dart:io';

import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/features/library/data/library_import.dart';
import 'package:andillo/features/library/data/library_repository.dart';

/// Imports every show/episode/subtitle group found in a folder.
///
/// Usage:
///   dart run tool/seed_library.dart `<sqlite-path>` `<media-folder>`
Future<void> main(List<String> args) async {
  if (args.length < 2) {
    stderr.writeln(
      'usage: dart run tool/seed_library.dart <sqlite-path> <media-folder>',
    );
    exit(64);
  }
  final database = AppDatabase.open(args[0]);
  try {
    final repository = LibraryRepository(database);
    final scan = await const LibraryScanner().scan(Directory(args[1]));
    for (final error in scan.errors) {
      stderr.writeln('scan error: $error');
    }
    for (final group in scan.groups) {
      final result = await LibraryImportService(repository).importGroup(group);
      stdout.writeln(
        '${group.showName}: ${result.episodesImported} episodes, '
        '${result.subtitlesLinked} subtitles, ${result.skipped} skipped',
      );
    }
  } finally {
    await database.close();
  }
}
