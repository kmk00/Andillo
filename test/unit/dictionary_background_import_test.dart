import 'dart:io';

import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/dictionary/dictionary_repository.dart';
import 'package:andillo/core/dictionary/yomitan_importer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import '../helpers/fixtures.dart';

void main() {
  test('imports a dictionary in a background isolate', () async {
    final directory = await Directory.systemTemp.createTemp('andillo-dict-');
    final databasePath = p.join(directory.path, 'andillo.sqlite');
    final progress = <double>[];

    final source = await YomitanImporter.importInBackground(
      databasePath: databasePath,
      zipPath: miniDictionaryFixture,
      onProgress: (value, message) => progress.add(value),
    );

    final database = AppDatabase.open(databasePath);
    addTearDown(() async {
      await database.close();
      if (directory.existsSync()) {
        await directory.delete(recursive: true);
      }
    });

    final sources = await DictionaryRepository(database).getSources();
    expect(source.name, 'Mini Test Dictionary');
    expect(progress, isNotEmpty);
    expect(sources, hasLength(1));
    expect(sources.single.termCount, 10);
    expect(sources.single.kanjiCount, 10);
  });
}
