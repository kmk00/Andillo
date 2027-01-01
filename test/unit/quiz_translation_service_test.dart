import 'package:andillo/features/quiz/data/quiz_translation_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses JSON translations, strips fences and ignores unknown ids', () {
    final result = AiQuizLineTranslator.parseTranslations(
      '''
```json
{"0": "I watched a movie.", "1": {"translation": "See you!"}, "2": "ignored", "3": "   "}
```
''',
      {'0', '1', '3'},
    );
    expect(result, {'0': 'I watched a movie.', '1': 'See you!'});
  });

  test('returns an empty map for malformed or missing JSON', () {
    expect(AiQuizLineTranslator.parseTranslations('no json', {'0'}), isEmpty);
    expect(AiQuizLineTranslator.parseTranslations('{"0": }', {'0'}), isEmpty);
    expect(AiQuizLineTranslator.parseTranslations('[1, 2, 3]', {'0'}), isEmpty);
  });
}
