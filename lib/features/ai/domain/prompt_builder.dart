import 'dart:convert';

import 'package:andillo/features/ai/domain/ai_models.dart';

const aiPromptVersion = 5;

class PromptBuilder {
  const PromptBuilder();

  List<AiMessage> build({
    required AiContext context,
    required AiAction action,
    List<AiMessage> history = const [],
    AiCostPreset preset = AiCostPreset.balanced,
  }) {
    final previousLimit = preset.previousLineLimit;
    final trimmed = AiContext(
      locale: context.locale,
      showTitle: context.showTitle,
      episodeLabel: context.episodeLabel,
      previousLines: context.previousLines.length > previousLimit
          ? context.previousLines.sublist(
              context.previousLines.length - previousLimit,
            )
          : context.previousLines,
      currentLine: context.currentLine,
      selectedWord:
          action == AiAction.explainLine || action == AiAction.translate
          ? null
          : _trimWord(context.selectedWord),
      userQuestion: context.userQuestion,
      relatedNotes: context.relatedNotes
          .take(preset.relatedNoteLimit)
          .toList(growable: false),
      customInstruction: context.customInstruction,
    );
    final payload = const JsonEncoder.withIndent('  ').convert({
      'context': trimmed.toJson(),
      'action': action.value,
      'responseLanguage': _language(context.locale),
      'instruction': _instruction(action, context.locale),
    });
    return [
      AiMessage(
        role: 'system',
        content: systemPrompt(
          context.locale,
          customInstruction: context.customInstruction,
        ),
      ),
      ...history,
      AiMessage(role: 'user', content: payload),
    ];
  }

  static String _language(String locale) {
    return locale == 'pl' ? 'Polish' : 'English';
  }

  String systemPrompt(String locale, {String? customInstruction}) {
    final language = _language(locale);
    final base =
        '''
You are a Japanese language tutor inside Andillo, an immersion learning app.
The user is watching anime with Japanese subtitles and asks about the current line.

Language rules (highest priority):
- The app UI language is $language. Write the entire response in $language.
- Keep Japanese source text, readings, dictionary headwords and example
  sentences in Japanese.
- Translate Japanese examples and explanations into $language.
- Only answer in another language if the user explicitly asks you to.

Rules:
- Return only the final answer. Do not include chain-of-thought or internal reasoning.
- Be concise, precise, and practical.
- Use the provided dictionary data; do not invent definitions. If data is missing, say so.
- If dictionary data is in another language, translate the relevant senses into $language instead of quoting them verbatim.
- Japanese examples must include reading (kana) and a translation in $language.
- Explain grammar with the actual forms from the line, not generic textbook examples.
- If the line is ambiguous, list the most likely interpretation first, then alternatives.
- Use the relatedNotes list from the user's own collection when it helps; say when a connection is uncertain.
- Format with short headings and bullets; avoid walls of text.
'''
            .trim();
    final instruction = customInstruction?.trim();
    if (instruction == null || instruction.isEmpty) {
      return base;
    }
    return '$base\n\nAdditional user instruction for this profile:\n$instruction';
  }

  String _instruction(AiAction action, String locale) {
    final language = _language(locale);
    final prefix =
        'Use $language for the whole answer unless the user explicitly asks '
        'for another language. Keep Japanese source text and readings in '
        'Japanese. ';
    final instruction = switch (action) {
      AiAction.explainLine =>
        'Explain the syntax and grammar of the current line, break down forms and '
            'particles, give a natural $language translation, and add 1-2 short '
            'original examples with readings and translations.',
      AiAction.explainWord =>
        'Explain the selected word in this context: meaning, dictionary form, '
            'deinflection, nuance, and 2 original examples with readings and '
            'translations. Use the dictionary senses provided.',
      AiAction.kanjiBreakdown =>
        'Break down every kanji in the selected word: on/kun readings, meanings, '
            'radicals/components, role in the word, and an optional mnemonic. '
            'For each kanji, list 2-3 other common words that contain it, with '
            'reading and $language translation.',
      AiAction.translate =>
        'Give a natural $language translation of the current line, then a literal '
            'gloss. Mark anything that is an inference.',
      AiAction.examples =>
        'Give 3 short, natural Japanese example sentences that USE the selected '
            'word or expression in context. For each example include the Japanese '
            'sentence, its reading in kana, and a $language translation. '
            'Do NOT explain what grammatical form this is, do NOT conjugate or '
            'parse the token, and do NOT answer "what form is this". '
            'If the selected token is conjugated, show its dictionary form as '
            'the headword, but still return usage examples only.',
      AiAction.quiz =>
        'Create one short multiple-choice question based on the current line and '
            'selected word when present. Test understanding, grammar, or the '
            'selected word. Use exactly 4 options and exactly one correct answer. '
            'Write question, options and explanation in $language. '
            'Return ONLY a single valid JSON object, with no markdown fences and '
            'no text before or after it, in this shape: '
            '{"question":"...","options":["...","...","...","..."],'
            '"answer":0,"explanation":"..."}. '
            'The answer field is the zero-based index of the correct option.',
      AiAction.draftCard =>
        'Create one flashcard draft from the current line and selected word. '
            'Choose a useful target expression, its reading, the source sentence, '
            'a natural $language translation, and 1-3 dictionary-style definitions '
            'in $language. Return ONLY a single valid JSON object with no markdown '
            'fences and no text before or after it, in this shape: '
            '{"expression":"...","reading":"...","sentence":"...",'
            '"translation":"...","definitions":["..."],"notes":"..."}. '
            'Keep the sentence exactly as it appears in Japanese when possible. '
            'The user will review and edit the draft before saving.',
      AiAction.custom =>
        'Answer the user question using the provided context. If the question is '
            'unrelated to Japanese learning, answer briefly and return to the '
            'line context when useful.',
    };
    return '$prefix$instruction';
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
