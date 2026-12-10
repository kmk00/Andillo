import 'dart:convert';
import 'dart:io';

import 'package:andillo/features/jlpt/data/jlpt_vocabulary.dart';
import 'package:andillo/features/jlpt/domain/jlpt_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses the bundled fallback list', () {
    final vocabulary = JlptVocabulary.fromJsonString(
      File('assets/jlpt/jlpt_words.json').readAsStringSync(),
    );
    expect(vocabulary.expressionLevels.length, greaterThan(7000));
    expect(vocabulary.resolve(expression: '会う', reading: 'あう'), JlptLevel.n5);
    expect(vocabulary.resolve(expression: '現像', reading: 'げんぞう'), JlptLevel.n1);
    expect(vocabulary.resolve(expression: '食べる', reading: 'たべる'), JlptLevel.n5);
  });

  test('dictionary tags win over the fallback', () {
    final vocabulary = JlptVocabulary.fromJsonString(
      jsonEncode({
        'entries': [
          {'expression': '会う', 'reading': 'あう', 'level': 1},
        ],
      }),
    );
    expect(
      vocabulary.resolve(
        expression: '会う',
        reading: 'あう',
        tags: const ['jlpt-n3'],
      ),
      JlptLevel.n3,
    );
  });

  test('resolves through a unique reading when the expression differs', () {
    final vocabulary = JlptVocabulary.fromJsonString(
      jsonEncode({
        'entries': [
          {'expression': '食べる', 'reading': 'たべる', 'level': 1},
        ],
      }),
    );
    expect(vocabulary.resolve(expression: '食べました', reading: 'たべました'), isNull);
    expect(vocabulary.resolve(expression: '食う', reading: 'たべる'), JlptLevel.n5);
  });

  test('normalizes leading and trailing tildes', () {
    final vocabulary = JlptVocabulary.fromJsonString(
      jsonEncode({
        'entries': [
          {'expression': '～画', 'reading': 'かく', 'level': 3},
        ],
      }),
    );
    expect(vocabulary.resolve(expression: '画'), JlptLevel.n3);
  });
}
