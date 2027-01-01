// Public named constructor parameters keep the documented API ergonomic.
// ignore_for_file: prefer_initializing_formals
import 'dart:async';
import 'dart:convert';

import 'package:andillo/features/ai/data/ai_client.dart';
import 'package:andillo/features/ai/data/ai_profile_repository.dart';
import 'package:andillo/features/ai/domain/ai_models.dart';

/// Optional translator used to attach whole-utterance translations to quiz
/// clips when no translation subtitle track is available.
abstract interface class QuizLineTranslator {
  Future<Map<String, String>> translateLines({
    required Map<String, String> lines,
    required String locale,
  });
}

class AiQuizLineTranslator implements QuizLineTranslator {
  AiQuizLineTranslator({
    required AiProfileRepository profiles,
    required OpenAiCompatibleClient client,
  }) : _profiles = profiles,
       _client = client;

  final AiProfileRepository _profiles;
  final OpenAiCompatibleClient _client;

  @override
  Future<Map<String, String>> translateLines({
    required Map<String, String> lines,
    required String locale,
  }) async {
    if (lines.isEmpty) {
      return const {};
    }
    try {
      final profile = await _profiles.activeProfile();
      if (profile == null) {
        return const {};
      }
      if (profile.requiresKey && !await _profiles.hasKey(profile)) {
        return const {};
      }
      final language = locale.toLowerCase().startsWith('pl')
          ? 'Polish'
          : 'English';
      final payload = jsonEncode({
        'targetLanguage': language,
        'lines': [
          for (final entry in lines.entries)
            {'id': entry.key, 'text': entry.value},
        ],
      });
      final messages = [
        AiMessage(
          role: 'system',
          content:
              'You translate Japanese dialogue lines into natural $language. '
              'Return ONLY a single valid JSON object mapping every input id '
              'to its translation string. Do not add explanations, romaji, '
              'notes, markdown fences or text outside the JSON object. '
              'Translate the whole line naturally in context.',
        ),
        AiMessage(role: 'user', content: payload),
      ];
      final token = AiCancelToken();
      final buffer = StringBuffer();
      final completer = Completer<String>();
      // Ollama thinking models otherwise spend the whole token budget on
      // reasoning_content and never emit the JSON answer.
      final requestProfile = profile.provider == AiProvider.ollama
          ? profile.copyWith(
              params: {...profile.params, 'reasoning_effort': 'none'},
            )
          : profile;
      final subscription = _client
          .streamChat(
            profile: requestProfile,
            messages: messages,
            cancelToken: token,
            temperature: 0.2,
            maxTokens: 2048,
          )
          .listen(
            (chunk) {
              if (chunk.delta.isNotEmpty) {
                buffer.write(chunk.delta);
              }
            },
            onError: (Object error, StackTrace stackTrace) {
              if (!completer.isCompleted) {
                completer.completeError(error, stackTrace);
              }
            },
            onDone: () {
              if (!completer.isCompleted) {
                completer.complete(buffer.toString());
              }
            },
            cancelOnError: true,
          );
      final isLocal =
          profile.provider == AiProvider.ollama ||
          profile.provider == AiProvider.lmStudio;
      final timer = Timer(
        isLocal ? const Duration(seconds: 120) : const Duration(seconds: 45),
        () {
          token.cancel();
          unawaited(subscription.cancel());
          if (!completer.isCompleted) {
            completer.complete('');
          }
        },
      );
      String raw;
      try {
        raw = await completer.future;
      } finally {
        timer.cancel();
        await subscription.cancel();
      }
      return parseTranslations(raw, lines.keys.toSet());
    } on Object {
      // AI translation is an optional enhancement; quizzes remain fully
      // usable offline or when the provider is unavailable.
      return const {};
    }
  }

  /// Parses the model JSON response defensively for tests and real responses.
  static Map<String, String> parseTranslations(
    String raw,
    Set<String> expectedIds,
  ) {
    var text = raw.trim();
    if (text.isEmpty) {
      return const {};
    }
    text = text.replaceAll(
      RegExp(r'^```(?:json)?\s*', caseSensitive: false, multiLine: true),
      '',
    );
    text = text.replaceAll(RegExp(r'\s*```\s*$'), '');
    final start = text.indexOf('{');
    final end = text.lastIndexOf('}');
    if (start < 0 || end <= start) {
      return const {};
    }
    Object? decoded;
    try {
      decoded = jsonDecode(text.substring(start, end + 1));
    } on FormatException {
      return const {};
    }
    if (decoded is! Map) {
      return const {};
    }
    final result = <String, String>{};
    for (final entry in decoded.entries) {
      final id = '${entry.key}';
      if (!expectedIds.contains(id)) {
        continue;
      }
      final value = entry.value;
      String? translation;
      if (value is String) {
        translation = value;
      } else if (value is Map) {
        final candidate = value['translation'] ?? value['text'];
        if (candidate is String) {
          translation = candidate;
        }
      }
      if (translation != null && translation.trim().isNotEmpty) {
        result[id] = translation.trim();
      }
    }
    return result;
  }
}
