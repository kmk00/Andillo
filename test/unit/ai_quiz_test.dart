import 'package:andillo/features/ai/domain/ai_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses a plain JSON quiz', () {
    final quiz = AiQuiz.tryParse(
      '{"question":"What does 映画 mean?",'
      ' "options":["movie","cat","food","friend"],'
      ' "answer":0,"explanation":"映画 means movie."}',
    );
    expect(quiz, isNotNull);
    expect(quiz!.question, 'What does 映画 mean?');
    expect(quiz.options, hasLength(4));
    expect(quiz.answerIndex, 0);
    expect(quiz.explanation, '映画 means movie.');
  });

  test('parses a fenced JSON quiz and letter answer', () {
    final quiz = AiQuiz.tryParse('''
Here is the quiz:
```json
{"question":"Choose the reading","options":["えいが","ねこ","みず","やま"],"answer":"A","explanation":"映画 is えいが."}
```
''');
    expect(quiz, isNotNull);
    expect(quiz!.answerIndex, 0);
    expect(quiz.options.first, 'えいが');
  });

  test('supports option objects', () {
    final quiz = AiQuiz.tryParse(
      '{"question":"Pick one","options":['
      ' {"text":"one"},{"text":"two"},{"text":"three"}],"correctIndex":1}',
    );
    expect(quiz, isNotNull);
    expect(quiz!.options, ['one', 'two', 'three']);
    expect(quiz.answerIndex, 1);
  });

  test('rejects malformed or incomplete quizzes', () {
    expect(AiQuiz.tryParse('not json'), isNull);
    expect(
      AiQuiz.tryParse('{"question":"x","options":["a"],"answer":0}'),
      isNull,
    );
    expect(
      AiQuiz.tryParse('{"question":"x","options":["a","b"],"answer":5}'),
      isNull,
    );
  });
}
