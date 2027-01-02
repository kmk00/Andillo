// Public named constructor parameters keep the documented API ergonomic.
// ignore_for_file: prefer_initializing_formals
import 'dart:io';
import 'dart:ui';

import 'package:andillo/app/locale_provider.dart';
import 'package:andillo/core/dictionary/dictionary_service.dart';
import 'package:andillo/core/media/clip_generator.dart';
import 'package:andillo/core/media/ffmpeg_locator.dart';
import 'package:andillo/core/media/ffmpeg_runner.dart';
import 'package:andillo/core/media/media_probe.dart';
import 'package:andillo/core/settings/settings_repository.dart';
import 'package:andillo/core/subtitles/models.dart';
import 'package:andillo/features/ai/data/ai_client.dart';
import 'package:andillo/features/ai/data/ai_profile_repository.dart';
import 'package:andillo/features/jlpt/data/jlpt_repository.dart';
import 'package:andillo/features/jlpt/data/jlpt_vocabulary.dart';
import 'package:andillo/features/library/data/library_repository.dart';
import 'package:andillo/features/library/domain/library_models.dart';
import 'package:andillo/features/quiz/data/quiz_clip_service.dart';
import 'package:andillo/features/quiz/data/quiz_generator.dart';
import 'package:andillo/features/quiz/data/quiz_repository.dart';
import 'package:andillo/features/quiz/data/quiz_translation_service.dart';
import 'package:andillo/features/quiz/domain/quiz_models.dart';
import 'package:andillo/features/quiz/domain/quiz_scoring.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

abstract interface class QuizService {
  Future<Quiz> generateQuiz(
    QuizConfig config, {
    String? episodeId,
    void Function(QuizProgress progress)? onProgress,
  });

  Future<List<QuizHistoryEntry>> history(String episodeId);

  Future<QuizAttempt> saveAttempt({
    required Quiz quiz,
    required List<QuizAnswer> answers,
    required DateTime startedAt,
    DateTime? completedAt,
    int elapsedMs = 0,
  });

  Future<void> deleteQuiz(Quiz quiz);
}

class DefaultQuizService implements QuizService {
  DefaultQuizService({
    required LibraryRepository library,
    required QuizRepository repository,
    required QuizGenerator generator,
    required QuizClipService clips,
    QuizLineTranslator? translator,
    String translationLocale = 'en',
    Uuid? uuid,
    DateTime Function()? clock,
  }) : _library = library,
       _repository = repository,
       _generator = generator,
       _clips = clips,
       _translator = translator,
       _translationLocale = translationLocale,
       _uuid = uuid ?? const Uuid(),
       _clock = clock ?? DateTime.now;

  final LibraryRepository _library;
  final QuizRepository _repository;
  final QuizGenerator _generator;
  final QuizClipService _clips;
  final QuizLineTranslator? _translator;
  final String _translationLocale;
  final Uuid _uuid;
  final DateTime Function() _clock;

  @override
  Future<Quiz> generateQuiz(
    QuizConfig config, {
    String? episodeId,
    void Function(QuizProgress progress)? onProgress,
  }) async {
    try {
      onProgress?.call(
        const QuizProgress(stage: QuizGenerationStage.preparing),
      );
      final resolvedEpisodeId = episodeId ?? await _singleEpisodeId();
      if (resolvedEpisodeId == null || resolvedEpisodeId.trim().isEmpty) {
        throw const QuizException(QuizErrorCode.episodeNotFound);
      }
      final episode = await _library.getEpisode(resolvedEpisodeId);
      if (episode == null) {
        throw const QuizException(QuizErrorCode.episodeNotFound);
      }
      if (!File(episode.videoPath).existsSync()) {
        throw const QuizException(QuizErrorCode.missingVideo);
      }
      final tracks = await _library.getTracks(episode.id);
      SubtitleTrack? primary;
      final selectedTrackId = config.subtitleTrackId;
      if (selectedTrackId != null && selectedTrackId.isNotEmpty) {
        primary = tracks
            .where((track) => track.id == selectedTrackId)
            .firstOrNull;
      }
      primary ??= tracks.where((track) => track.isPrimary).firstOrNull;
      primary ??= tracks.firstOrNull;
      if (primary == null) {
        throw const QuizException(QuizErrorCode.noSubtitles);
      }
      final lines = await _library.ensureLines(primary);
      if (lines.isEmpty) {
        throw const QuizException(QuizErrorCode.noSubtitles);
      }
      final translationTrack = await _findTranslationTrack(
        episode.id,
        primary.id,
      );
      final translationLines = translationTrack == null
          ? const <SubtitleLine>[]
          : await _library.ensureLines(translationTrack);

      onProgress?.call(
        const QuizProgress(stage: QuizGenerationStage.analyzing),
      );
      final history = await _loadGenerationHistory(episode.id);
      final generated = await _generator.generate(
        config: config,
        source: QuizGenerationSource(
          episodeId: episode.id,
          lines: lines,
          translationLines: translationLines,
          durationMs: episode.duration?.inMilliseconds,
          subtitleOffsetMs: config.subtitleOffsetMs,
        ),
        history: history,
      );

      final quizId = _uuid.v4();
      final total = generated.length;
      final questions = <QuizQuestion>[];
      for (var index = 0; index < generated.length; index++) {
        final question = generated[index];
        onProgress?.call(
          QuizProgress(
            stage: QuizGenerationStage.clips,
            current: index + 1,
            total: total,
            clipFraction: 0,
          ),
        );
        final String clipPath;
        try {
          clipPath = await _clips.extract(
            quizId: quizId,
            questionId: question.id,
            sourcePath: episode.videoPath,
            startMs: question.startMs,
            endMs: question.endMs,
            audioTrack: config.audioTrackIndex,
            onProgress: (fraction) {
              onProgress?.call(
                QuizProgress(
                  stage: QuizGenerationStage.clips,
                  current: index + 1,
                  total: total,
                  clipFraction: fraction,
                ),
              );
            },
          );
        } on QuizException {
          await _clips.deleteClips(quizId);
          rethrow;
        } on Object catch (error) {
          await _clips.deleteClips(quizId);
          throw QuizException(QuizErrorCode.clipFailed, '$error');
        }
        questions.add(question.copyWith(clipPath: clipPath));
        onProgress?.call(
          QuizProgress(
            stage: QuizGenerationStage.clips,
            current: index + 1,
            total: total,
            clipFraction: 1,
          ),
        );
      }

      final translator = _translator;
      if (translator != null && questions.isNotEmpty) {
        onProgress?.call(
          QuizProgress(
            stage: QuizGenerationStage.translating,
            current: total,
            total: total,
          ),
        );
        final pending = <String, String>{};
        for (var index = 0; index < questions.length; index++) {
          final question = questions[index];
          final existing = question.sourceTranslation?.trim();
          if (existing != null && existing.isNotEmpty) {
            continue;
          }
          final source = question.sourceText.trim();
          if (source.isEmpty) {
            continue;
          }
          pending['$index'] = source;
        }
        if (pending.isNotEmpty) {
          final translations = await translator.translateLines(
            lines: pending,
            locale: _translationLocale,
          );
          for (var index = 0; index < questions.length; index++) {
            final translation = translations['$index']?.trim();
            if (translation == null || translation.isEmpty) {
              continue;
            }
            questions[index] = _withTranslation(questions[index], translation);
          }
        }
      }

      final quiz = Quiz(
        id: quizId,
        showId: episode.showId,
        episodeId: episode.id,
        createdAt: _clock(),
        config: config,
        questions: List.unmodifiable(questions),
        sourceTrackId: primary.id,
      );
      onProgress?.call(
        QuizProgress(
          stage: QuizGenerationStage.saving,
          current: total,
          total: total,
        ),
      );
      try {
        await _repository.saveQuiz(quiz);
      } on Object {
        await _clips.deleteClips(quizId);
        rethrow;
      }
      return quiz;
    } on QuizException {
      rethrow;
    } on Object catch (error) {
      throw QuizException(QuizErrorCode.unknown, '$error');
    }
  }

  @override
  Future<List<QuizHistoryEntry>> history(String episodeId) {
    return _repository.listForEpisode(episodeId);
  }

  @override
  Future<QuizAttempt> saveAttempt({
    required Quiz quiz,
    required List<QuizAnswer> answers,
    required DateTime startedAt,
    DateTime? completedAt,
    int elapsedMs = 0,
  }) {
    return _repository.saveAttempt(
      quizId: quiz.id,
      answers: answers,
      startedAt: startedAt,
      completedAt: completedAt,
      elapsedMs: elapsedMs,
    );
  }

  @override
  Future<void> deleteQuiz(Quiz quiz) async {
    await _repository.deleteQuiz(quiz.id);
    await _clips.deleteClips(quiz.id);
  }

  Future<QuizGenerationHistory> _loadGenerationHistory(String episodeId) async {
    final entries = await _repository.listForEpisode(episodeId);
    final asked = <String>{};
    final previous = <QuizQuestion>[];
    final problematic = <QuizQuestion>[];
    for (final entry in entries) {
      final wrongQuestionIds = <String>{};
      for (final attempt in entry.attempts) {
        for (final answer in attempt.answers) {
          if (!answer.correct) {
            wrongQuestionIds.add(answer.questionId);
          }
        }
      }
      for (final question in entry.quiz.questions) {
        previous.add(question);
        final fingerprint = quizQuestionFingerprint(question);
        if (fingerprint.isNotEmpty) {
          asked.add(fingerprint);
        }
        if (wrongQuestionIds.contains(question.id)) {
          problematic.add(question);
        }
      }
    }
    return QuizGenerationHistory(
      askedFingerprints: asked,
      problematicQuestions: problematic,
      previousQuestions: previous,
    );
  }

  QuizQuestion _withTranslation(QuizQuestion question, String translation) {
    if (!question.type.isFreeResponse) {
      return question.copyWith(sourceTranslation: translation);
    }
    final keywords = extractQuizKeywords(translation);
    return question.copyWith(
      sourceTranslation: translation,
      correctAnswer: translation,
      acceptedKeywords: keywords,
      explanation: keywords.isEmpty
          ? ''
          : 'Key words: ${keywords.take(6).join(', ')}',
    );
  }

  Future<SubtitleTrack?> _findTranslationTrack(
    String episodeId,
    String primaryTrackId,
  ) async {
    final tracks = await _library.getTracks(episodeId);
    final others = [
      for (final track in tracks)
        if (track.id != primaryTrackId) track,
    ];
    for (final track in others) {
      final language = track.language.trim().toLowerCase();
      final isJapanese =
          language == 'ja' ||
          language == 'jp' ||
          language == 'jpn' ||
          language == 'japanese' ||
          language.startsWith('ja-') ||
          language.startsWith('ja_');
      if (!isJapanese) {
        return track;
      }
    }
    return null;
  }

  /// Compatibility fallback for callers that do not pass an episode id.
  /// Only unambiguous libraries can be resolved this way: a single episode in
  /// total, or a single episode that has both a video and a subtitle track.
  Future<String?> _singleEpisodeId() async {
    final shows = await _library.getShows();
    final all = <Episode>[];
    for (final show in shows) {
      all.addAll(await _library.getEpisodes(show.id));
    }
    if (all.length == 1) {
      return all.first.id;
    }
    final eligible = <String>[];
    for (final episode in all) {
      if (!File(episode.videoPath).existsSync()) {
        continue;
      }
      final primary = await _library.getPrimaryTrack(episode.id);
      if (primary != null) {
        eligible.add(episode.id);
      }
    }
    return eligible.length == 1 ? eligible.first : null;
  }
}

final Provider<QuizClipService> quizClipServiceProvider =
    Provider<QuizClipService>((ref) {
      final databasePath = ref.watch(databaseFilePathProvider);
      if (databasePath == null) {
        throw StateError('Quiz clips require a file-backed database');
      }
      final locator = FfmpegLocator();
      final generator = ClipGenerator(
        runner: FfmpegRunner(locator),
        probe: MediaProbe(locator),
        workDirectory: Directory(
          p.join(p.dirname(databasePath), 'quizzes', '.tmp'),
        ),
      );
      return FfmpegQuizClipService(
        Directory(p.join(p.dirname(databasePath), 'quizzes')),
        generator: generator,
      );
    });

final Provider<QuizLineTranslator> quizLineTranslatorProvider =
    Provider<QuizLineTranslator>(
      (ref) => AiQuizLineTranslator(
        profiles: ref.watch(aiProfileRepositoryProvider),
        client: ref.watch(aiClientProvider),
      ),
    );

final FutureProvider<QuizService> quizServiceProvider =
    FutureProvider<QuizService>((ref) async {
      final dictionary = await ref.watch(dictionaryServiceProvider.future);
      final vocabulary = await ref.watch(jlptVocabularyProvider.future);
      final repository = ref.watch(quizRepositoryProvider);
      final generator = QuizGenerator(
        annotate: dictionary.annotate,
        hasDictionary: dictionary.hasEnabledSources,
        vocabulary: vocabulary,
        jlptRepository: ref.watch(jlptRepositoryProvider),
        repository: repository,
        deinflector: dictionary.deinflector,
      );
      final locale =
          ref.watch(localeProvider)?.languageCode ??
          PlatformDispatcher.instance.locale.languageCode;
      return DefaultQuizService(
        library: ref.watch(libraryRepositoryProvider),
        repository: repository,
        generator: generator,
        clips: ref.watch(quizClipServiceProvider),
        translator: ref.watch(quizLineTranslatorProvider),
        translationLocale: locale,
      );
    });
