import 'dart:io';

import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/dictionary/yomitan_importer.dart';
import 'package:path/path.dart' as p;

/// Imports a Yomitan dictionary ZIP into the local app database.
///
/// Usage from the repository root:
///   dart run tool/seed_dictionary.dart [optional-sqlite-path] [optional-zip-path]
///
/// Without a ZIP path it imports `test/fixtures/dictionary/mini_dict.zip`.
Future<void> main(List<String> args) async {
  final home = Platform.environment['HOME'];
  final databasePath = args.isNotEmpty
      ? args.first
      : p.join(
          home ?? '.',
          '.local',
          'share',
          'io.andillo.andillo',
          'andillo.sqlite',
        );
  final zipPath = args.length > 1
      ? args[1]
      : 'test/fixtures/dictionary/mini_dict.zip';

  final database = AppDatabase.open(databasePath);
  try {
    final source = await YomitanImporter(database).importZip(File(zipPath));
    stdout.writeln(
      'Imported ${source.name}: '
      '${source.termCount} terms, ${source.kanjiCount} kanji',
    );
  } finally {
    await database.close();
  }
}
