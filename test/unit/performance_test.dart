import 'dart:convert';
import 'dart:io';

import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/dictionary/deinflector.dart';
import 'package:andillo/core/dictionary/dictionary_repository.dart';
import 'package:andillo/core/dictionary/dictionary_service.dart';
import 'package:andillo/core/dictionary/yomitan_importer.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fixtures.dart';

void main() {
  test('annotates 100 subtitle lines within the MVP budget', () async {
    await ensureFixtures();
    final database = AppDatabase.memory();
    addTearDown(database.close);
    await YomitanImporter(database).importZip(File(miniDictionaryFixture));
    final service = DictionaryService(
      DictionaryRepository(database),
      Deinflector.fromJson(
        jsonDecode(File('assets/dictionary/deinflect.json').readAsStringSync())
            as Map<String, dynamic>,
      ),
    );
    await service.refresh();
    final lines = List.generate(
      100,
      (index) => index.isEven ? '昨日は友達と新しい映画を見ました。' : '日本語を勉強しています。',
    );
    final watch = Stopwatch()..start();
    for (final line in lines) {
      await service.annotate(line);
    }
    watch.stop();
    // Benchmark output is useful in CI logs.
    // ignore: avoid_print
    print('annotate100=${watch.elapsedMilliseconds}ms');
    expect(watch.elapsed, lessThan(const Duration(seconds: 5)));
  });
}
