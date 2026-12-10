import 'dart:math';

import 'package:andillo/features/jlpt/data/jlpt_repository.dart';
import 'package:andillo/features/jlpt/domain/jlpt_exam_models.dart';
import 'package:andillo/features/jlpt/domain/jlpt_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final Provider<JlptExamService> jlptExamServiceProvider =
    Provider<JlptExamService>(
      (ref) => JlptExamService(ref.watch(jlptRepositoryProvider)),
    );

class JlptExamService {
  JlptExamService(this._repository, {Random? random})
    : _random = random ?? Random();

  final JlptRepository _repository;
  final Random _random;

  Future<JlptExam> generate(JlptExamConfig config) async {
    final words = switch (config.scopeType) {
      JlptScopeType.episode => await _repository.getEpisodeWords(
        config.scopeId,
        level: config.level,
      ),
      JlptScopeType.show => await _repository.getShowWords(
        config.scopeId,
        level: config.level,
      ),
    };
    if (words.isEmpty) {
      throw JlptExamException(
        'No ${config.level.label} words were found in this media. '
        'Run the JLPT analysis first or choose another level.',
      );
    }

    final terms = await _repository.getTermsForExpressions(
      words.map((word) => word.expression),
    );
    final candidates = <_Candidate>[
      for (final word in words)
        if (terms[word.expression] case final term? when term.hasDefinition)
          _Candidate(word: word, term: term),
    ];
    if (candidates.isEmpty) {
      throw JlptExamException(
        'The dictionary has no definitions for the ${config.level.label} '
        'words in this media.',
      );
    }

    final fallbackDistractors = candidates.length < 6
        ? await _repository.getRandomTermsAtLevel(config.level, random: _random)
        : const <JlptTerm>[];
    final distractors = <JlptTerm>[
      for (final candidate in candidates) candidate.term,
      ...fallbackDistractors,
    ];
    final usableDistractors = distractors
        .where((term) => term.hasDefinition)
        .toList(growable: false);
    final pool = [...candidates]
      ..shuffle(_random)
      ..sort((a, b) {
        if (a.word.known == b.word.known) {
          return 0;
        }
        return a.word.known ? 1 : -1;
      });

    final enabledTypes = config.types.toList(growable: false);
    final types = enabledTypes.isEmpty
        ? const [
            JlptQuestionType.meaning,
            JlptQuestionType.reading,
            JlptQuestionType.cloze,
          ]
        : enabledTypes;
    final questions = <JlptExamQuestion>[];
    final used = <String>{};
    var typeIndex = 0;

    for (final candidate in pool) {
      if (questions.length >= config.questionCount) {
        break;
      }
      if (!used.add(candidate.word.expression)) {
        continue;
      }
      JlptExamQuestion? question;
      for (var offset = 0; offset < types.length; offset++) {
        final type = types[(typeIndex + offset) % types.length];
        question = _buildQuestion(
          type: type,
          candidate: candidate,
          candidates: candidates,
          distractors: usableDistractors,
        );
        if (question != null) {
          typeIndex = (typeIndex + offset + 1) % types.length;
          break;
        }
      }
      if (question == null) {
        used.remove(candidate.word.expression);
        continue;
      }
      questions.add(question);
    }

    if (questions.isEmpty) {
      throw const JlptExamException(
        'Could not build a valid exam from the available vocabulary. '
        'Try another level or add more subtitle lines.',
      );
    }
    return JlptExam(
      config: config,
      questions: questions,
      createdAt: DateTime.now(),
    );
  }

  JlptExamQuestion? _buildQuestion({
    required JlptQuestionType type,
    required _Candidate candidate,
    required List<_Candidate> candidates,
    required List<JlptTerm> distractors,
  }) {
    return switch (type) {
      JlptQuestionType.meaning => _meaningQuestion(candidate, distractors),
      JlptQuestionType.reading => _readingQuestion(candidate, distractors),
      JlptQuestionType.cloze => _clozeQuestion(
        candidate,
        candidates,
        distractors,
      ),
    };
  }

  JlptExamQuestion? _meaningQuestion(
    _Candidate candidate,
    List<JlptTerm> distractors,
  ) {
    final correct = candidate.term.definition?.trim();
    if (correct == null || correct.isEmpty) {
      return null;
    }
    final others = _distinct(
      distractors.map((term) => term.definition).whereType<String>(),
      exclude: correct,
      length: 3,
    );
    if (others.length < 3) {
      return null;
    }
    final choices = [correct, ...others]..shuffle(_random);
    return JlptExamQuestion(
      type: JlptQuestionType.meaning,
      expression: candidate.word.expression,
      reading: candidate.term.reading ?? candidate.word.reading,
      prompt: candidate.word.expression,
      choices: choices,
      correctIndex: choices.indexOf(correct),
      explanation: correct,
    );
  }

  JlptExamQuestion? _readingQuestion(
    _Candidate candidate,
    List<JlptTerm> distractors,
  ) {
    final correct = candidate.term.reading ?? candidate.word.reading ?? '';
    if (correct.isEmpty || correct == candidate.word.expression) {
      return null;
    }
    final others = _distinct(
      distractors.where((term) => term.hasReading).map((term) => term.reading!),
      exclude: correct,
      length: 3,
    );
    if (others.length < 3) {
      return null;
    }
    final choices = [correct, ...others]..shuffle(_random);
    return JlptExamQuestion(
      type: JlptQuestionType.reading,
      expression: candidate.word.expression,
      reading: correct,
      prompt: candidate.word.expression,
      choices: choices,
      correctIndex: choices.indexOf(correct),
      explanation: candidate.term.definition,
    );
  }

  JlptExamQuestion? _clozeQuestion(
    _Candidate candidate,
    List<_Candidate> candidates,
    List<JlptTerm> distractors,
  ) {
    final sentence = candidate.word.exampleSentence;
    final surface = candidate.word.exampleSurface ?? candidate.word.expression;
    if (sentence == null ||
        sentence.isEmpty ||
        surface.isEmpty ||
        !sentence.contains(surface)) {
      return null;
    }
    final correct = candidate.word.expression;
    final others = _distinct(
      [
        ...candidates.map((item) => item.word.expression),
        ...distractors.map((term) => term.expression),
      ],
      exclude: correct,
      length: 3,
    );
    if (others.length < 3) {
      return null;
    }
    final choices = [correct, ...others]..shuffle(_random);
    return JlptExamQuestion(
      type: JlptQuestionType.cloze,
      expression: correct,
      reading: candidate.term.reading ?? candidate.word.reading,
      prompt: sentence.replaceFirst(surface, '［…］'),
      choices: choices,
      correctIndex: choices.indexOf(correct),
      explanation: candidate.term.definition,
      sourceSentence: sentence,
    );
  }

  List<String> _distinct(
    Iterable<String> values, {
    required String exclude,
    required int length,
  }) {
    final candidates = <String>[];
    final seen = <String>{exclude};
    for (final raw in values) {
      final clean = raw.trim();
      if (clean.isEmpty || !seen.add(clean)) {
        continue;
      }
      candidates.add(clean);
    }
    candidates.shuffle(_random);
    return candidates.take(length).toList(growable: false);
  }
}

class _Candidate {
  const _Candidate({required this.word, required this.term});

  final JlptWordStats word;
  final JlptTerm term;
}
