import 'dart:convert';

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

  int get maxTokens {
    final value = params['max_tokens'];
    return value is int ? value : 800;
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
  });

  final String locale;
  final String? showTitle;
  final String? episodeLabel;
  final List<AiLine> previousLines;
  final AiLine currentLine;
  final AiWordContext? selectedWord;
  final String? userQuestion;

  Map<String, dynamic> toJson() => {
    'locale': locale,
    'show': {
      if (showTitle != null) 'title': showTitle,
      if (episodeLabel != null) 'episode': episodeLabel,
    },
    'previousLines': previousLines.map((line) => line.toJson()).toList(),
    'currentLine': currentLine.toJson(),
    if (selectedWord != null) 'selectedWord': selectedWord!.toJson(),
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
