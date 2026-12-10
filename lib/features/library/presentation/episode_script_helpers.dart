import 'package:andillo/core/dictionary/models.dart';
import 'package:andillo/core/subtitles/models.dart';
import 'package:andillo/features/library/domain/library_models.dart';
import 'package:andillo/features/mining/domain/mining_models.dart';

/// Which lines the script view shows.
enum EpisodeScriptFilter { all, unknown, notMined }

/// `mm:ss` for lines shorter than an hour, `h:mm:ss` otherwise.
String formatScriptTimestamp(int milliseconds) {
  final duration = Duration(milliseconds: milliseconds < 0 ? 0 : milliseconds);
  final hours = duration.inHours;
  final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
  final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
  return hours > 0 ? '$hours:$minutes:$seconds' : '$minutes:$seconds';
}

/// Short, human-readable episode label used as a mining source label.
String scriptEpisodeLabel(Episode episode) {
  final parts = <String>[
    if (episode.number != null) 'E${_numberLabel(episode.number!)}',
    if (episode.title != null && episode.title!.trim().isNotEmpty)
      episode.title!.trim(),
  ];
  return parts.isEmpty ? episode.id : parts.join(' · ');
}

String _numberLabel(double number) {
  return number == number.roundToDouble()
      ? '${number.toInt()}'.padLeft(2, '0')
      : number.toStringAsFixed(1);
}

/// Tokens with a dictionary match that the user has not marked as known yet.
List<AnnotatedToken> unknownScriptTokens(AnnotatedLine? line) {
  if (line == null) {
    return const [];
  }
  return [
    for (final token in line.tokens)
      if (token.match != null && !token.isKnown) token,
  ];
}

bool scriptLineHasUnknownWords(AnnotatedLine? line) {
  return unknownScriptTokens(line).isNotEmpty;
}

/// Whether any matched expression on the line already has a word note.
bool scriptLineHasNote(AnnotatedLine? line, Set<String> notedExpressions) {
  if (line == null || notedExpressions.isEmpty) {
    return false;
  }
  for (final token in line.tokens) {
    final match = token.match;
    if (match == null) {
      continue;
    }
    if (notedExpressions.contains(match.matchedForm)) {
      return true;
    }
    for (final entry in match.entries) {
      if (notedExpressions.contains(entry.expression)) {
        return true;
      }
    }
  }
  return false;
}

/// A line is "not mined" when it has unknown words that have no note yet.
bool scriptLineIsNotMined(AnnotatedLine? line, Set<String> notedExpressions) {
  for (final token in unknownScriptTokens(line)) {
    final match = token.match!;
    final hasNote =
        notedExpressions.contains(match.matchedForm) ||
        match.entries.any(
          (entry) => notedExpressions.contains(entry.expression),
        );
    if (!hasNote) {
      return true;
    }
  }
  return false;
}

/// Applies the compact filter bar to the timeline order.
List<SubtitleLine> filterScriptLines({
  required List<SubtitleLine> lines,
  required EpisodeScriptFilter filter,
  required Map<int, AnnotatedLine> annotations,
  required Set<String> notedExpressions,
}) {
  return switch (filter) {
    EpisodeScriptFilter.all => lines,
    EpisodeScriptFilter.unknown => [
      for (final line in lines)
        if (scriptLineHasUnknownWords(annotations[line.index])) line,
    ],
    EpisodeScriptFilter.notMined => [
      for (final line in lines)
        if (scriptLineIsNotMined(annotations[line.index], notedExpressions))
          line,
    ],
  };
}

/// Builds the mining draft for a word selected from a script line.
///
/// The whole line is stored as the sentence and the source timestamps match
/// the line, so audio and video clips can be generated later.
MiningDraft buildScriptMiningDraft({
  required Show show,
  required Episode episode,
  required SubtitleLine line,
  required DictionaryMatch match,
  int audioTrack = 0,
}) {
  return MiningDraft(
    expression: match.matchedForm,
    reading: match.reading,
    sentence: line.text,
    definitions: scriptMiningDefinitions(match),
    sourcePath: episode.videoPath,
    sourceTimestampMs: line.startMs,
    sentenceEndMs: line.endMs,
    sourceTitle: show.title,
    sourceEpisodeLabel: scriptEpisodeLabel(episode),
    audioTrack: audioTrack,
  );
}

List<MiningDefinition> scriptMiningDefinitions(DictionaryMatch match) {
  return [
    for (final entry in match.entries)
      MiningDefinition(
        source: entry.sourceName,
        expression: entry.expression,
        reading: entry.reading,
        definitions: [glossaryPlainText(entry.definitions)],
        glossaryJson: entry.glossaryJson,
        nodes: entry.definitions,
      ),
  ];
}
