import 'package:andillo/core/dictionary/dictionary_service.dart';
import 'package:andillo/core/dictionary/models.dart';
import 'package:andillo/core/subtitles/models.dart';
import 'package:andillo/features/jlpt/data/jlpt_repository.dart';
import 'package:andillo/features/jlpt/data/jlpt_vocabulary.dart';
import 'package:andillo/features/jlpt/domain/jlpt_models.dart';
import 'package:andillo/features/library/data/library_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final FutureProvider<JlptStatsService> jlptStatsServiceProvider =
    FutureProvider<JlptStatsService>((ref) async {
      final dictionary = await ref.watch(dictionaryServiceProvider.future);
      final vocabulary = await ref.watch(jlptVocabularyProvider.future);
      return JlptStatsService(
        ref.watch(libraryRepositoryProvider),
        ref.watch(jlptRepositoryProvider),
        dictionary.annotate,
        resolveLevel: (expression, reading, tags) => vocabulary.resolve(
          expression: expression,
          reading: reading,
          tags: tags,
        ),
      );
    });

class JlptNoSubtitlesException implements Exception {
  const JlptNoSubtitlesException([this.message]);

  final String? message;

  @override
  String toString() =>
      message ?? 'No primary Japanese subtitle track for this media.';
}

typedef JlptLineAnnotator = Future<AnnotatedLine> Function(String text);
typedef JlptLevelResolver = JlptLevel? Function(
  String expression,
  String? reading,
  Iterable<String> tags,
);
typedef JlptProgressCallback = void Function(int done, int total, String label);

class JlptStatsService {
  JlptStatsService(
    this._library,
    this._repository,
    this._annotate, {
    JlptLevelResolver? resolveLevel,
  }) : _resolveLevel =
           resolveLevel ??
           ((expression, reading, tags) => JlptLevel.fromTags(tags));

  final LibraryRepository _library;
  final JlptRepository _repository;
  final JlptLineAnnotator _annotate;
  final JlptLevelResolver _resolveLevel;

  Future<JlptScopeStats> analyzeEpisode(
    String episodeId, {
    bool refresh = false,
    JlptProgressCallback? onProgress,
  }) async {
    final existing = refresh
        ? null
        : await _repository.getEpisodeStats(episodeId);
    if (existing != null) {
      final words = await _repository.getEpisodeWords(episodeId);
      final stats = JlptStatsCalculator.compute(
        scopeType: JlptScopeType.episode,
        scopeId: episodeId,
        words: words,
        episodeCount: 1,
      );
      await _repository.saveEpisodeStats(stats: stats, words: words);
      return stats;
    }

    final track = await _library.getPrimaryTrack(episodeId);
    if (track == null) {
      throw const JlptNoSubtitlesException();
    }
    final lines = await _library.ensureLines(track);
    if (lines.isEmpty) {
      throw const JlptNoSubtitlesException();
    }
    final words = await _extractWords(lines, onProgress: onProgress);
    final stats = JlptStatsCalculator.compute(
      scopeType: JlptScopeType.episode,
      scopeId: episodeId,
      words: words,
      episodeCount: 1,
    );
    await _repository.saveEpisodeStats(
      stats: stats,
      words: words,
      trackId: track.id,
    );
    return stats;
  }

  Future<JlptScopeStats> analyzeShow(
    String showId, {
    bool refresh = false,
    JlptProgressCallback? onProgress,
  }) async {
    final episodes = await _library.getEpisodes(showId);
    if (episodes.isEmpty) {
      throw const JlptNoSubtitlesException();
    }

    var done = 0;
    var analyzed = 0;
    for (final episode in episodes) {
      try {
        await analyzeEpisode(
          episode.id,
          refresh: refresh,
          onProgress: (_, _, label) {
            onProgress?.call(done, episodes.length, label);
          },
        );
        analyzed++;
      } on JlptNoSubtitlesException {
        // Episodes without subtitles are simply not part of the statistics.
      }
      done++;
      onProgress?.call(
        done,
        episodes.length,
        episode.title ?? 'Episode ${episode.number ?? done}',
      );
    }
    if (analyzed == 0) {
      throw const JlptNoSubtitlesException();
    }

    final words = await _repository.getShowWords(showId);
    final stats = JlptStatsCalculator.compute(
      scopeType: JlptScopeType.show,
      scopeId: showId,
      words: words,
      episodeCount: analyzed,
    );
    await _repository.saveShowStats(stats);
    return stats;
  }

  Future<List<JlptWordStats>> loadWords({
    required JlptScopeType scopeType,
    required String scopeId,
    JlptLevel? level,
    bool? known,
  }) {
    return switch (scopeType) {
      JlptScopeType.episode => _repository.getEpisodeWords(
        scopeId,
        level: level,
        known: known,
      ),
      JlptScopeType.show => _repository.getShowWords(
        scopeId,
        level: level,
        known: known,
      ),
    };
  }

  Future<List<JlptWordStats>> _extractWords(
    List<SubtitleLine> lines, {
    JlptProgressCallback? onProgress,
  }) async {
    final known = await _repository.getKnownExpressions();
    final words = <String, _MutableWord>{};
    for (var index = 0; index < lines.length; index++) {
      final line = lines[index];
      final annotated = await _annotate(line.text);
      for (final token in annotated.tokens) {
        final match = token.match;
        if (match == null || match.entries.isEmpty) {
          continue;
        }
        final expression = match.matchedForm.trim();
        if (expression.isEmpty) {
          continue;
        }
        final tags = [
          for (final entry in match.entries) ...[
            ...entry.tags,
            ...entry.termTags,
          ],
        ];
        final reading = match.reading ?? match.entries.first.reading;
        final level = _resolveLevel(expression, reading, tags);
        final word = words.putIfAbsent(
          expression,
          () => _MutableWord(
            expression: expression,
            reading: reading,
            level: level,
            exampleSentence: line.text.contains(token.text) ? line.text : null,
            exampleSurface: line.text.contains(token.text) ? token.text : null,
          ),
        );
        final firstExample =
            word.exampleSentence == null && line.text.contains(token.text);
        word
          ..occurrences += 1
          ..exampleSentence = firstExample ? line.text : word.exampleSentence
          ..exampleSurface = firstExample ? token.text : word.exampleSurface;
      }
      onProgress?.call(index + 1, lines.length, line.text);
    }
    return [
      for (final word in words.values)
        JlptWordStats(
          expression: word.expression,
          reading: word.reading,
          level: word.level,
          occurrences: word.occurrences,
          known: known.contains(word.expression),
          exampleSentence: word.exampleSentence,
          exampleSurface: word.exampleSurface,
        ),
    ];
  }
}

class _MutableWord {
  _MutableWord({
    required this.expression,
    required this.reading,
    required this.level,
    required this.exampleSentence,
    required this.exampleSurface,
  });

  final String expression;
  final String? reading;
  final JlptLevel? level;
  String? exampleSentence;
  String? exampleSurface;
  int occurrences = 0;
}
