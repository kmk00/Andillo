import 'dart:convert';
import 'dart:io';

import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/dictionary/deinflector.dart';
import 'package:andillo/core/dictionary/dictionary_repository.dart';
import 'package:andillo/core/dictionary/dictionary_service.dart';
import 'package:andillo/core/dictionary/models.dart';
import 'package:andillo/core/dictionary/yomitan_importer.dart';
import 'package:andillo/core/subtitles/models.dart';
import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fixtures.dart';

void main() {
  late AppDatabase database;
  late DictionaryRepository repository;
  late DictionaryService service;
  late Deinflector deinflector;

  setUp(() async {
    database = AppDatabase.memory();
    repository = DictionaryRepository(database);
    deinflector = Deinflector.fromJson(
      jsonDecode(File('assets/dictionary/deinflect.json').readAsStringSync())
          as Map<String, dynamic>,
    );
    service = DictionaryService(repository, deinflector);
  });

  tearDown(() async {
    await database.close();
  });

  Future<void> importMini() async {
    await YomitanImporter(database).importZip(File(miniDictionaryFixture));
    await service.refresh();
  }

  test('imports mini Yomitan dictionary with meta and kanji', () async {
    await importMini();

    final sources = await repository.getSources();
    expect(sources, hasLength(1));
    expect(sources.single.name, 'Mini Test Dictionary');
    expect(sources.single.termCount, 10);
    expect(sources.single.kanjiCount, 10);
    expect(sources.single.enabled, isTrue);

    final expressions = await repository.getExpressions({sources.single.id});
    expect(expressions, containsAll(['食べる', '映画', '友達', '見る']));
  });

  test('imports a kanji-only Yomitan dictionary such as KANJIDIC', () async {
    final archive = Archive();
    void addJson(String name, Object value) {
      final bytes = utf8.encode(jsonEncode(value));
      archive.addFile(ArchiveFile(name, bytes.length, bytes));
    }

    addJson('index.json', {
      'title': 'KANJIDIC test',
      'format': 3,
      'revision': 'test',
    });
    addJson('kanji_bank_1.json', [
      [
        '亜',
        'ア',
        'つ.ぐ',
        'jouyou',
        ['Asia', 'rank next'],
        {'strokes': '7'},
      ],
    ]);

    final directory = Directory.systemTemp.createTempSync('andillo-kanjidic-');
    final file = File('${directory.path}/KANJIDIC.zip')
      ..writeAsBytesSync(ZipEncoder().encode(archive));
    try {
      final source = await YomitanImporter(database).importZip(file);
      expect(source.name, 'KANJIDIC test');
      expect(source.termCount, 0);
      expect(source.kanjiCount, 1);

      await service.refresh();
      final kanji = await service.getKanji('亜');
      expect(kanji, hasLength(1));
      expect(kanji.single.meanings, contains('Asia'));
    } finally {
      directory.deleteSync(recursive: true);
    }
  });

  test('deinflects common forms', () {
    final forms = deinflector
        .deinflect('食べさせられたくなかった')
        .map((form) => form.text)
        .toSet();

    expect(forms, contains('食べる'));
    expect(
      deinflector.deinflect('見ました').map((form) => form.text),
      contains('見る'),
    );
    expect(
      deinflector.deinflect('美しくなかった').map((form) => form.text),
      contains('美しい'),
    );
  });

  test('annotates a sentence and exposes structured definitions', () async {
    await importMini();

    final line = await service.annotate('友達と新しい映画を見ました。');
    final matched = {
      for (final token in line.tokens)
        if (token.match != null) token.text: token.match!,
    };

    expect(matched.keys, containsAll(['友達', '新しい', '映画', '見ました']));
    expect(matched['映画']!.entries.first.definitions, isNotEmpty);
    expect(matched['映画']!.reading, 'えいが');

    final movie = matched['映画']!;
    expect(movie.entries.first.definitions.first, isA<GlossaryElement>());
    expect(movie.entries.first.frequencyJson, isNull);
  });

  test('marks known words and invalidates annotations', () async {
    await importMini();

    final before = await service.annotate('映画');
    expect(before.tokens.first.match, isNotNull);
    expect(before.tokens.first.isKnown, isFalse);

    await service.markKnown(before.tokens.first.match!);
    final after = await service.annotate('映画');
    expect(after.tokens.first.isKnown, isTrue);

    await service.unmarkKnown('映画');
    final reset = await service.annotate('映画');
    expect(reset.tokens.first.isKnown, isFalse);
  });

  test('loads kanji metadata', () async {
    await importMini();

    final kanji = await service.getKanji('映画');
    expect(kanji.map((entry) => entry.character), contains('映'));
  });

  test('reports enabled sources and bumps the revision on changes', () async {
    expect(service.hasEnabledSources, isFalse);
    final beforeImport = service.revision;

    await importMini();

    expect(service.hasEnabledSources, isTrue);
    expect(service.revision, greaterThan(beforeImport));
    final afterImport = service.revision;

    final annotated = await service.annotate('映画');
    await service.markKnown(annotated.tokens.first.match!);

    expect(service.revision, greaterThan(afterImport));
  });

  test('replaces the same-named dictionary on re-import', () async {
    await importMini();
    await importMini();

    final sources = await repository.getSources();
    expect(sources, hasLength(1));
    expect(sources.single.termCount, 10);
  });

  test('keeps subtitle model compatible with dictionary results', () {
    const line = SubtitleLine(
      index: 0,
      startMs: 0,
      endMs: 1000,
      text: '映画',
      rawText: '映画',
    );
    expect(line.isActiveAt(500), isTrue);
  });
}
