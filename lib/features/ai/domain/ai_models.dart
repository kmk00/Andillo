import 'dart:convert';

const defaultAiMaxTokens = 4096;

/// Previous default that was stored in profiles created before the limit was
/// raised. Treated as "unset" so existing profiles get the new default.
const legacyAiMaxTokens = 800;

enum AiProvider {
  opencodeGo(
    'opencode_go',
    'OpenCode Go',
    'https://opencode.ai/inference/go/openai/v1',
    requiresKey: true,
  ),
  ollama('ollama', 'Ollama', 'http://localhost:11434/v1', requiresKey: false),
  lmStudio(
    'lm_studio',
    'LM Studio',
    'http://localhost:1234/v1',
    requiresKey: false,
  ),
  custom('custom', 'Custom', '', requiresKey: false);

  AiProvider(
    this.value,
    this.label,
    this.defaultBaseUrl, {
    required this.requiresKey,
  });

  final String value;
  final String label;
  final String defaultBaseUrl;
  final bool requiresKey;

  static AiProvider fromValue(String value) {
    return AiProvider.values.firstWhere(
      (provider) => provider.value == value,
      orElse: () => AiProvider.custom,
    );
  }
}

enum AiAction {
  explainLine('explain_line'),
  explainWord('explain_word'),
  kanjiBreakdown('kanji_breakdown'),
  translate('translate'),
  examples('examples'),
  quiz('quiz'),
  draftCard('draft_card'),
  custom('custom');

  AiAction(this.value);

  final String value;

  static AiAction fromValue(String value) {
    return AiAction.values.firstWhere(
      (action) => action.value == value,
      orElse: () => AiAction.explainLine,
    );
  }
}

enum AiCostPreset {
  cheap(
    'cheap',
    'Cheap',
    768,
    0.2,
    1,
    2,
    'Short answers, fewer examples and less context.',
  ),
  balanced(
    'balanced',
    'Balanced',
    2048,
    0.3,
    3,
    4,
    'Default: a good balance of context, detail and cost.',
  ),
  thorough(
    'thorough',
    'Thorough',
    4096,
    0.4,
    6,
    6,
    'More context and examples for difficult material.',
  );

  AiCostPreset(
    this.value,
    this.label,
    this.maxTokens,
    this.temperature,
    this.previousLineLimit,
    this.relatedNoteLimit,
    this.description,
  );

  final String value;
  final String label;
  final int maxTokens;
  final double temperature;
  final int previousLineLimit;
  final int relatedNoteLimit;
  final String description;

  static AiCostPreset fromValue(String? value) {
    return AiCostPreset.values.firstWhere(
      (preset) => preset.value == value,
      orElse: () => AiCostPreset.balanced,
    );
  }
}

class AiUsage {
  const AiUsage({required this.promptTokens, required this.completionTokens});

  final int promptTokens;
  final int completionTokens;

  int get totalTokens => promptTokens + completionTokens;

  static AiUsage? tryParse(Map<String, dynamic>? raw) {
    if (raw == null) {
      return null;
    }
    final prompt = raw['prompt_tokens'];
    final completion = raw['completion_tokens'];
    if (prompt is! num && completion is! num) {
      return null;
    }
    return AiUsage(
      promptTokens: prompt is num ? prompt.toInt() : 0,
      completionTokens: completion is num ? completion.toInt() : 0,
    );
  }

  double estimatedCost(AiProfile profile) {
    final promptPrice = profile.promptCostPer1k;
    final completionPrice = profile.completionCostPer1k;
    if (promptPrice == null && completionPrice == null) {
      return 0;
    }
    return (promptTokens / 1000) * (promptPrice ?? 0) +
        (completionTokens / 1000) * (completionPrice ?? 0);
  }
}

class AiRelatedNote {
  const AiRelatedNote({
    required this.expression,
    required this.sentence,
    this.reading,
    this.translation,
    this.tags = const [],
    this.sourceTitle,
    this.deckName,
    this.state,
  });

  final String expression;
  final String? reading;
  final String sentence;
  final String? translation;
  final List<String> tags;
  final String? sourceTitle;
  final String? deckName;
  final String? state;

  Map<String, dynamic> toJson() => {
    'expression': expression,
    'reading': reading,
    'sentence': sentence,
    'translation': translation,
    'tags': tags,
    'sourceTitle': sourceTitle,
    'deck': deckName,
    'state': state,
  };
}

class AiCardDraft {
  const AiCardDraft({
    required this.expression,
    required this.sentence,
    this.reading,
    this.translation,
    this.definitions = const [],
    this.notes,
  });

  final String expression;
  final String? reading;
  final String sentence;
  final String? translation;
  final List<String> definitions;
  final String? notes;

  static AiCardDraft? tryParse(String raw) {
    var text = raw.trim();
    if (text.isEmpty) {
      return null;
    }
    text = text.replaceAll(
      RegExp(r'^```(?:json)?\s*', caseSensitive: false, multiLine: true),
      '',
    );
    text = text.replaceAll(RegExp(r'\s*```\s*$'), '');
    final start = text.indexOf('{');
    final end = text.lastIndexOf('}');
    if (start < 0 || end <= start) {
      return null;
    }
    Object? decoded;
    try {
      decoded = jsonDecode(text.substring(start, end + 1));
    } on FormatException {
      return null;
    }
    if (decoded is! Map) {
      return null;
    }
    final expression = decoded['expression'];
    final sentence = decoded['sentence'];
    if (expression is! String ||
        expression.trim().isEmpty ||
        sentence is! String ||
        sentence.trim().isEmpty) {
      return null;
    }
    final rawDefinitions =
        decoded['definitions'] ?? decoded['definition'] ?? decoded['senses'];
    final definitions = <String>[];
    if (rawDefinitions is String && rawDefinitions.trim().isNotEmpty) {
      definitions.add(rawDefinitions.trim());
    } else if (rawDefinitions is List) {
      for (final item in rawDefinitions) {
        if (item is String && item.trim().isNotEmpty) {
          definitions.add(item.trim());
        } else if (item is Map) {
          final text = item['text'] ?? item['definition'] ?? item['meaning'];
          if (text is String && text.trim().isNotEmpty) {
            definitions.add(text.trim());
          }
        }
      }
    }
    final reading = decoded['reading'];
    final translation = decoded['translation'];
    final notes = decoded['notes'] ?? decoded['note'];
    return AiCardDraft(
      expression: expression.trim(),
      reading: reading is String && reading.trim().isNotEmpty
          ? reading.trim()
          : null,
      sentence: sentence.trim(),
      translation: translation is String && translation.trim().isNotEmpty
          ? translation.trim()
          : null,
      definitions: List.unmodifiable(definitions),
      notes: notes is String && notes.trim().isNotEmpty ? notes.trim() : null,
    );
  }
}

class AiProfile {
  const AiProfile({
    required this.id,
    required this.name,
    required this.provider,
    required this.baseUrl,
    required this.model,
    required this.enabled,
    required this.createdAt,
    required this.updatedAt,
    this.keyRef,
    this.params = const {},
  });

  final String id;
  final String name;
  final AiProvider provider;
  final String baseUrl;
  final String model;
  final String? keyRef;
  final Map<String, dynamic> params;
  final bool enabled;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get requiresKey => provider.requiresKey;

  double get temperature {
    final value = params['temperature'];
    return value is num ? value.toDouble() : 0.3;
  }

  String? get reasoningEffort {
    final value = params['reasoning_effort'];
    if (value is! String) {
      return null;
    }
    final clean = value.trim();
    return clean.isEmpty ? null : clean;
  }

  int get maxTokens {
    final value = params['max_tokens'];
    if (value is int && value > 0) {
      return value == legacyAiMaxTokens ? defaultAiMaxTokens : value;
    }
    return defaultAiMaxTokens;
  }

  AiCostPreset get costPreset {
    final value = params['preset'];
    return AiCostPreset.fromValue(value is String ? value : null);
  }

  String? get customInstruction {
    final value = params['custom_instruction'];
    if (value is! String) {
      return null;
    }
    final clean = value.trim();
    return clean.isEmpty ? null : clean;
  }

  double? get promptCostPer1k {
    final value = params['prompt_cost_per_1k'];
    return value is num && value >= 0 ? value.toDouble() : null;
  }

  double? get completionCostPer1k {
    final value = params['completion_cost_per_1k'];
    return value is num && value >= 0 ? value.toDouble() : null;
  }

  /// How long to wait for response headers before giving up.
  ///
  /// `null` means "use the provider-aware default" in the AI client. Local
  /// providers get a generous default because model loading can take a while.
  int? get requestTimeoutSeconds {
    final value = params['request_timeout_seconds'];
    if (value is num && value > 0) {
      return value.toInt();
    }
    return null;
  }

  int get effectiveMaxTokens {
    final configured = params['max_tokens'];
    return configured is int && configured > 0
        ? maxTokens
        : costPreset.maxTokens;
  }

  AiProfile copyWith({
    String? name,
    AiProvider? provider,
    String? baseUrl,
    String? model,
    String? keyRef,
    Map<String, dynamic>? params,
    bool? enabled,
  }) {
    return AiProfile(
      id: id,
      name: name ?? this.name,
      provider: provider ?? this.provider,
      baseUrl: baseUrl ?? this.baseUrl,
      model: model ?? this.model,
      keyRef: keyRef ?? this.keyRef,
      params: params ?? this.params,
      enabled: enabled ?? this.enabled,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}

/// Playback context for AI draft cards created from the player.
///
/// Mirrors the source metadata a normal mining draft receives so AI cards can
/// reuse the existing media pipeline.
class AiPlaybackContext {
  const AiPlaybackContext({
    required this.sourcePath,
    required this.sentenceStartMs,
    required this.sentenceEndMs,
    this.audioTrack = 0,
    this.sourceTitle,
    this.sourceEpisodeLabel,
    this.videoHeight = 540,
    this.paddingMs = 150,
    this.includeVideo = true,
  });

  final String sourcePath;
  final int sentenceStartMs;
  final int sentenceEndMs;
  final int audioTrack;
  final String? sourceTitle;
  final String? sourceEpisodeLabel;
  final int videoHeight;
  final int paddingMs;
  final bool includeVideo;

  bool get canGenerateMedia =>
      sourcePath.trim().isNotEmpty && sentenceEndMs > sentenceStartMs;

  String get sourceLabel {
    final title = sourceTitle?.trim();
    final episode = sourceEpisodeLabel?.trim();
    if (title != null &&
        title.isNotEmpty &&
        episode != null &&
        episode.isNotEmpty) {
      return '$title · $episode';
    }
    if (title != null && title.isNotEmpty) {
      return title;
    }
    if (episode != null && episode.isNotEmpty) {
      return episode;
    }
    return sourcePath;
  }
}

class AiLine {
  const AiLine({required this.text, this.translation});

  final String text;
  final String? translation;

  Map<String, dynamic> toJson() => {'text': text, 'translation': translation};
}

class AiDefinition {
  const AiDefinition({
    required this.source,
    required this.expression,
    required this.definitions,
    this.reading,
    this.tags = const [],
  });

  final String source;
  final String expression;
  final String? reading;
  final List<String> definitions;
  final List<String> tags;

  Map<String, dynamic> toJson() => {
    'source': source,
    'expression': expression,
    'reading': reading,
    'definitions': definitions,
    'tags': tags,
  };
}

class AiWordContext {
  const AiWordContext({
    required this.expression,
    required this.matchedForm,
    this.reading,
    this.deinflection = const [],
    this.definitions = const [],
  });

  final String expression;
  final String matchedForm;
  final String? reading;
  final List<String> deinflection;
  final List<AiDefinition> definitions;

  Map<String, dynamic> toJson() => {
    'expression': expression,
    'reading': reading,
    'matchedForm': matchedForm,
    'deinflection': deinflection,
    'dictionary': definitions.map((entry) => entry.toJson()).toList(),
  };
}

class AiContext {
  const AiContext({
    required this.locale,
    required this.currentLine,
    this.showTitle,
    this.episodeLabel,
    this.previousLines = const [],
    this.selectedWord,
    this.userQuestion,
    this.relatedNotes = const [],
    this.customInstruction,
  });

  final String locale;
  final String? showTitle;
  final String? episodeLabel;
  final List<AiLine> previousLines;
  final AiLine currentLine;
  final AiWordContext? selectedWord;
  final String? userQuestion;
  final List<AiRelatedNote> relatedNotes;
  final String? customInstruction;

  AiContext copyWith({
    List<AiRelatedNote>? relatedNotes,
    String? customInstruction,
  }) {
    return AiContext(
      locale: locale,
      showTitle: showTitle,
      episodeLabel: episodeLabel,
      previousLines: previousLines,
      currentLine: currentLine,
      selectedWord: selectedWord,
      userQuestion: userQuestion,
      relatedNotes: relatedNotes ?? this.relatedNotes,
      customInstruction: customInstruction ?? this.customInstruction,
    );
  }

  Map<String, dynamic> toJson() => {
    'locale': locale,
    'show': {
      if (showTitle != null) 'title': showTitle,
      if (episodeLabel != null) 'episode': episodeLabel,
    },
    'previousLines': previousLines.map((line) => line.toJson()).toList(),
    'currentLine': currentLine.toJson(),
    if (selectedWord != null) 'selectedWord': selectedWord!.toJson(),
    if (relatedNotes.isNotEmpty)
      'relatedNotes': relatedNotes.map((note) => note.toJson()).toList(),
    if (customInstruction != null) 'customInstruction': customInstruction,
    if (userQuestion != null) 'userQuestion': userQuestion,
  };
}

class AiMessage {
  const AiMessage({required this.role, required this.content});

  final String role;
  final String content;

  Map<String, dynamic> toJson() => {'role': role, 'content': content};
}

class AiChunk {
  const AiChunk({
    this.delta = '',
    this.reasoning = '',
    this.done = false,
    this.usage,
  });

  final String delta;
  final String reasoning;
  final bool done;
  final Map<String, dynamic>? usage;
}

class AiQuiz {
  const AiQuiz({
    required this.question,
    required this.options,
    required this.answerIndex,
    this.explanation = '',
  });

  final String question;
  final List<String> options;
  final int answerIndex;
  final String explanation;

  static AiQuiz? tryParse(String raw) {
    var text = raw.trim();
    if (text.isEmpty) {
      return null;
    }
    text = text.replaceAll(
      RegExp(r'^```(?:json)?\s*', caseSensitive: false, multiLine: true),
      '',
    );
    text = text.replaceAll(RegExp(r'\s*```\s*$'), '');
    final start = text.indexOf('{');
    final end = text.lastIndexOf('}');
    if (start < 0 || end <= start) {
      return null;
    }
    Object? decoded;
    try {
      decoded = jsonDecode(text.substring(start, end + 1));
    } on FormatException {
      return null;
    }
    if (decoded is! Map) {
      return null;
    }
    final question = decoded['question'];
    final rawOptions =
        decoded['options'] ?? decoded['answers'] ?? decoded['choices'];
    if (question is! String || question.trim().isEmpty) {
      return null;
    }
    if (rawOptions is! List) {
      return null;
    }
    final options = <String>[];
    for (final option in rawOptions) {
      if (option is String && option.trim().isNotEmpty) {
        options.add(option.trim());
      } else if (option is Map) {
        final text = option['text'] ?? option['label'] ?? option['option'];
        if (text is String && text.trim().isNotEmpty) {
          options.add(text.trim());
        }
      }
    }
    if (options.length < 2) {
      return null;
    }
    final rawAnswer =
        decoded['answer'] ??
        decoded['answerIndex'] ??
        decoded['correct'] ??
        decoded['correctIndex'];
    int? answerIndex;
    if (rawAnswer is num) {
      answerIndex = rawAnswer.toInt();
    } else if (rawAnswer is String) {
      final clean = rawAnswer.trim();
      answerIndex = int.tryParse(clean);
      if (answerIndex == null && clean.length == 1) {
        final code = clean.toUpperCase().codeUnitAt(0);
        if (code >= 65 && code <= 90) {
          answerIndex = code - 65;
        }
      }
    }
    if (answerIndex == null ||
        answerIndex < 0 ||
        answerIndex >= options.length) {
      return null;
    }
    final explanation = decoded['explanation'] ?? decoded['why'] ?? '';
    return AiQuiz(
      question: question.trim(),
      options: List.unmodifiable(options),
      answerIndex: answerIndex,
      explanation: explanation is String ? explanation.trim() : '',
    );
  }
}

enum AiFailureType {
  auth,
  rateLimit,
  modelMissing,
  network,
  server,
  timeout,
  cancelled,
  configuration,
  unknown,
}

class AiFailure implements Exception {
  const AiFailure(this.type, this.message, {this.statusCode, this.body});

  final AiFailureType type;
  final String message;
  final int? statusCode;
  final String? body;

  @override
  String toString() => 'AiFailure($type): $message';
}

class AiCancelToken {
  var _cancelled = false;

  bool get isCancelled => _cancelled;

  void cancel() => _cancelled = true;
}

Map<String, dynamic> parseAiParams(String? raw) {
  if (raw == null || raw.isEmpty) {
    return const {};
  }
  try {
    final decoded = jsonDecode(raw);
    return decoded is Map<String, dynamic> ? decoded : const {};
  } on FormatException {
    return const {};
  }
}
