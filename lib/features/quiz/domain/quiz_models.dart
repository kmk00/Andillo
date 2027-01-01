import 'package:andillo/features/jlpt/domain/jlpt_models.dart';

/// The kinds of tasks a clip quiz ("Sprawdzian") can generate.
enum QuizQuestionType {
  /// 4-choice dictionary meaning of a word from the clip.
  multipleChoice,

  /// Free-form: explain what is going on in the scene.
  freeMeaning,

  /// Free-form: translate the line(s) from the clip.
  translation,

  /// 4-choice meaning of a kanji that appears in the clip.
  kanjiMeaning,

  /// 4-choice: which word can be heard in the clip.
  listeningChoice,

  /// 4-choice: how a word from the clip is read.
  readingChoice,

  /// 4-choice: fill the missing word in the transcript.
  clozeChoice,

  /// True/false statement about the clip.
  trueFalse;

  bool get isFreeResponse =>
      this == QuizQuestionType.freeMeaning ||
      this == QuizQuestionType.translation;

  bool get isTrueFalse => this == QuizQuestionType.trueFalse;

  bool get isChoice => !isFreeResponse && !isTrueFalse;

  static QuizQuestionType fromName(String? value) {
    for (final type in values) {
      if (type.name == value) {
        return type;
      }
    }
    return QuizQuestionType.multipleChoice;
  }
}

const Set<QuizQuestionType> allQuizQuestionTypes = {
  QuizQuestionType.multipleChoice,
  QuizQuestionType.freeMeaning,
  QuizQuestionType.translation,
  QuizQuestionType.kanjiMeaning,
  QuizQuestionType.listeningChoice,
  QuizQuestionType.readingChoice,
  QuizQuestionType.clozeChoice,
  QuizQuestionType.trueFalse,
};

/// Upper bound for a single generated quiz. The generator will return fewer
/// questions when the episode does not contain enough usable material.
const int maxQuizQuestionCount = 100;

/// Prior quiz context for an episode. Questions already asked are skipped in
/// favour of fresh material, while questions missed in earlier attempts are
/// revisited automatically.
class QuizGenerationHistory {
  const QuizGenerationHistory({
    this.askedFingerprints = const <String>{},
    this.problematicQuestions = const <QuizQuestion>[],
    this.previousQuestions = const <QuizQuestion>[],
  });

  /// Fingerprints of every question asked so far for this episode.
  final Set<String> askedFingerprints;

  /// Questions answered incorrectly in at least one earlier attempt.
  final List<QuizQuestion> problematicQuestions;

  /// All previously generated questions for this episode, in history order.
  final List<QuizQuestion> previousQuestions;
}

class QuizConfig {
  const QuizConfig({
    required this.levels,
    this.questionCount = 10,
    this.types = allQuizQuestionTypes,
    this.subtitleOffsetMs = 0,
    this.audioTrackIndex = 0,
    this.subtitleTrackId,
  });

  factory QuizConfig.fromJson(Map<String, dynamic> json) {
    final rawLevels = json['levels'];
    final levels = <JlptLevel>{
      if (rawLevels is List)
        for (final raw in rawLevels)
          for (final level in JlptLevel.values)
            if (level.name == raw || level.label == raw) level,
    };
    final rawTypes = json['types'];
    final types = <QuizQuestionType>{
      if (rawTypes is List)
        for (final raw in rawTypes) QuizQuestionType.fromName('$raw'),
    };
    return QuizConfig(
      levels: levels.isEmpty ? const {JlptLevel.n5, JlptLevel.n4} : levels,
      questionCount: (json['questionCount'] as num?)?.toInt() ?? 10,
      types: types.isEmpty ? allQuizQuestionTypes : types,
      subtitleOffsetMs: (json['subtitleOffsetMs'] as num?)?.toInt() ?? 0,
      audioTrackIndex: (json['audioTrackIndex'] as num?)?.toInt() ?? 0,
      subtitleTrackId: json['subtitleTrackId'] as String?,
    );
  }

  /// Selected JLPT levels. Multiple levels can be mixed in one quiz.
  final Set<JlptLevel> levels;
  final int questionCount;
  final Set<QuizQuestionType> types;

  /// Subtitle offset in milliseconds, using the same sign convention as the
  /// player/mining clip range: positive shifts subtitles (and clips) earlier.
  final int subtitleOffsetMs;

  /// Zero-based ordinal of the audio stream used for clips and preview.
  final int audioTrackIndex;

  /// Selected subtitle track; null falls back to the primary track.
  final String? subtitleTrackId;

  Map<String, dynamic> toJson() => {
    'levels': [
      for (final level in JlptLevel.values)
        if (levels.contains(level)) level.name,
    ],
    'questionCount': questionCount,
    'types': [
      for (final type in QuizQuestionType.values)
        if (types.contains(type)) type.name,
    ],
    'subtitleOffsetMs': subtitleOffsetMs,
    'audioTrackIndex': audioTrackIndex,
    'subtitleTrackId': subtitleTrackId,
  };

  QuizConfig copyWith({
    Set<JlptLevel>? levels,
    int? questionCount,
    Set<QuizQuestionType>? types,
    int? subtitleOffsetMs,
    int? audioTrackIndex,
    String? subtitleTrackId,
  }) {
    return QuizConfig(
      levels: levels ?? this.levels,
      questionCount: questionCount ?? this.questionCount,
      types: types ?? this.types,
      subtitleOffsetMs: subtitleOffsetMs ?? this.subtitleOffsetMs,
      audioTrackIndex: audioTrackIndex ?? this.audioTrackIndex,
      subtitleTrackId: subtitleTrackId ?? this.subtitleTrackId,
    );
  }
}

class QuizQuestion {
  const QuizQuestion({
    required this.id,
    required this.index,
    required this.type,
    required this.clipPath,
    required this.startMs,
    required this.endMs,
    required this.sourceText,
    required this.correctAnswer,
    this.displayText,
    this.targetWord,
    this.targetReading,
    this.targetKanji,
    this.choices = const [],
    this.correctIndex,
    this.correctBool,
    this.sourceTranslation,
    this.explanation,
    this.acceptedKeywords = const [],
    this.focusStartMs,
    this.focusEndMs,
    this.focusIsLineLevel = false,
  });

  factory QuizQuestion.fromJson(Map<String, dynamic> json) {
    return QuizQuestion(
      id: '${json['id'] ?? ''}',
      index: (json['index'] as num?)?.toInt() ?? 0,
      type: QuizQuestionType.fromName(json['type'] as String?),
      clipPath: '${json['clipPath'] ?? ''}',
      startMs: (json['startMs'] as num?)?.toInt() ?? 0,
      endMs: (json['endMs'] as num?)?.toInt() ?? 0,
      sourceText: '${json['sourceText'] ?? ''}',
      correctAnswer: '${json['correctAnswer'] ?? ''}',
      displayText: json['displayText'] as String?,
      targetWord: json['targetWord'] as String?,
      targetReading: json['targetReading'] as String?,
      targetKanji: json['targetKanji'] as String?,
      choices: _stringList(json['choices']),
      correctIndex: (json['correctIndex'] as num?)?.toInt(),
      correctBool: json['correctBool'] as bool?,
      sourceTranslation: json['sourceTranslation'] as String?,
      explanation: json['explanation'] as String?,
      acceptedKeywords: _stringList(json['acceptedKeywords']),
      focusStartMs: (json['focusStartMs'] as num?)?.toInt(),
      focusEndMs: (json['focusEndMs'] as num?)?.toInt(),
      // Quizzes saved before word-level timing only stored the whole subtitle
      // line. They are refined using the target word in the UI.
      focusIsLineLevel: json['focusIsLineLevel'] as bool? ?? true,
    );
  }

  final String id;
  final int index;
  final QuizQuestionType type;

  /// Absolute path to the extracted clip for this question.
  final String clipPath;

  /// Original subtitle timing of the clip (without ffmpeg padding).
  final int startMs;
  final int endMs;

  /// Combined Japanese subtitle text of the clip.
  final String sourceText;

  /// Reference answer. For choice questions it equals the correct choice;
  /// for true/false it is `true` or `false`; for free responses it is the
  /// model answer.
  final String correctAnswer;

  /// Optional extra text shown as part of the prompt (cloze / true-false).
  final String? displayText;

  final String? targetWord;
  final String? targetReading;
  final String? targetKanji;
  final List<String> choices;
  final int? correctIndex;
  final bool? correctBool;
  final String? sourceTranslation;
  final String? explanation;
  final List<String> acceptedKeywords;

  /// Optional source-video range of the specific subtitle line containing the
  /// target word. Used for two-step listening playback (whole clip, then focus).
  final int? focusStartMs;
  final int? focusEndMs;

  /// Whether [focusStartMs]/[focusEndMs] span the whole subtitle line rather
  /// than the target word itself (older saved quizzes).
  final bool focusIsLineLevel;

  bool get hasFocusSegment {
    final start = focusStartMs;
    final end = focusEndMs;
    return start != null && end != null && end > start;
  }

  String get correctChoice {
    final index = correctIndex;
    if (index == null || index < 0 || index >= choices.length) {
      return correctAnswer;
    }
    return choices[index];
  }

  QuizQuestion copyWith({
    String? clipPath,
    int? index,
    String? sourceTranslation,
    String? correctAnswer,
    String? explanation,
    List<String>? acceptedKeywords,
  }) {
    return QuizQuestion(
      id: id,
      index: index ?? this.index,
      type: type,
      clipPath: clipPath ?? this.clipPath,
      startMs: startMs,
      endMs: endMs,
      sourceText: sourceText,
      correctAnswer: correctAnswer ?? this.correctAnswer,
      displayText: displayText,
      targetWord: targetWord,
      targetReading: targetReading,
      targetKanji: targetKanji,
      choices: choices,
      correctIndex: correctIndex,
      correctBool: correctBool,
      sourceTranslation: sourceTranslation ?? this.sourceTranslation,
      explanation: explanation ?? this.explanation,
      acceptedKeywords: acceptedKeywords ?? this.acceptedKeywords,
      focusStartMs: focusStartMs,
      focusEndMs: focusEndMs,
      focusIsLineLevel: focusIsLineLevel,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'index': index,
    'type': type.name,
    'clipPath': clipPath,
    'startMs': startMs,
    'endMs': endMs,
    'sourceText': sourceText,
    'correctAnswer': correctAnswer,
    'displayText': displayText,
    'targetWord': targetWord,
    'targetReading': targetReading,
    'targetKanji': targetKanji,
    'choices': choices,
    'correctIndex': correctIndex,
    'correctBool': correctBool,
    'sourceTranslation': sourceTranslation,
    'explanation': explanation,
    'acceptedKeywords': acceptedKeywords,
    'focusStartMs': focusStartMs,
    'focusEndMs': focusEndMs,
    'focusIsLineLevel': focusIsLineLevel,
  };

  static List<String> _stringList(Object? raw) {
    if (raw is! List) {
      return const [];
    }
    return raw.map((item) => '$item').toList(growable: false);
  }
}

class Quiz {
  const Quiz({
    required this.id,
    required this.showId,
    required this.episodeId,
    required this.createdAt,
    required this.config,
    required this.questions,
    this.sourceTrackId,
  });

  final String id;
  final String showId;
  final String episodeId;
  final DateTime createdAt;
  final QuizConfig config;
  final List<QuizQuestion> questions;
  final String? sourceTrackId;

  bool get isEmpty => questions.isEmpty;

  Quiz copyWith({
    String? id,
    List<QuizQuestion>? questions,
    DateTime? createdAt,
  }) {
    return Quiz(
      id: id ?? this.id,
      showId: showId,
      episodeId: episodeId,
      createdAt: createdAt ?? this.createdAt,
      config: config,
      questions: questions ?? this.questions,
      sourceTrackId: sourceTrackId,
    );
  }
}

class QuizAnswer {
  const QuizAnswer({
    required this.questionId,
    required this.response,
    required this.correct,
    this.selfGraded = false,
  });

  factory QuizAnswer.fromJson(Map<String, dynamic> json) {
    return QuizAnswer(
      questionId: '${json['questionId'] ?? ''}',
      response: '${json['response'] ?? ''}',
      correct: json['correct'] == true,
      selfGraded: json['selfGraded'] == true,
    );
  }

  final String questionId;
  final String response;
  final bool correct;
  final bool selfGraded;

  Map<String, dynamic> toJson() => {
    'questionId': questionId,
    'response': response,
    'correct': correct,
    'selfGraded': selfGraded,
  };
}

class QuizAttempt {
  const QuizAttempt({
    required this.id,
    required this.quizId,
    required this.startedAt,
    required this.completedAt,
    required this.answers,
    this.elapsedMs = 0,
  });

  final String id;
  final String quizId;
  final DateTime startedAt;
  final DateTime completedAt;
  final List<QuizAnswer> answers;
  final int elapsedMs;

  int get total => answers.length;
  int get score => answers.where((answer) => answer.correct).length;
  int get percent => total == 0 ? 0 : (score / total * 100).round();
}

class QuizHistoryEntry {
  const QuizHistoryEntry({required this.quiz, required this.attempts});

  final Quiz quiz;
  final List<QuizAttempt> attempts;

  QuizAttempt? get latestAttempt => attempts.isEmpty ? null : attempts.first;

  int? get bestPercent {
    if (attempts.isEmpty) {
      return null;
    }
    return attempts
        .map((attempt) => attempt.percent)
        .reduce((a, b) => a > b ? a : b);
  }
}

class QuizKanji {
  const QuizKanji({
    required this.character,
    required this.meanings,
    this.onyomi = const [],
    this.kunyomi = const [],
  });

  final String character;
  final List<String> meanings;
  final List<String> onyomi;
  final List<String> kunyomi;

  bool get hasMeaning => meanings.any((meaning) => meaning.trim().isNotEmpty);
}

enum QuizGenerationStage { preparing, analyzing, translating, clips, saving }

class QuizProgress {
  const QuizProgress({
    required this.stage,
    this.current = 0,
    this.total = 0,
    this.clipFraction = 0,
  });

  final QuizGenerationStage stage;
  final int current;
  final int total;

  /// Progress inside the current clip extraction, from 0 to 1.
  final double clipFraction;

  double? get overall {
    if (stage != QuizGenerationStage.clips || total <= 0) {
      return null;
    }
    final completed = (current - 1).clamp(0, total);
    return ((completed + clipFraction.clamp(0, 1)) / total).clamp(0, 1);
  }
}

enum QuizErrorCode {
  invalidConfig,
  episodeNotFound,
  missingVideo,
  noSubtitles,
  noDictionary,
  noMatchingWords,
  noQuestions,
  clipFailed,
  unknown,
}

class QuizException implements Exception {
  const QuizException(this.code, [this.message]);

  final QuizErrorCode code;
  final String? message;

  @override
  String toString() => message ?? code.name;
}
