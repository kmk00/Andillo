import 'package:andillo/features/jlpt/domain/jlpt_models.dart';

enum JlptQuestionType { meaning, reading, cloze }

class JlptExamConfig {
  const JlptExamConfig({
    required this.scopeType,
    required this.scopeId,
    required this.level,
    this.questionCount = 20,
    this.types = const {
      JlptQuestionType.meaning,
      JlptQuestionType.reading,
      JlptQuestionType.cloze,
    },
  });

  final JlptScopeType scopeType;
  final String scopeId;
  final JlptLevel level;
  final int questionCount;
  final Set<JlptQuestionType> types;
}

class JlptExamQuestion {
  const JlptExamQuestion({
    required this.type,
    required this.expression,
    required this.prompt,
    required this.choices,
    required this.correctIndex,
    this.reading,
    this.explanation,
    this.sourceSentence,
  });

  final JlptQuestionType type;
  final String expression;
  final String? reading;
  final String prompt;
  final List<String> choices;
  final int correctIndex;
  final String? explanation;
  final String? sourceSentence;

  String get correctAnswer => choices[correctIndex];
}

class JlptExam {
  const JlptExam({
    required this.config,
    required this.questions,
    required this.createdAt,
  });

  final JlptExamConfig config;
  final List<JlptExamQuestion> questions;
  final DateTime createdAt;

  bool get isEmpty => questions.isEmpty;
}

class JlptExamException implements Exception {
  const JlptExamException(this.message);

  final String message;

  @override
  String toString() => message;
}
