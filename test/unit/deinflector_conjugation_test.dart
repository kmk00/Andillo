import 'dart:convert';
import 'dart:io';

import 'package:andillo/core/dictionary/deinflector.dart';
import 'package:andillo/core/dictionary/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Deinflector deinflector;

  setUp(() {
    deinflector = Deinflector.fromJson(
      jsonDecode(File('assets/dictionary/deinflect.json').readAsStringSync())
          as Map<String, dynamic>,
    );
  });

  String? inflect({
    required String surface,
    required String dictionaryForm,
    required String target,
    required String sourcePos,
    required String targetPos,
  }) {
    return deinflector.inflectLike(
      surface: surface,
      dictionaryForm: dictionaryForm,
      targetDictionaryForm: target,
      posMask: DictionaryPos.maskForRuleCsv(sourcePos),
      targetPosMask: DictionaryPos.maskForRuleCsv(targetPos),
    );
  }

  test('conjugates godan, ichidan and irregular verbs like the clip', () {
    expect(
      inflect(
        surface: '残っています',
        dictionaryForm: '残る',
        target: '残す',
        sourcePos: 'v5r',
        targetPos: 'v5s',
      ),
      '残しています',
    );
    expect(
      inflect(
        surface: '残っています',
        dictionaryForm: '残る',
        target: '見る',
        sourcePos: 'v5r',
        targetPos: 'v1',
      ),
      '見ています',
    );
    expect(
      inflect(
        surface: '残っています',
        dictionaryForm: '残る',
        target: '勉強する',
        sourcePos: 'v5r',
        targetPos: 'vs',
      ),
      '勉強しています',
    );
    expect(
      inflect(
        surface: '残っています',
        dictionaryForm: '残る',
        target: '来る',
        sourcePos: 'v5r',
        targetPos: 'vk',
      ),
      '来ています',
    );
  });

  test('keeps past and te forms aligned across verb classes', () {
    expect(
      inflect(
        surface: '残った',
        dictionaryForm: '残る',
        target: '残す',
        sourcePos: 'v5r',
        targetPos: 'v5s',
      ),
      '残した',
    );
    expect(
      inflect(
        surface: '残って',
        dictionaryForm: '残る',
        target: '見る',
        sourcePos: 'v5r',
        targetPos: 'v1',
      ),
      '見て',
    );
  });

  test('conjugates i-adjectives and rejects incompatible families', () {
    expect(
      inflect(
        surface: '新しくて',
        dictionaryForm: '新しい',
        target: '古い',
        sourcePos: 'adj-i',
        targetPos: 'adj-i',
      ),
      '古くて',
    );
    expect(
      inflect(
        surface: '新しかった',
        dictionaryForm: '新しい',
        target: '古い',
        sourcePos: 'adj-i',
        targetPos: 'adj-i',
      ),
      '古かった',
    );
    expect(
      inflect(
        surface: '残っています',
        dictionaryForm: '残る',
        target: '新しい',
        sourcePos: 'v5r',
        targetPos: 'adj-i',
      ),
      isNull,
    );
  });
}
