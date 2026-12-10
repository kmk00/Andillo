import 'dart:convert';

import 'package:andillo/core/dictionary/models.dart';

enum CardType {
  sentenceRecognition('sentence_recognition'),
  listening('listening'),
  wordRecognition('word_recognition'),
  cloze('cloze');

  CardType(this.value);

  final String value;

  static CardType fromValue(String value) {
    return CardType.values.firstWhere(
      (type) => type.value == value,
      orElse: () => CardType.sentenceRecognition,
    );
  }
}

/// Where a mining draft came from.
///
/// The origin is used to pick sensible card type defaults: adding a word from
/// the dictionary should create a word-recognition card, while mining from the
/// player should keep the sentence-recognition default.
enum MiningOrigin { manual, dictionary, player, ai }

class DeckNode {
  const DeckNode({
    required this.id,
    required this.name,
    required this.path,
    required this.sortOrder,
    required this.noteCount,
    required this.newCount,
    required this.dueCount,
    this.parentId,
    this.backgroundPath,
  });

  final String id;
  final String? parentId;
  final String name;
  final String path;
  final int sortOrder;
  final int noteCount;
  final int newCount;
  final int dueCount;
  final String? backgroundPath;

  int get depth => '::'.allMatches(path).length;
  String get displayPath => path.replaceAll('::', ' › ');
}

class MiningDraft {
  const MiningDraft({
    required this.expression,
    required this.sentence,
    this.reading,
    this.translation,
    this.definitions = const [],
    this.sourcePath,
    this.sourceTimestampMs,
    this.sentenceEndMs,
    this.sourceTitle,
    this.sourceEpisodeLabel,
    this.audioTrack = 0,
    this.origin = MiningOrigin.manual,
  });

  final String expression;
  final String? reading;
  final String sentence;
  final String? translation;
  final List<MiningDefinition> definitions;
  final String? sourcePath;
  final int? sourceTimestampMs;
  final int? sentenceEndMs;
  final String? sourceTitle;
  final String? sourceEpisodeLabel;
  final int audioTrack;
  final MiningOrigin origin;

  /// Card types the composer should start with for this draft.
  ///
  /// Callers can still change every toggle in the composer; these are only
  /// initial values.
  List<CardType> get preferredCardTypes => switch (origin) {
    MiningOrigin.dictionary => const [CardType.wordRecognition],
    MiningOrigin.manual ||
    MiningOrigin.player ||
    MiningOrigin.ai => const [CardType.sentenceRecognition],
  };

  bool get canGenerateAudio =>
      sourcePath != null &&
      sourceTimestampMs != null &&
      sentenceEndMs != null &&
      sentenceEndMs! > sourceTimestampMs!;
}

class MiningDefinition {
  const MiningDefinition({
    required this.source,
    required this.expression,
    required this.definitions,
    this.reading,
    this.glossaryJson,
    this.nodes = const [],
  });

  factory MiningDefinition.fromJson(Map<String, dynamic> json) {
    final glossaryJson = json['glossaryJson'];
    return MiningDefinition(
      source: json['source'] as String? ?? '',
      expression: json['expression'] as String? ?? '',
      reading: json['reading'] as String?,
      definitions:
          (json['definitions'] as List?)?.whereType<String>().toList(
            growable: false,
          ) ??
          const [],
      glossaryJson: glossaryJson is String ? glossaryJson : null,
      nodes: glossaryJson is String
          ? parseGlossaryJson(glossaryJson)
          : const [],
    );
  }

  final String source;
  final String expression;
  final String? reading;
  final List<String> definitions;
  final String? glossaryJson;
  final List<GlossaryNode> nodes;

  MiningDefinition withNodes(List<GlossaryNode> nodes) {
    return MiningDefinition(
      source: source,
      expression: expression,
      reading: reading,
      definitions: definitions,
      glossaryJson: glossaryJson,
      nodes: nodes,
    );
  }

  Map<String, dynamic> toJson() => {
    'source': source,
    'expression': expression,
    'reading': reading,
    'definitions': definitions,
    if (glossaryJson != null) 'glossaryJson': glossaryJson,
  };
}

List<MiningDefinition> miningDefinitionsFromJson(String? raw) {
  if (raw == null || raw.isEmpty) {
    return const [];
  }
  try {
    final decoded = jsonDecode(raw);
    if (decoded is List) {
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(MiningDefinition.fromJson)
          .toList(growable: false);
    }
  } on FormatException {
    // Ignore malformed snapshots.
  }
  return const [];
}

class NoteInput {
  const NoteInput({
    required this.deckId,
    required this.draft,
    this.translation,
    this.userNotes,
    this.cardTypes = const [CardType.sentenceRecognition],
    this.tags = const [],
    this.includeAudio = true,
    this.includeImage = true,
    this.includeVideo = true,
    this.videoHeight = 540,
    this.paddingMs = 150,
  });

  final String deckId;
  final MiningDraft draft;
  final String? translation;
  final String? userNotes;
  final List<CardType> cardTypes;
  final List<String> tags;
  final bool includeAudio;
  final bool includeImage;
  final bool includeVideo;
  final int videoHeight;
  final int paddingMs;
}

class NoteSummary {
  const NoteSummary({
    required this.id,
    required this.deckId,
    required this.expression,
    required this.sentence,
    required this.createdAt,
    required this.cardTypes,
    required this.tags,
    this.reading,
    this.translation,
  });

  final String id;
  final String deckId;
  final String expression;
  final String? reading;
  final String sentence;
  final String? translation;
  final DateTime createdAt;
  final List<String> cardTypes;
  final List<String> tags;
}

class SavedFilter {
  const SavedFilter({
    required this.id,
    required this.name,
    required this.query,
    required this.sortOrder,
  });

  final String id;
  final String name;
  final Map<String, dynamic> query;
  final int sortOrder;
}
