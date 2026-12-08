import 'dart:convert';

import 'package:andillo/features/ai/domain/ai_models.dart';

const aiPromptVersion = 1;

class PromptBuilder {
  const PromptBuilder();

  List<AiMessage> build({
    required AiContext context,
    required AiAction action,
    List<AiMessage> history = const [],
  }) {
    final trimmed = AiContext(
      locale: context.locale,
      showTitle: context.showTitle,
      episodeLabel: context.episodeLabel,
      previousLines: context.previousLines.length > 3
          ? context.previousLines.sublist(context.previousLines.length - 3)
          : context.previousLines,
      currentLine: context.currentLine,
      selectedWord:
          action == AiAction.explainLine || action == AiAction.translate
          ? null
          : _trimWord(context.selectedWord),
      userQuestion: context.userQuestion,
    );
    final payload = const JsonEncoder.withIndent('  ').convert({
      'context': trimmed.toJson(),
      'action': action.value,
      'instruction': _instruction(action, context.locale),
    });
    return [
      AiMessage(role: 'system', content: systemPrompt(context.locale)),
      ...history,
      AiMessage(role: 'user', content: payload),
    ];
  }

  String systemPrompt(String locale) {
    final language = locale == 'pl' ? 'Polish' : 'English';
    return '''
You are a Japanese language tutor inside Andillo, an immersion learning app.
The user is watching anime with Japanese subtitles and asks about the current line.

Rules:
- Respond in $language unless the user asks otherwise.
- Be concise, precise, and practical.
- Use the provided dictionary data; do not invent definitions. If data is missing, say so.
- Japanese examples must include reading (kana) and a translation.
- Explain grammar with the actual forms from the line, not generic textbook examples.
- If the line is ambiguous, list the most likely interpretation first, then alternatives.
- Format with short headings and bullets; avoid walls of text.
'''
        .trim();
  }

  String _instruction(AiAction action, String locale) {
    final language = locale == 'pl' ? 'Polish' : 'English';
    return switch (action) {
      AiAction.explainLine =>
        'Explain the syntax and grammar of the current line, break down forms and '
            'particles, give a natural $language translation, and add 1-2 short '
            'original examples with readings and translations.',
      AiAction.explainWord =>
        'Explain the selected word in this context: meaning, dictionary form, '
            'deinflection, nuance, and 2 original examples with readings and '
            'translations. Use the dictionary senses provided.',
      AiAction.kanjiBreakdown =>
        'Break down every kanji in the selected word: readings, meanings, '
            'radicals/components, role in the word, and an optional mnemonic.',
      AiAction.translate =>
        'Give a natural $language translation of the current line, then a literal '
            'gloss. Mark anything that is an inference.',
      AiAction.examples =>
        'Write 3 original Japanese sentences using the selected word or grammar, '
            'in different registers. Include reading and $language translation.',
      AiAction.quiz =>
        'Create 3 short questions (multiple choice or fill-in-the-blank) based on '
            'the current line and selected word. Do not reveal the answers until '
            'the user asks; add a short "Answers" section at the end separated by '
            'a horizontal rule.',
      AiAction.custom =>
        'Answer the user question using the provided context. If the question is '
            'unrelated to Japanese learning, answer briefly and return to the '
            'line context when useful.',
    };
  }

  AiWordContext? _trimWord(AiWordContext? word) {
    if (word == null) {
      return null;
    }
    final definitions = word.definitions
        .take(3)
        .map((entry) {
          return AiDefinition(
            source: entry.source,
            expression: entry.expression,
            reading: entry.reading,
            definitions: entry.definitions
                .take(3)
                .map((sense) => _truncate(sense, 300))
                .toList(growable: false),
            tags: entry.tags.take(6).toList(growable: false),
          );
        })
        .toList(growable: false);
    return AiWordContext(
      expression: word.expression,
      reading: word.reading,
      matchedForm: word.matchedForm,
      deinflection: word.deinflection.take(10).toList(growable: false),
      definitions: definitions,
    );
  }

  static String _truncate(String value, int max) {
    return value.length <= max ? value : '${value.substring(0, max)}…';
  }
}
