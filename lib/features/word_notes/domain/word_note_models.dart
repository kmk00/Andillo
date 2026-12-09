enum WordNoteOrigin {
  manual('manual'),
  ai('ai');

  WordNoteOrigin(this.value);

  final String value;

  static WordNoteOrigin fromValue(String value) {
    return WordNoteOrigin.values.firstWhere(
      (origin) => origin.value == value,
      orElse: () => WordNoteOrigin.manual,
    );
  }
}

class WordNote {
  const WordNote({
    required this.id,
    required this.expression,
    required this.body,
    required this.origin,
    required this.createdAt,
    required this.updatedAt,
    this.reading,
    this.dictionarySource,
    this.title,
    this.aiAction,
    this.aiProfileId,
    this.aiContext,
  });

  final String id;
  final String expression;
  final String? reading;
  final String? dictionarySource;
  final String? title;
  final String body;
  final WordNoteOrigin origin;
  final String? aiAction;
  final String? aiProfileId;
  final String? aiContext;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isAi => origin == WordNoteOrigin.ai;

  String get displayTitle {
    final value = title?.trim();
    if (value != null && value.isNotEmpty) {
      return value;
    }
    final firstLine = body
        .split('\n')
        .map((line) => line.replaceFirst(RegExp(r'^#+\s*'), '').trim())
        .firstWhere((line) => line.isNotEmpty, orElse: () => expression);
    return firstLine.length > 80 ? '${firstLine.substring(0, 80)}…' : firstLine;
  }
}

class WordNoteInput {
  const WordNoteInput({
    required this.expression,
    required this.body,
    this.reading,
    this.dictionarySource,
    this.title,
    this.origin = WordNoteOrigin.manual,
    this.aiAction,
    this.aiProfileId,
    this.aiContext,
  });

  final String expression;
  final String? reading;
  final String? dictionarySource;
  final String? title;
  final String body;
  final WordNoteOrigin origin;
  final String? aiAction;
  final String? aiProfileId;
  final String? aiContext;
}
