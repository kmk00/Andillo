// Public named constructor parameters keep the documented API ergonomic.
// ignore_for_file: prefer_initializing_formals
import 'dart:math';

import 'package:andillo/core/dictionary/deinflector.dart';
import 'package:andillo/core/dictionary/models.dart';
import 'package:andillo/core/subtitles/models.dart';
import 'package:andillo/features/jlpt/data/jlpt_repository.dart';
import 'package:andillo/features/jlpt/data/jlpt_vocabulary.dart';
import 'package:andillo/features/jlpt/domain/jlpt_models.dart';
import 'package:andillo/features/quiz/data/quiz_repository.dart';
import 'package:andillo/features/quiz/domain/quiz_models.dart';
import 'package:andillo/features/quiz/domain/quiz_scoring.dart';
import 'package:uuid/uuid.dart';

typedef QuizLineAnnotator = Future<AnnotatedLine> Function(String text);

class QuizGenerationSource {
  const QuizGenerationSource({
    required this.episodeId,
    required this.lines,
    this.translationLines = const <SubtitleLine>[],
    this.durationMs,
    this.subtitleOffsetMs = 0,
  });

  final String episodeId;
  final List<SubtitleLine> lines;
  final List<SubtitleLine> translationLines;
  final int? durationMs;
  final int subtitleOffsetMs;
}

class QuizGenerator {
  QuizGenerator({
    required QuizLineAnnotator annotate,
    required bool hasDictionary,
    required JlptVocabulary vocabulary,
    required JlptRepository jlptRepository,
    required QuizRepository repository,
    Deinflector? deinflector,
    Random? random,
    Uuid? uuid,
  }) : _annotate = annotate,
       _hasDictionary = hasDictionary,
       _vocabulary = vocabulary,
       _jlptRepository = jlptRepository,
       _repository = repository,
       _deinflector = deinflector,
       _random = random ?? Random(),
       _uuid = uuid ?? const Uuid();

  final QuizLineAnnotator _annotate;
  final bool _hasDictionary;
  final JlptVocabulary _vocabulary;
  final JlptRepository _jlptRepository;
  final QuizRepository _repository;
  final Deinflector? _deinflector;
  final Random _random;
  final Uuid _uuid;

  Future<List<QuizQuestion>> generate({
    required QuizConfig config,
    required QuizGenerationSource source,
    QuizGenerationHistory history = const QuizGenerationHistory(),
  }) async {
    if (config.levels.isEmpty ||
        config.types.isEmpty ||
        config.questionCount <= 0) {
      throw const QuizException(QuizErrorCode.invalidConfig);
    }
    if (!_hasDictionary) {
      throw const QuizException(QuizErrorCode.noDictionary);
    }

    final selectedLevels = config.levels;
    final allLevelsSelected = JlptLevel.values.every(selectedLevels.contains);
    final maxDifficulty = selectedLevels
        .map((level) => level.difficulty)
        .reduce(max);

    final lines = <SubtitleLine>[];
    for (final line in source.lines) {
      if (line.isSign) {
        continue;
      }
      final cleaned = _stripSpeakerLabels(line.text).trim();
      if (cleaned.isEmpty ||
          !_containsJapanese(cleaned) ||
          _isMeaninglessUtterance(cleaned)) {
        continue;
      }
      lines.add(
        SubtitleLine(
          index: line.index,
          startMs: line.startMs,
          endMs: line.endMs,
          text: cleaned,
          rawText: line.rawText,
          style: line.style,
          isSign: line.isSign,
        ),
      );
    }
    lines.sort((a, b) {
      final byStart = a.startMs.compareTo(b.startMs);
      return byStart != 0 ? byStart : a.index.compareTo(b.index);
    });
    if (lines.isEmpty) {
      throw const QuizException(QuizErrorCode.noMatchingWords);
    }

    final groups = _groupLines(lines);
    final translationLines = [...source.translationLines]
      ..sort((a, b) => a.startMs.compareTo(b.startMs));
    final clips = <_Clip>[];
    for (final group in groups) {
      final rawStart = group.first.startMs;
      final rawEnd = max(
        group.map((line) => max(line.endMs, line.startMs)).reduce(max),
        rawStart + 1,
      );
      final text = group
          .map((line) => line.text.trim())
          .where((line) => line.isNotEmpty)
          .join('\n');
      if (text.isEmpty) {
        continue;
      }
      final annotated = await _annotate(text);
      final parsed = _parseWords(
        annotated,
        selectedLevels: selectedLevels,
        allLevelsSelected: allLevelsSelected,
        maxDifficulty: maxDifficulty,
      );
      if (parsed.words.isEmpty) {
        continue;
      }
      final adjustedStart = rawStart - source.subtitleOffsetMs;
      final adjustedEnd = rawEnd - source.subtitleOffsetMs;
      if (adjustedEnd <= 0) {
        continue;
      }
      final timing = _clipTiming(adjustedStart, adjustedEnd, source.durationMs);
      clips.add(
        _Clip(
          order: clips.length,
          startMs: timing.start,
          endMs: timing.end,
          text: text,
          translation: _translationFor(translationLines, rawStart, rawEnd),
          words: parsed.words,
          lines: group,
          hasHarderWord: parsed.hasHarderWord,
          subtitleOffsetMs: source.subtitleOffsetMs,
        ),
      );
    }
    if (clips.isEmpty) {
      throw const QuizException(QuizErrorCode.noMatchingWords);
    }

    final run = _GenerationRun(
      config: config,
      clips: clips,
      jlptRepository: _jlptRepository,
      repository: _repository,
      deinflector: _deinflector,
      random: _random,
      uuid: _uuid,
      history: history,
    );
    final questions = await run.build();
    if (questions.isEmpty) {
      throw const QuizException(QuizErrorCode.noQuestions);
    }
    return questions;
  }

  static bool _containsJapanese(String text) {
    return RegExp(r'[\u3040-\u30ff\u3400-\u9fff]').hasMatch(text);
  }

  /// Removes fansub speaker/name labels and bracketed annotations such as
  /// `（四葉）`, `(Yotsuba)` or `【...】` so names and signs are never treated
  /// as spoken quiz vocabulary or kanji.
  static String _stripSpeakerLabels(String text) {
    var result = text;
    final labels = RegExp(r'[（(][^）)\n]{1,30}[）)]|[\[【][^\]】\n]{1,30}[\]】]');
    var previous = '';
    while (result != previous) {
      previous = result;
      result = result.replaceAll(labels, ' ');
    }
    return result.replaceAll(RegExp(r'[ \t]{2,}'), ' ').trim();
  }

  /// Rejects single-kana stutter fragments and interjection fragments such as
  /// the `ど` from `ど… どうも` or `あ` from `あ… あの時？`. Kanji words and
  /// normal kana words (ここ, これ, さん, どうも…) are still accepted.
  static bool _isTrivialWord(String expression, String surface) {
    bool isTrivial(String value) {
      final text = value.trim();
      if (text.isEmpty) {
        return true;
      }
      if (RegExp(r'[\u3400-\u9fffA-Za-z0-9]').hasMatch(text)) {
        return false;
      }
      final kanaOnly = RegExp(r'^[\u3040-\u30ffー]+$').hasMatch(text);
      if (!kanaOnly) {
        return false;
      }
      final base = text.replaceAll(RegExp('[っッーぁぃぅぇぉゃゅょゎァィゥェォャュョヮ]'), '');
      if (base.isEmpty) {
        return true;
      }
      final runes = base.runes.toList(growable: false);
      if (runes.length <= 1) {
        return true;
      }
      const fillers = <String>{
        'ああ',
        'いいえ',
        'うん',
        'ううん',
        'ええ',
        'えっと',
        'ええと',
        'おお',
        'あの',
        'その',
        'まあ',
        'ふん',
        'へえ',
        'ほお',
        'はあ',
        'うわ',
        'わあ',
        'きゃあ',
        'いや',
        'やだ',
      };
      return fillers.contains(base);
    }

    return isTrivial(expression) || isTrivial(surface);
  }

  static bool _isMeaninglessUtterance(String text) {
    final chars = <String>[];
    for (final rune in text.runes) {
      final char = String.fromCharCode(rune);
      if (RegExp(r'[\p{L}\p{N}]', unicode: true).hasMatch(char)) {
        chars.add(char);
      }
    }
    if (chars.isEmpty) {
      return true;
    }
    final content = chars.join();
    // Kanji or Latin words carry real lexical content.
    if (RegExp(r'[\u3400-\u9fffA-Za-z0-9]').hasMatch(content)) {
      return false;
    }
    final base = content.replaceAll(RegExp('[っッーぁぃぅぇぉゃゅょゎァィゥェォャュョヮ]'), '');
    if (base.isEmpty) {
      return true;
    }
    final runes = base.runes.toList(growable: false);
    final unique = runes.toSet();
    if (unique.length <= 1) {
      return true;
    }
    final repeated = RegExp(r'^(.{1,2})\1+$', unicode: true);
    if (repeated.hasMatch(base)) {
      return true;
    }
    const fillers = <String>{
      'うん',
      'ううん',
      'えっと',
      'ええと',
      'あの',
      'まあ',
      'ふん',
      'へえ',
      'ほお',
      'おお',
      'ああ',
      'はあ',
      'うわ',
      'わあ',
      'きゃあ',
      'いや',
      'やだ',
    };
    return fillers.contains(base);
  }

  static List<List<SubtitleLine>> _groupLines(List<SubtitleLine> lines) {
    final groups = <List<SubtitleLine>>[];
    for (final line in lines) {
      if (groups.isEmpty) {
        groups.add([line]);
        continue;
      }
      final current = groups.last;
      final last = current.last;
      final lastEnd = max(last.endMs, last.startMs);
      final lineEnd = max(line.endMs, line.startMs);
      final gap = line.startMs - lastEnd;
      final combinedSpan = max(lastEnd, lineEnd) - current.first.startMs;
      if (current.length < 3 && gap <= 700 && combinedSpan <= 8500) {
        current.add(line);
      } else {
        groups.add([line]);
      }
    }
    return groups;
  }

  static ({int start, int end}) _clipTiming(
    int rawStart,
    int rawEnd,
    int? durationMs,
  ) {
    // Generous lead-in catches lines whose subtitles start a little after the
    // first spoken word; the tail avoids cutting off sentence endings.
    var clipStart = max(0, rawStart - 900);
    var clipEnd = rawEnd + 450;
    if (clipEnd - clipStart < 1500) {
      clipEnd = clipStart + 1500;
    }
    if (clipEnd - clipStart > 12000) {
      clipEnd = clipStart + 12000;
    }
    if (durationMs != null && durationMs > 0) {
      if (clipEnd > durationMs) {
        clipEnd = durationMs;
      }
      if (clipStart >= clipEnd) {
        clipStart = max(0, clipEnd - 1500);
      }
      if (clipEnd <= clipStart) {
        clipEnd = clipStart + 1;
      }
    }
    return (start: clipStart, end: clipEnd);
  }

  static String? _translationFor(
    List<SubtitleLine> lines,
    int startMs,
    int endMs,
  ) {
    final parts = <String>[];
    for (final line in lines) {
      final text = line.text.trim();
      if (text.isEmpty) {
        continue;
      }
      final overlaps = line.startMs < endMs && line.endMs > startMs;
      final isPointInside =
          line.startMs == line.endMs &&
          line.startMs >= startMs &&
          line.startMs < endMs;
      if (overlaps || isPointInside) {
        parts.add(text);
      }
    }
    return parts.isEmpty ? null : parts.join(' ');
  }

  static String _boundedDefinition(String value) {
    final trimmed = value.trim();
    if (trimmed.length <= 140) {
      return trimmed;
    }
    return '${trimmed.substring(0, 139)}…';
  }

  ({List<_Word> words, bool hasHarderWord}) _parseWords(
    AnnotatedLine annotated, {
    required Set<JlptLevel> selectedLevels,
    required bool allLevelsSelected,
    required int maxDifficulty,
  }) {
    final byExpression = <String, _Word>{};
    final order = <String>[];
    var hasHarderWord = false;

    for (final token in annotated.tokens) {
      final match = token.match;
      if (match == null) {
        continue;
      }
      final entries = match.entries;
      var expression = match.matchedForm.trim();
      if (expression.isEmpty && entries.isNotEmpty) {
        expression = entries.first.expression.trim();
      }
      if (expression.isEmpty || _isTrivialWord(expression, token.text.trim())) {
        continue;
      }

      var reading = match.reading?.trim();
      if (reading == null || reading.isEmpty) {
        for (final entry in entries) {
          final entryReading = entry.reading?.trim();
          if (entryReading != null && entryReading.isNotEmpty) {
            reading = entryReading;
            break;
          }
        }
      }

      var definitionEntry = entries.isNotEmpty ? entries.first : null;
      var definition = '';
      for (final entry in entries) {
        final plain = glossaryDefinitionText(entry.definitions);
        if (plain.isNotEmpty) {
          definitionEntry = entry;
          definition = _boundedDefinition(
            plain.replaceAll(RegExp(r'\s*\n+\s*'), '; '),
          );
          break;
        }
      }
      final tags = <String>[
        if (definitionEntry != null) ...definitionEntry.tags,
        if (definitionEntry != null) ...definitionEntry.termTags,
      ];
      final posMask = DictionaryPos.maskForTags([
        if (definitionEntry != null) ...definitionEntry.rules,
        ...tags,
      ]);
      final level = _vocabulary.resolve(
        expression: expression,
        reading: reading,
        tags: tags,
      );
      if (level != null && level.difficulty > maxDifficulty) {
        hasHarderWord = true;
      }

      final surface = token.text.trim();
      final existing = byExpression[expression];
      if (existing != null) {
        if (surface.isNotEmpty && !existing.surfaces.contains(surface)) {
          byExpression[expression] = existing.withSurface(surface);
        }
        continue;
      }

      final isTarget = level != null
          ? selectedLevels.contains(level)
          : allLevelsSelected;
      if (!isTarget) {
        continue;
      }
      order.add(expression);
      byExpression[expression] = _Word(
        expression: expression,
        reading: reading,
        definition: definition,
        level: level,
        known: match.isKnown || token.isKnown,
        surfaces: [if (surface.isNotEmpty) surface],
        startOffset: token.start,
        endOffset: token.end,
        posMask: posMask,
      );
    }

    final words = <_Word>[];
    for (final expression in order) {
      final word = byExpression[expression];
      if (word != null) {
        words.add(word);
      }
    }
    return (words: words, hasHarderWord: hasHarderWord);
  }
}

class _Word {
  const _Word({
    required this.expression,
    required this.reading,
    required this.definition,
    required this.level,
    required this.known,
    required this.surfaces,
    this.startOffset,
    this.endOffset,
    this.posMask = 0,
  });

  final String expression;
  final String? reading;
  final String definition;
  final JlptLevel? level;
  final bool known;
  final List<String> surfaces;

  /// Character offsets of the first occurrence in the annotated clip text.
  final int? startOffset;
  final int? endOffset;

  /// Part-of-speech mask used to inflect distraction words into the same
  /// grammatical form as the word in the clip.
  final int posMask;

  _Word withSurface(String surface) {
    return _Word(
      expression: expression,
      reading: reading,
      definition: definition,
      level: level,
      known: known,
      surfaces: [...surfaces, surface],
      startOffset: startOffset,
      endOffset: endOffset,
      posMask: posMask,
    );
  }
}

class _Clip {
  const _Clip({
    required this.order,
    required this.startMs,
    required this.endMs,
    required this.text,
    required this.translation,
    required this.words,
    required this.lines,
    required this.hasHarderWord,
    required this.subtitleOffsetMs,
  });

  final int order;
  final int startMs;
  final int endMs;
  final String text;
  final String? translation;
  final List<_Word> words;
  final List<SubtitleLine> lines;

  /// Whether the sentence contains supporting words harder than the selected
  /// level. These clips are still usable when the selected-level target word
  /// is present, but easier clips are preferred first.
  final bool hasHarderWord;

  final int subtitleOffsetMs;
}

class _Candidate {
  const _Candidate({required this.clip, required this.word});

  final _Clip clip;
  final _Word word;
}

class _GenerationRun {
  _GenerationRun({
    required this.config,
    required this.clips,
    required this.jlptRepository,
    required this.repository,
    required this.deinflector,
    required this.random,
    required this.uuid,
    required this.history,
  });

  final QuizConfig config;
  final List<_Clip> clips;
  final JlptRepository jlptRepository;
  final QuizRepository repository;
  final Deinflector? deinflector;
  final Random random;
  final Uuid uuid;
  final QuizGenerationHistory history;

  late final List<_Word> _poolWords;
  Map<String, QuizKanji>? _kanjiPool;

  Future<List<QuizQuestion>> build() async {
    final termWords = await _loadTermWords();
    _poolWords = [for (final clip in clips) ...clip.words, ...termWords];
    final enabledTypes = [
      for (final type in QuizQuestionType.values)
        if (config.types.contains(type)) type,
    ];
    final candidates = <_Candidate>[
      for (final clip in clips)
        for (final word in clip.words) _Candidate(clip: clip, word: word),
    ];
    final unknownEasy = <_Candidate>[];
    final unknownHard = <_Candidate>[];
    final knownEasy = <_Candidate>[];
    final knownHard = <_Candidate>[];
    for (final candidate in candidates) {
      final harder = candidate.clip.hasHarderWord;
      if (candidate.word.known) {
        (harder ? knownHard : knownEasy).add(candidate);
      } else {
        (harder ? unknownHard : unknownEasy).add(candidate);
      }
    }
    for (final bucket in [unknownEasy, unknownHard, knownEasy, knownHard]) {
      bucket.shuffle(random);
    }
    final ordered = [
      ...unknownEasy,
      ...unknownHard,
      ...knownEasy,
      ...knownHard,
    ];

    final desired = min(config.questionCount, maxQuizQuestionCount);
    final asked = history.askedFingerprints;
    final fresh = <QuizQuestion>[];
    final freshFingerprints = <String>{};
    final usedExpressions = <String>{};
    final usedClips = <int>{};
    final usedTexts = <String>{};
    var typeIndex = 0;

    Future<bool> tryAddFresh(
      _Candidate candidate, {
      required bool skipUsedClip,
      required bool skipUsedText,
      required bool skipUsedExpression,
    }) async {
      if (fresh.length >= desired) {
        return false;
      }
      if (skipUsedClip && usedClips.contains(candidate.clip.order)) {
        return false;
      }
      final expressionKey = normalizeQuizText(candidate.word.expression);
      final textKey = normalizeQuizText(candidate.clip.text);
      if (expressionKey.isEmpty ||
          (skipUsedExpression && usedExpressions.contains(expressionKey)) ||
          (skipUsedText && usedTexts.contains(textKey))) {
        return false;
      }
      for (var offset = 0; offset < enabledTypes.length; offset++) {
        final type = enabledTypes[(typeIndex + offset) % enabledTypes.length];
        final question = await _buildQuestion(type, candidate);
        if (question == null) {
          continue;
        }
        final fingerprint = quizQuestionFingerprint(question);
        if (fingerprint.isEmpty ||
            asked.contains(fingerprint) ||
            freshFingerprints.contains(fingerprint)) {
          continue;
        }
        fresh.add(question);
        freshFingerprints.add(fingerprint);
        usedExpressions.add(expressionKey);
        usedClips.add(candidate.clip.order);
        usedTexts.add(textKey);
        typeIndex = (typeIndex + offset + 1) % enabledTypes.length;
        return true;
      }
      return false;
    }

    // Pass 1: one question per clip, distinct target words and clip texts.
    // This preserves the original preference for clip variety.
    for (final candidate in ordered) {
      if (fresh.length >= desired) {
        break;
      }
      await tryAddFresh(
        candidate,
        skipUsedClip: true,
        skipUsedText: true,
        skipUsedExpression: true,
      );
    }

    // Large quizzes and follow-up quizzes for the same episode may revisit a
    // clip with another word or question type when unique clips are exhausted.
    final allowClipReuse =
        desired > 20 ||
        history.askedFingerprints.isNotEmpty ||
        history.problematicQuestions.isNotEmpty ||
        history.previousQuestions.isNotEmpty;
    if (allowClipReuse) {
      // Pass 2: reuse clips with other not-yet-tested target words.
      for (final candidate in ordered) {
        if (fresh.length >= desired) {
          break;
        }
        await tryAddFresh(
          candidate,
          skipUsedClip: false,
          skipUsedText: false,
          skipUsedExpression: true,
        );
      }

      // Pass 3: reuse clips and words with other enabled question types. Repeat
      // until every type/word combination has been used so a short episode
      // still yields as many distinct questions as its material allows.
      for (var pass = 0; pass < 32 && fresh.length < desired; pass++) {
        var addedInPass = false;
        for (final candidate in ordered) {
          if (fresh.length >= desired) {
            break;
          }
          if (await tryAddFresh(
            candidate,
            skipUsedClip: false,
            skipUsedText: false,
            skipUsedExpression: false,
          )) {
            addedInPass = true;
          }
        }
        if (!addedInPass) {
          break;
        }
      }
    }

    // Previously missed questions are revisited deliberately (about 20% of
    // the quiz) while the remaining slots favour fresh material.
    final problemReview = _uniqueReusable(
      history.problematicQuestions,
      enabledTypes,
    );
    final problemFingerprints = {
      for (final question in problemReview) quizQuestionFingerprint(question),
    };
    final oldReview = _uniqueReusable([
      for (final question in history.previousQuestions)
        if (!problemFingerprints.contains(quizQuestionFingerprint(question)))
          question,
    ], enabledTypes);
    final reviewQuota = desired <= 1 || problemReview.isEmpty
        ? 0
        : min(problemReview.length, max(1, (desired * 0.2).round()));
    final freshCap = desired - reviewQuota;
    final selectedFingerprints = <String>{};
    final questions = <QuizQuestion>[];

    void addQuestion(QuizQuestion question) {
      if (questions.length >= desired) {
        return;
      }
      final fingerprint = quizQuestionFingerprint(question);
      if (fingerprint.isNotEmpty && !selectedFingerprints.add(fingerprint)) {
        return;
      }
      questions.add(question);
    }

    var freshIndex = 0;
    while (freshIndex < fresh.length && questions.length < freshCap) {
      addQuestion(fresh[freshIndex]);
      freshIndex++;
    }
    for (final question in problemReview) {
      if (questions.length >= desired) {
        break;
      }
      addQuestion(_cloneReused(question));
    }
    while (freshIndex < fresh.length && questions.length < desired) {
      addQuestion(fresh[freshIndex]);
      freshIndex++;
    }
    for (final question in oldReview) {
      if (questions.length >= desired) {
        break;
      }
      addQuestion(_cloneReused(question));
    }

    return [
      for (var index = 0; index < questions.length; index++)
        questions[index].copyWith(index: index),
    ];
  }

  List<QuizQuestion> _uniqueReusable(
    List<QuizQuestion> questions,
    List<QuizQuestionType> enabledTypes,
  ) {
    final result = <QuizQuestion>[];
    final seen = <String>{};
    for (final question in questions) {
      if (!enabledTypes.contains(question.type)) {
        continue;
      }
      final fingerprint = quizQuestionFingerprint(question);
      if (fingerprint.isEmpty || !seen.add(fingerprint)) {
        continue;
      }
      result.add(question);
    }
    return result;
  }

  QuizQuestion _cloneReused(QuizQuestion question) {
    return QuizQuestion(
      id: uuid.v4(),
      index: 0,
      type: question.type,
      clipPath: '',
      startMs: question.startMs,
      endMs: question.endMs,
      sourceText: question.sourceText,
      correctAnswer: question.correctAnswer,
      displayText: question.displayText,
      targetWord: question.targetWord,
      targetReading: question.targetReading,
      targetKanji: question.targetKanji,
      choices: question.choices,
      correctIndex: question.correctIndex,
      correctBool: question.correctBool,
      sourceTranslation: question.sourceTranslation,
      explanation: question.explanation,
      acceptedKeywords: question.acceptedKeywords,
      focusStartMs: question.focusStartMs,
      focusEndMs: question.focusEndMs,
      focusIsLineLevel: question.focusIsLineLevel,
    );
  }

  Future<List<_Word>> _loadTermWords() async {
    final words = <_Word>[];
    for (final level in JlptLevel.values) {
      if (!config.levels.contains(level)) {
        continue;
      }
      final terms = await jlptRepository.getRandomTermsAtLevel(
        level,
        random: random,
      );
      for (final term in terms) {
        final expression = term.expression.trim();
        if (expression.isEmpty) {
          continue;
        }
        words.add(
          _Word(
            expression: expression,
            reading: term.reading?.trim(),
            definition: _boundedDefinition(term.definition ?? ''),
            level: term.level ?? level,
            known: false,
            surfaces: const [],
            posMask: DictionaryPos.maskForTags(term.tags),
          ),
        );
      }
    }
    return words;
  }

  static String _boundedDefinition(String value) {
    final trimmed = value.trim();
    if (trimmed.length <= 140) {
      return trimmed;
    }
    return '${trimmed.substring(0, 139)}…';
  }

  Future<QuizQuestion?> _buildQuestion(
    QuizQuestionType type,
    _Candidate candidate,
  ) async {
    switch (type) {
      case QuizQuestionType.multipleChoice:
        return _multipleChoice(candidate);
      case QuizQuestionType.freeMeaning:
        return _freeResponse(candidate, QuizQuestionType.freeMeaning);
      case QuizQuestionType.translation:
        return _freeResponse(candidate, QuizQuestionType.translation);
      case QuizQuestionType.kanjiMeaning:
        return await _kanjiQuestion(candidate);
      case QuizQuestionType.listeningChoice:
        return _listeningChoice(candidate);
      case QuizQuestionType.readingChoice:
        return _readingChoice(candidate);
      case QuizQuestionType.clozeChoice:
        return _clozeChoice(candidate);
      case QuizQuestionType.trueFalse:
        return _trueFalse(candidate);
    }
  }

  QuizQuestion? _multipleChoice(_Candidate candidate) {
    final word = candidate.word;
    final correct = word.definition.trim();
    if (correct.isEmpty) {
      return null;
    }
    final data = _choiceData(
      correct,
      _poolWords.map((item) => item.definition),
    );
    if (data == null) {
      return null;
    }
    return _question(
      clip: candidate.clip,
      type: QuizQuestionType.multipleChoice,
      correctAnswer: correct,
      targetWord: word.expression,
      targetReading: word.reading,
      choices: data.choices,
      correctIndex: data.index,
      explanation: _wordExplanation(word),
    );
  }

  QuizQuestion? _freeResponse(_Candidate candidate, QuizQuestionType type) {
    final clip = candidate.clip;
    final translation = clip.translation?.trim();
    final hasTranslation = translation != null && translation.isNotEmpty;
    final gloss = buildQuizGlossReference([
      for (final word in clip.words)
        (expression: word.expression, definition: word.definition),
    ]);
    final reference = hasTranslation ? translation : gloss;
    if (reference.isEmpty) {
      return null;
    }
    final fallbackGloss = gloss.isNotEmpty
        ? gloss
        : [
            for (final word in clip.words)
              if (word.definition.trim().isNotEmpty) word.definition.trim(),
          ].join(' ');
    final keywords = hasTranslation
        ? extractQuizKeywords(translation)
        : extractQuizKeywords(fallbackGloss);
    return _question(
      clip: clip,
      type: type,
      correctAnswer: reference,
      acceptedKeywords: keywords,
      explanation: keywords.isEmpty
          ? null
          : 'Key words: ${keywords.take(6).join(', ')}',
    );
  }

  Future<QuizQuestion?> _kanjiQuestion(_Candidate candidate) async {
    final pool = await _ensureKanjiPool();
    if (pool.isEmpty) {
      return null;
    }
    final word = candidate.word;
    final clip = candidate.clip;
    final characters = <String>[
      ..._kanjiChars(word.expression),
      ..._kanjiChars(clip.text),
    ];
    String? chosenCharacter;
    QuizKanji? chosen;
    final seen = <String>{};
    for (final character in characters) {
      if (!seen.add(character)) {
        continue;
      }
      final kanji = pool[character];
      if (kanji == null || !kanji.hasMeaning) {
        continue;
      }
      if (_primaryMeaning(kanji).isEmpty) {
        continue;
      }
      chosenCharacter = character;
      chosen = kanji;
      break;
    }
    if (chosen == null || chosenCharacter == null) {
      return null;
    }
    final correct = _primaryMeaning(chosen);
    final others = _distinct(
      [
        for (final kanji in pool.values)
          if (kanji.character != chosenCharacter) _primaryMeaning(kanji),
      ],
      exclude: correct,
      count: 3,
    );
    if (others.length < 3) {
      return null;
    }
    final choices = <String>[correct, ...others]..shuffle(random);
    final readings = <String>[...chosen.onyomi, ...chosen.kunyomi]
        .map((reading) => reading.trim())
        .where((reading) => reading.isNotEmpty)
        .toList();
    final meanings = chosen.meanings
        .map((meaning) => meaning.trim())
        .where((meaning) => meaning.isNotEmpty)
        .join(', ');
    final explanation =
        '${chosen.character}: $meanings'
        '${readings.isEmpty ? '' : ' (${readings.join('、')})'}';
    return _question(
      clip: clip,
      type: QuizQuestionType.kanjiMeaning,
      correctAnswer: correct,
      targetKanji: chosenCharacter,
      choices: choices,
      correctIndex: choices.indexOf(correct),
      explanation: explanation,
    );
  }

  QuizQuestion? _listeningChoice(_Candidate candidate) {
    final word = candidate.word;
    final correct = word.expression.trim();
    if (correct.isEmpty) {
      return null;
    }
    final data = _choiceData(
      correct,
      _poolWords.map((item) => item.expression),
    );
    if (data == null) {
      return null;
    }
    final focus = _focusTiming(candidate.clip, word);
    return _question(
      clip: candidate.clip,
      type: QuizQuestionType.listeningChoice,
      correctAnswer: correct,
      targetWord: correct,
      targetReading: word.reading,
      choices: data.choices,
      correctIndex: data.index,
      explanation: _wordExplanation(word),
      focusStartMs: focus?.startMs,
      focusEndMs: focus?.endMs,
      focusIsLineLevel: focus != null && !focus.wordLevel,
    );
  }

  static ({int startMs, int endMs, bool wordLevel})? _focusTiming(
    _Clip clip,
    _Word word,
  ) {
    final wordTiming = _wordTiming(clip, word);
    if (wordTiming != null) {
      return (
        startMs: wordTiming.startMs,
        endMs: wordTiming.endMs,
        wordLevel: true,
      );
    }
    final candidates = <String>{
      word.expression.trim(),
      for (final surface in word.surfaces) surface.trim(),
    }..removeWhere((value) => value.isEmpty);
    if (candidates.isEmpty) {
      return null;
    }
    for (final line in clip.lines) {
      if (candidates.any(line.text.contains)) {
        return (
          startMs: max(line.startMs - clip.subtitleOffsetMs, clip.startMs),
          endMs: min(line.endMs - clip.subtitleOffsetMs, clip.endMs),
          wordLevel: false,
        );
      }
    }
    return null;
  }

  /// Estimates when the target word is spoken inside its subtitle line, using
  /// its character position in that line. Subtitles only carry line timings,
  /// but proportional timing keeps the focus fragment on the word instead of
  /// replaying the whole line (and nearly the whole clip).
  static ({int startMs, int endMs})? _wordTiming(_Clip clip, _Word word) {
    final startOffset = word.startOffset;
    final endOffset = word.endOffset;
    if (startOffset == null || endOffset == null || endOffset <= startOffset) {
      return null;
    }
    var offset = 0;
    for (final line in clip.lines) {
      final text = line.text.trim();
      if (text.isEmpty) {
        continue;
      }
      final lineStart = offset;
      final lineEnd = offset + text.length;
      if (startOffset >= lineStart && startOffset < lineEnd) {
        final shiftedLineStart = line.startMs - clip.subtitleOffsetMs;
        final shiftedLineEnd = line.endMs - clip.subtitleOffsetMs;
        final span = max(0, shiftedLineEnd - shiftedLineStart);
        if (span <= 0) {
          return null;
        }
        final startFraction = ((startOffset - lineStart) / text.length).clamp(
          0.0,
          1.0,
        );
        final endFraction =
            ((min(endOffset, lineEnd) - lineStart) / text.length).clamp(
              0.0,
              1.0,
            );
        final wordStart = shiftedLineStart + (span * startFraction).round();
        final wordEnd = shiftedLineStart + (span * endFraction).round();
        if (wordEnd <= wordStart) {
          return null;
        }
        return (
          startMs: max(clip.startMs, min(clip.endMs, wordStart)),
          endMs: max(clip.startMs, min(clip.endMs, wordEnd)),
        );
      }
      offset = lineEnd + 1;
    }
    return null;
  }

  QuizQuestion? _readingChoice(_Candidate candidate) {
    final word = candidate.word;
    final expression = word.expression.trim();
    final reading = word.reading?.trim();
    if (reading == null || reading.isEmpty || reading == expression) {
      return null;
    }
    final data = _choiceData(
      reading,
      _poolWords.map((item) => item.reading ?? ''),
    );
    if (data == null) {
      return null;
    }
    return _question(
      clip: candidate.clip,
      type: QuizQuestionType.readingChoice,
      correctAnswer: reading,
      targetWord: expression,
      targetReading: reading,
      choices: data.choices,
      correctIndex: data.index,
      explanation: _wordExplanation(word),
    );
  }

  QuizQuestion? _clozeChoice(_Candidate candidate) {
    final word = candidate.word;
    final clip = candidate.clip;
    String? surface;
    for (final item in word.surfaces) {
      if (item.isNotEmpty && clip.text.contains(item)) {
        surface = item;
        break;
      }
    }
    if (surface == null) {
      final expression = word.expression.trim();
      if (expression.isNotEmpty && clip.text.contains(expression)) {
        surface = expression;
      }
    }
    if (surface == null) {
      return null;
    }
    final expression = word.expression.trim();
    if (expression.isEmpty) {
      return null;
    }
    final correct = surface.trim();
    if (correct.isEmpty) {
      return null;
    }
    final List<String> choices;
    final int correctIndex;
    if (correct == expression) {
      final data = _choiceData(
        correct,
        _poolWords.map((item) => item.expression),
      );
      if (data == null) {
        return null;
      }
      choices = data.choices;
      correctIndex = data.index;
    } else {
      final deinflector = this.deinflector;
      if (deinflector == null) {
        return null;
      }
      final path = deinflector.findDeinflectionPath(
        surface,
        expression,
        posMask: word.posMask,
      );
      if (path == null || path.isEmpty) {
        return null;
      }
      final seen = <String>{normalizeQuizText(correct)};
      final distractors = <String>[];
      final candidates = <_Word>[
        for (final item in _poolWords)
          if (item.posMask != 0 &&
              item.expression.trim().isNotEmpty &&
              item.expression.trim() != expression)
            item,
      ]..shuffle(random);
      for (final item in candidates) {
        final form = deinflector.inflectWithPath(
          path,
          targetDictionaryForm: item.expression.trim(),
          targetPosMask: item.posMask,
        );
        if (form == null) {
          continue;
        }
        final normalized = normalizeQuizText(form);
        if (normalized.isEmpty || !seen.add(normalized)) {
          continue;
        }
        if (clip.text.contains(form)) {
          continue;
        }
        distractors.add(form);
        if (distractors.length == 3) {
          break;
        }
      }
      if (distractors.length < 3) {
        return null;
      }
      final options = <String>[correct, ...distractors]..shuffle(random);
      choices = List.unmodifiable(options);
      correctIndex = options.indexOf(correct);
    }
    return _question(
      clip: clip,
      type: QuizQuestionType.clozeChoice,
      correctAnswer: correct,
      displayText: clip.text.replaceFirst(surface, '［…］'),
      targetWord: expression,
      targetReading: word.reading,
      choices: choices,
      correctIndex: correctIndex,
      explanation: _wordExplanation(word, surface: correct),
    );
  }

  QuizQuestion? _trueFalse(_Candidate candidate) {
    final clip = candidate.clip;
    final trueOptions = <({_Word word, String statement})>[];
    for (final word in clip.words) {
      final expression = word.expression.trim();
      String? statement;
      if (expression.isNotEmpty && clip.text.contains(expression)) {
        statement = expression;
      } else {
        for (final surface in word.surfaces) {
          if (surface.isNotEmpty && clip.text.contains(surface)) {
            statement = surface;
            break;
          }
        }
      }
      if (statement != null) {
        trueOptions.add((word: word, statement: statement));
      }
    }

    final clipExpressions = {
      for (final word in clip.words) normalizeQuizText(word.expression),
    };
    final falseOptions = <({_Word word, String statement})>[];
    final seenFalse = <String>{};
    for (final word in _poolWords) {
      final statement = word.expression.trim();
      if (statement.isEmpty || clip.text.contains(statement)) {
        continue;
      }
      final normalized = normalizeQuizText(statement);
      if (normalized.isEmpty ||
          clipExpressions.contains(normalized) ||
          !seenFalse.add(normalized)) {
        continue;
      }
      falseOptions.add((word: word, statement: statement));
    }
    if (trueOptions.isEmpty && falseOptions.isEmpty) {
      return null;
    }

    var chooseTrue = random.nextBool();
    if (chooseTrue && trueOptions.isEmpty) {
      chooseTrue = false;
    }
    if (!chooseTrue && falseOptions.isEmpty) {
      chooseTrue = true;
    }

    final String statement;
    final _Word word;
    if (chooseTrue) {
      final pick = trueOptions[random.nextInt(trueOptions.length)];
      statement = pick.statement;
      word = pick.word;
    } else {
      final pick = falseOptions[random.nextInt(falseOptions.length)];
      statement = pick.statement;
      word = pick.word;
    }
    final correctBool = clip.text.contains(statement);
    final definition = word.definition.trim();
    final translation = clip.translation?.trim();
    final parts = <String>[
      if (definition.isNotEmpty) '$statement — $definition' else statement,
      if (translation != null && translation.isNotEmpty)
        'Translation: $translation',
    ];
    return _question(
      clip: clip,
      type: QuizQuestionType.trueFalse,
      correctAnswer: correctBool ? 'true' : 'false',
      displayText: statement,
      correctBool: correctBool,
      explanation: parts.join('\n'),
    );
  }

  Future<Map<String, QuizKanji>> _ensureKanjiPool() async {
    final cached = _kanjiPool;
    if (cached != null) {
      return cached;
    }
    final characters = <String>{};
    for (final clip in clips) {
      characters.addAll(_kanjiChars(clip.text));
      for (final word in clip.words) {
        characters.addAll(_kanjiChars(word.expression));
      }
    }
    final found = await repository.getKanji(characters);
    final pool = <String, QuizKanji>{...found};
    bool hasEnoughMeanings() {
      final meanings = <String>{};
      for (final kanji in pool.values) {
        final meaning = normalizeQuizText(_primaryMeaning(kanji));
        if (meaning.isNotEmpty) {
          meanings.add(meaning);
        }
      }
      return meanings.length >= 4;
    }

    if (!hasEnoughMeanings()) {
      final randomKanji = await repository.randomKanji();
      for (final kanji in randomKanji) {
        final existing = pool[kanji.character];
        if (existing == null || (!existing.hasMeaning && kanji.hasMeaning)) {
          pool[kanji.character] = kanji;
        }
      }
    }
    _kanjiPool = pool;
    return pool;
  }

  static List<String> _kanjiChars(String text) {
    final result = <String>[];
    for (final rune in text.runes) {
      if (rune >= 0x3400 && rune <= 0x9FFF) {
        result.add(String.fromCharCode(rune));
      }
    }
    return result;
  }

  static String _primaryMeaning(QuizKanji kanji) {
    for (final meaning in kanji.meanings) {
      final trimmed = meaning.trim();
      if (trimmed.isNotEmpty) {
        return trimmed;
      }
    }
    return '';
  }

  static String _wordExplanation(_Word word, {String? surface}) {
    final expression = word.expression.trim();
    final reading = word.reading?.trim();
    final baseHead =
        reading != null && reading.isNotEmpty && reading != expression
        ? '$expression（$reading）'
        : expression;
    final form = surface?.trim();
    final head = form != null && form.isNotEmpty && form != expression
        ? '$form ← $baseHead'
        : baseHead;
    final definition = word.definition.trim();
    return definition.isEmpty ? head : '$head — $definition';
  }

  List<String> _distinct(
    Iterable<String> raw, {
    required String exclude,
    required int count,
  }) {
    final seen = <String>{};
    final excludeNormalized = normalizeQuizText(exclude);
    if (excludeNormalized.isNotEmpty) {
      seen.add(excludeNormalized);
    }
    final values = <String>[];
    for (final item in raw) {
      final trimmed = item.trim();
      if (trimmed.isEmpty) {
        continue;
      }
      final normalized = normalizeQuizText(trimmed);
      if (normalized.isEmpty || !seen.add(normalized)) {
        continue;
      }
      values.add(trimmed);
    }
    values.shuffle(random);
    return values.take(count).toList(growable: false);
  }

  ({List<String> choices, int index})? _choiceData(
    String correct,
    Iterable<String> distractors,
  ) {
    final others = _distinct(distractors, exclude: correct, count: 3);
    if (others.length < 3) {
      return null;
    }
    final choices = <String>[correct, ...others]..shuffle(random);
    return (choices: choices, index: choices.indexOf(correct));
  }

  QuizQuestion _question({
    required _Clip clip,
    required QuizQuestionType type,
    required String correctAnswer,
    String? displayText,
    String? targetWord,
    String? targetReading,
    String? targetKanji,
    List<String> choices = const [],
    int? correctIndex,
    bool? correctBool,
    String? explanation,
    List<String> acceptedKeywords = const [],
    int? focusStartMs,
    int? focusEndMs,
    bool focusIsLineLevel = false,
  }) {
    return QuizQuestion(
      id: uuid.v4(),
      index: 0,
      type: type,
      clipPath: '',
      startMs: clip.startMs,
      endMs: clip.endMs,
      sourceText: clip.text,
      correctAnswer: correctAnswer,
      displayText: displayText,
      targetWord: targetWord,
      targetReading: targetReading,
      targetKanji: targetKanji,
      choices: List.unmodifiable(choices),
      correctIndex: correctIndex,
      correctBool: correctBool,
      sourceTranslation: clip.translation,
      explanation: explanation,
      acceptedKeywords: List.unmodifiable(acceptedKeywords),
      focusStartMs: focusStartMs,
      focusEndMs: focusEndMs,
      focusIsLineLevel: focusIsLineLevel,
    );
  }
}
