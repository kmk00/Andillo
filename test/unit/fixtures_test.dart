import 'dart:convert';
import 'dart:io';

import 'package:andillo/core/subtitles/models.dart';
import 'package:andillo/core/subtitles/parsers/ass_parser.dart';
import 'package:andillo/core/subtitles/parsers/srt_parser.dart';
import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fixtures.dart';

void main() {
  setUpAll(ensureFixtures);

  test('generated media fixtures exist', () {
    for (final path in [mediaFixture, mediaMkvFixture]) {
      final file = File(path);
      expect(file.existsSync(), isTrue, reason: path);
      expect(file.lengthSync(), greaterThan(0));
    }
  });

  test('generated Shift_JIS fixture is not valid UTF-8', () {
    final bytes = File(shiftJisFixture).readAsBytesSync();

    expect(bytes, isNotEmpty);
    expect(() => utf8.decode(bytes), throwsA(isA<FormatException>()));
  });

  test('subtitle fixtures parse', () {
    expect(
      AssParser.parse(
        File('test/fixtures/subtitles/spike.ass').readAsStringSync(),
      ).lines,
      hasLength(5),
    );
    expect(
      SrtParser.parse(
        File('test/fixtures/subtitles/spike.srt').readAsStringSync(),
      ).lines,
      hasLength(4),
    );
    expect(
      SrtParser.parse(
        File('test/fixtures/subtitles/spike.vtt').readAsStringSync(),
        format: SubtitleFormat.vtt,
      ).lines,
      hasLength(2),
    );
    expect(
      AssParser.parse(
        File('test/fixtures/subtitles/overlapping.ass').readAsStringSync(),
      ).lines,
      hasLength(3),
    );
  });

  test('mini Yomitan dictionary has the expected banks', () async {
    final bytes = await File(miniDictionaryFixture).readAsBytes();
    final archive = ZipDecoder().decodeBytes(bytes);
    final names = archive.files.map((file) => file.name).toSet();

    expect(
      names,
      containsAll(<String>[
        'index.json',
        'term_bank_1.json',
        'kanji_bank_1.json',
        'meta_bank_1.json',
      ]),
    );

    final termsFile = archive.files.firstWhere(
      (file) => file.name == 'term_bank_1.json',
    );
    final terms = jsonDecode(
      utf8.decode(termsFile.content as List<int>),
    ) as List<dynamic>;
    expect(terms, hasLength(10));
    expect((terms.first as List<dynamic>).first, '食べる');

    final indexFile = archive.files.firstWhere(
      (file) => file.name == 'index.json',
    );
    final index = jsonDecode(
      utf8.decode(indexFile.content as List<int>),
    ) as Map<String, dynamic>;
    expect(index['format'], 3);
    expect(index['title'], 'Mini Test Dictionary');
  });

  test('AI and AniList JSON fixtures parse', () {
    final models = jsonDecode(
      File('test/fixtures/ai/models.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    expect((models['data'] as List<dynamic>).length, 2);

    final anilist = jsonDecode(
      File('test/fixtures/anilist/search.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    final media =
        (anilist['data'] as Map<String, dynamic>)['Page']
            as Map<String, dynamic>;
    expect(
      (media['media'] as List<dynamic>).first,
      isA<Map<String, dynamic>>(),
    );
    final first =
        (media['media'] as List<dynamic>).first as Map<String, dynamic>;
    expect(first['id'], 52991);
  });
}
