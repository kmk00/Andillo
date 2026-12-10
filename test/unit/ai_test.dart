import 'dart:convert';

import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/settings/secret_store.dart';
import 'package:andillo/core/settings/settings_repository.dart';
import 'package:andillo/features/ai/data/ai_client.dart';
import 'package:andillo/features/ai/data/ai_conversation_repository.dart';
import 'package:andillo/features/ai/data/ai_profile_repository.dart';
import 'package:andillo/features/ai/domain/ai_models.dart';
import 'package:andillo/features/ai/domain/prompt_builder.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import '../helpers/mock_http_server.dart';

void main() {
  final profile = AiProfile(
    id: 'p1',
    name: 'Test',
    provider: AiProvider.custom,
    baseUrl: 'http://127.0.0.1:1/v1',
    model: 'model',
    enabled: true,
    createdAt: DateTime.utc(2026),
    updatedAt: DateTime.utc(2026),
  );

  group('profile token limits', () {
    AiProfile withTokens(int tokens) {
      return AiProfile(
        id: 'tokens',
        name: 'Tokens',
        provider: AiProvider.custom,
        baseUrl: 'http://127.0.0.1:1/v1',
        model: 'model',
        enabled: true,
        createdAt: DateTime.utc(2026),
        updatedAt: DateTime.utc(2026),
        params: {'max_tokens': tokens},
      );
    }

    test('raises the legacy 800 token default', () {
      expect(withTokens(legacyAiMaxTokens).maxTokens, defaultAiMaxTokens);
    });

    test('keeps an explicitly configured token limit', () {
      expect(withTokens(1500).maxTokens, 1500);
    });
  });

  group('prompt builder', () {
    test('includes line, selected word, dictionary and locale', () {
      const context = AiContext(
        locale: 'pl',
        showTitle: 'Frieren',
        episodeLabel: 'S01E03',
        previousLines: [
          AiLine(text: 'a'),
          AiLine(text: 'b'),
          AiLine(text: 'c'),
          AiLine(text: 'd'),
        ],
        currentLine: AiLine(text: '映画を見ました。'),
        selectedWord: AiWordContext(
          expression: '映画',
          reading: 'えいが',
          matchedForm: '映画',
          deinflection: ['past'],
          definitions: [
            AiDefinition(
              source: 'Jitendex',
              expression: '映画',
              definitions: ['movie', 'film'],
              tags: ['n'],
            ),
          ],
        ),
      );
      final messages = const PromptBuilder().build(
        context: context,
        action: AiAction.explainWord,
      );
      expect(messages, hasLength(2));
      expect(messages.first.role, 'system');
      final payload = jsonDecode(messages.last.content) as Map<String, dynamic>;
      final sent = payload['context'] as Map<String, dynamic>;
      expect(sent['locale'], 'pl');
      expect(sent['previousLines'], hasLength(3));
      final word = sent['selectedWord'] as Map<String, dynamic>;
      expect(word['expression'], '映画');
      expect(payload['responseLanguage'], 'Polish');
      expect(
        payload['instruction'],
        contains('Use Polish for the whole answer'),
      );
      expect(messages.last.content, contains('Explain the selected word'));
      expect(
        messages.first.content,
        contains('Write the entire response in Polish'),
      );
    });

    test('uses English when the app locale is English', () {
      const context = AiContext(
        locale: 'en',
        currentLine: AiLine(text: '映画を見ました。'),
      );
      final messages = const PromptBuilder().build(
        context: context,
        action: AiAction.explainLine,
      );
      final payload = jsonDecode(messages.last.content) as Map<String, dynamic>;
      expect(payload['responseLanguage'], 'English');
      expect(
        payload['instruction'],
        contains('Use English for the whole answer'),
      );
      expect(
        messages.first.content,
        contains('Write the entire response in English'),
      );
    });

    test('explain line ignores a selected word from a previous action', () {
      const context = AiContext(
        locale: 'en',
        currentLine: AiLine(text: '映画を見ました。'),
        selectedWord: AiWordContext(
          expression: '映画',
          matchedForm: '映画',
          definitions: [
            AiDefinition(
              source: 'Jitendex',
              expression: '映画',
              definitions: ['movie'],
            ),
          ],
        ),
      );
      final messages = const PromptBuilder().build(
        context: context,
        action: AiAction.explainLine,
      );
      expect(messages.last.content, isNot(contains('selectedWord')));
      expect(messages.last.content, contains('currentLine'));
    });

    test('kanji breakdown asks for other words with the kanji', () {
      const context = AiContext(
        locale: 'en',
        currentLine: AiLine(text: '映画を見ました。'),
        selectedWord: AiWordContext(expression: '映画', matchedForm: '映画'),
      );
      final messages = const PromptBuilder().build(
        context: context,
        action: AiAction.kanjiBreakdown,
      );
      expect(messages.last.content, contains('other common words'));
      expect(messages.last.content, contains('reading'));
    });

    test('examples asks for usage examples instead of form analysis', () {
      const context = AiContext(
        locale: 'en',
        currentLine: AiLine(text: 'まだ決めてなかった。'),
        selectedWord: AiWordContext(
          expression: '決める',
          matchedForm: '決めてなかった',
          reading: 'きめる',
          deinflection: ['negative', 'past'],
        ),
      );
      final messages = const PromptBuilder().build(
        context: context,
        action: AiAction.examples,
      );
      final payload = jsonDecode(messages.last.content) as Map<String, dynamic>;
      final instruction = payload['instruction'] as String;
      expect(instruction, contains('usage examples'));
      expect(instruction, contains('Do NOT explain'));
      expect(instruction, contains('do NOT conjugate'));
      expect(instruction, contains('example sentences'));
      expect(instruction, isNot(contains('Explain the selected word')));
      expect(instruction, isNot(contains('Break down')));
      expect(instruction, isNot(contains('deinflection')));
    });

    test('truncates long definitions', () {
      final context = AiContext(
        locale: 'en',
        currentLine: const AiLine(text: 'line'),
        selectedWord: AiWordContext(
          expression: 'x',
          matchedForm: 'x',
          definitions: [
            AiDefinition(
              source: 's',
              expression: 'x',
              definitions: List.filled(6, 'a' * 400),
            ),
          ],
        ),
      );
      final messages = const PromptBuilder().build(
        context: context,
        action: AiAction.explainWord,
      );
      final sent = jsonDecode(messages.last.content) as Map<String, dynamic>;
      final contextMap = sent['context'] as Map<String, dynamic>;
      final word = contextMap['selectedWord'] as Map<String, dynamic>;
      final dictionary = word['dictionary'] as List;
      final senses =
          (dictionary.first as Map<String, dynamic>)['definitions'] as List;
      expect(senses, hasLength(3));
      expect((senses.first as String).length, lessThan(310));
    });
  });

  group('AI client', () {
    test('fetches models', () async {
      final server = await MockHttpServer.start((request) async {
        expect(request.uri.path, '/v1/models');
        await MockHttpServer.respondJson(request, {
          'data': [
            {'id': 'model-b'},
            {'id': 'model-a'},
          ],
        });
      });
      addTearDown(server.close);
      final client = OpenAiCompatibleClient(http.Client(), MemorySecretStore());
      final models = await client.fetchModels(
        profile.withBase('${server.baseUri}/v1'),
        keyOverride: 'secret',
      );
      expect(models, ['model-a', 'model-b']);
    });

    test('sends OpenCode session and client headers', () async {
      final server = await MockHttpServer.start((request) async {
        expect(request.headers.value('x-opencode-session'), 'thread-1');
        expect(request.headers.value('user-agent'), contains('Andillo'));
        await MockHttpServer.respondSse(
          request,
          'data: {"choices":[{"delta":{"content":"ok"}}]}\n\n'
          'data: [DONE]\n\n',
        );
      });
      addTearDown(server.close);
      final client = OpenAiCompatibleClient(http.Client(), MemorySecretStore());
      await client
          .streamChat(
            profile: profile
                .withBase('${server.baseUri}/v1')
                .copyWith(provider: AiProvider.opencodeGo),
            messages: const [AiMessage(role: 'user', content: 'hi')],
            keyOverride: 'secret',
            sessionId: 'thread-1',
          )
          .toList();
    });

    test('sends reasoning effort when configured', () async {
      final server = await MockHttpServer.start((request) async {
        final payload = jsonDecode(
          await utf8.decoder.bind(request).join(),
        ) as Map<String, dynamic>;
        expect(payload['reasoning_effort'], 'high');
        await MockHttpServer.respondSse(
          request,
          'data: {"choices":[{"delta":{"content":"ok"}}]}\n\n'
          'data: [DONE]\n\n',
        );
      });
      addTearDown(server.close);
      final client = OpenAiCompatibleClient(http.Client(), MemorySecretStore());
      await client
          .streamChat(
            profile: profile
                .withBase('${server.baseUri}/v1')
                .copyWith(
                  params: {'temperature': 0.3, 'reasoning_effort': 'high'},
                ),
            messages: const [AiMessage(role: 'user', content: 'hi')],
            keyOverride: 'secret',
          )
          .toList();
    });

    test('omits reasoning effort by default', () async {
      final server = await MockHttpServer.start((request) async {
        final payload = jsonDecode(
          await utf8.decoder.bind(request).join(),
        ) as Map<String, dynamic>;
        expect(payload.containsKey('reasoning_effort'), isFalse);
        await MockHttpServer.respondSse(
          request,
          'data: {"choices":[{"delta":{"content":"ok"}}]}\n\n'
          'data: [DONE]\n\n',
        );
      });
      addTearDown(server.close);
      final client = OpenAiCompatibleClient(http.Client(), MemorySecretStore());
      await client
          .streamChat(
            profile: profile.withBase('${server.baseUri}/v1'),
            messages: const [AiMessage(role: 'user', content: 'hi')],
            keyOverride: 'secret',
          )
          .toList();
    });

    test('streams SSE deltas and done', () async {
      final server = await MockHttpServer.start((request) async {
        expect(request.uri.path, '/v1/chat/completions');
        await MockHttpServer.respondSse(
          request,
          'data: {"choices":[{"delta":{"content":"こん"}}]}\n\n'
          'data: {"choices":[{"delta":{"content":"にちは"}}]}\n\n'
          'data: [DONE]\n\n',
        );
      });
      addTearDown(server.close);
      final client = OpenAiCompatibleClient(http.Client(), MemorySecretStore());
      final chunks = await client
          .streamChat(
            profile: profile.withBase('${server.baseUri}/v1'),
            messages: const [AiMessage(role: 'user', content: 'hi')],
            keyOverride: 'secret',
          )
          .toList();
      expect(chunks.map((chunk) => chunk.delta).join(), 'こんにちは');
      expect(chunks.last.done, isTrue);
    });

    test('maps 401 to auth failure', () async {
      final server = await MockHttpServer.start((request) async {
        await MockHttpServer.respondJson(request, {
          'error': {'message': 'bad key'},
        }, status: 401);
      });
      addTearDown(server.close);
      final client = OpenAiCompatibleClient(http.Client(), MemorySecretStore());
      await expectLater(
        client.fetchModels(profile.withBase('${server.baseUri}/v1')),
        throwsA(
          isA<AiFailure>().having(
            (failure) => failure.type,
            'type',
            AiFailureType.auth,
          ),
        ),
      );
    });

    test('respects a pre-cancelled token', () async {
      final server = await MockHttpServer.start((request) async {
        await MockHttpServer.respondSse(
          request,
          'data: {"choices":[{"delta":{"content":"x"}}]}\n\n'
          'data: [DONE]\n\n',
        );
      });
      addTearDown(server.close);
      final client = OpenAiCompatibleClient(http.Client(), MemorySecretStore());
      final token = AiCancelToken()..cancel();
      await expectLater(
        client
            .streamChat(
              profile: profile.withBase('${server.baseUri}/v1'),
              messages: const [AiMessage(role: 'user', content: 'hi')],
              cancelToken: token,
            )
            .toList(),
        throwsA(
          isA<AiFailure>().having(
            (failure) => failure.type,
            'type',
            AiFailureType.cancelled,
          ),
        ),
      );
    });

    test('uses generous connect timeouts for local providers', () {
      final remote = profile.copyWith(
        provider: AiProvider.opencodeGo,
        baseUrl: 'https://api.example.com/v1',
      );
      final local = profile.copyWith(
        provider: AiProvider.ollama,
        baseUrl: 'http://localhost:11434/v1',
      );
      final lan = profile.copyWith(
        provider: AiProvider.custom,
        baseUrl: 'http://192.168.1.20:11434/v1',
      );
      final configured = local.copyWith(
        params: {'request_timeout_seconds': 240},
      );

      expect(
        OpenAiCompatibleClient.connectTimeoutFor(local),
        const Duration(seconds: 120),
      );
      expect(
        OpenAiCompatibleClient.connectTimeoutFor(lan),
        const Duration(seconds: 120),
      );
      expect(
        OpenAiCompatibleClient.connectTimeoutFor(remote),
        const Duration(seconds: 30),
      );
      expect(
        OpenAiCompatibleClient.connectTimeoutFor(configured),
        const Duration(seconds: 240),
      );
    });

    test('accepts delayed headers from a local model', () async {
      final server = await MockHttpServer.start((request) async {
        await Future<void>.delayed(const Duration(milliseconds: 300));
        await MockHttpServer.respondSse(
          request,
          'data: {"choices":[{"delta":{"content":"slow"}}]}\n\n'
          'data: [DONE]\n\n',
        );
      });
      addTearDown(server.close);
      final client = OpenAiCompatibleClient(http.Client(), MemorySecretStore());
      final local = profile.copyWith(
        provider: AiProvider.ollama,
        baseUrl: '${server.baseUri}/v1',
      );
      final chunks = await client
          .streamChat(
            profile: local,
            messages: const [AiMessage(role: 'user', content: 'hi')],
            keyOverride: 'secret',
          )
          .toList();
      expect(chunks.map((chunk) => chunk.delta).join(), 'slow');
      expect(chunks.last.done, isTrue);
    });

    test('remote providers still time out while waiting for headers', () async {
      final server = await MockHttpServer.start((request) async {
        await Future<void>.delayed(const Duration(seconds: 2));
        await MockHttpServer.respondSse(
          request,
          'data: {"choices":[{"delta":{"content":"too late"}}]}\n\n'
          'data: [DONE]\n\n',
        );
      });
      addTearDown(server.close);
      final client = OpenAiCompatibleClient(http.Client(), MemorySecretStore());
      final remote = profile.copyWith(
        provider: AiProvider.opencodeGo,
        baseUrl: '${server.baseUri}/v1',
        params: {'request_timeout_seconds': 1},
      );
      await expectLater(
        client
            .streamChat(
              profile: remote,
              messages: const [AiMessage(role: 'user', content: 'hi')],
              keyOverride: 'secret',
            )
            .toList(),
        throwsA(
          isA<AiFailure>()
              .having((failure) => failure.type, 'type', AiFailureType.timeout)
              .having(
                (failure) => failure.message,
                'message',
                allOf(
                  contains(remote.model),
                  contains(server.baseUri.toString()),
                  contains('raise the request timeout'),
                ),
              ),
        ),
      );
    });
  });

  group('profile repo and secrets', () {
    late AppDatabase database;
    late MemorySecretStore secrets;
    late AiProfileRepository repository;

    setUp(() {
      database = AppDatabase.memory();
      secrets = MemorySecretStore();
      repository = AiProfileRepository(
        database,
        secrets,
        SettingsRepository(database),
      );
    });

    tearDown(() async {
      await database.close();
    });

    test('stores keys only in secret store', () async {
      final saved = await repository.save(
        name: 'OpenCode',
        provider: AiProvider.opencodeGo,
        baseUrl: 'https://example.invalid/v1',
        model: 'm',
      );
      await repository.saveKey(saved, 'super-secret-key');
      final key = await repository.readKey(saved);
      expect(key, 'super-secret-key');
      final rows = await database.select(database.aiProfiles).get();
      expect(rows.single.keyRef, isNotNull);
      expect(rows.single.keyRef, isNot(contains('super-secret-key')));
    });

    test('cache and thread history round-trip', () async {
      final conversations = AiConversationRepository(database);
      final thread = await conversations.ensureThread(
        action: AiAction.explainLine,
      );
      await conversations.append(
        threadId: thread,
        role: 'user',
        content: 'question',
      );
      await conversations.append(
        threadId: thread,
        role: 'assistant',
        content: 'answer',
        model: 'm',
      );
      final messages = await conversations.messages(thread);
      expect(messages.map((message) => message.content), [
        'question',
        'answer',
      ]);
      expect(
        await conversations.ensureThread(action: AiAction.explainLine),
        thread,
      );

      const context = AiContext(
        locale: 'en',
        currentLine: AiLine(text: 'line'),
      );
      final key = conversations.cacheKey(
        profile: profile,
        action: AiAction.translate,
        context: context,
      );
      await conversations.putCached(key, 'cached answer');
      expect(await conversations.getCached(key), 'cached answer');
      await conversations.clearCache();
      expect(await conversations.getCached(key), isNull);
    });
  });
  group('note-aware context and cost controls', () {
    test('includes related notes and caps them by cost preset', () {
      const context = AiContext(
        locale: 'en',
        currentLine: AiLine(text: '昨日は映画を見ました。'),
        previousLines: [
          AiLine(text: 'a'),
          AiLine(text: 'b'),
          AiLine(text: 'c'),
        ],
        relatedNotes: [
          AiRelatedNote(
            expression: '映画',
            sentence: '映画を見ました。',
            translation: 'I watched a movie.',
            tags: ['source::k-on'],
            state: 'review',
          ),
          AiRelatedNote(expression: '友達', sentence: '友達と話しました。'),
          AiRelatedNote(expression: '昨日', sentence: '昨日は雨でした。'),
        ],
        customInstruction: 'Always give a one-line summary first.',
      );
      final messages = const PromptBuilder().build(
        context: context,
        action: AiAction.explainLine,
        preset: AiCostPreset.cheap,
      );
      final payload = jsonDecode(messages.last.content) as Map<String, dynamic>;
      final sent = payload['context'] as Map<String, dynamic>;
      expect(sent['previousLines'], hasLength(1));
      expect(sent['relatedNotes'], hasLength(2));
      expect(sent['customInstruction'], contains('one-line summary'));
      expect(messages.first.content, contains('one-line summary'));
    });

    test('parses an AI card draft and rejects incomplete drafts', () {
      final draft = AiCardDraft.tryParse('''
```json
{"expression":"映画","reading":"えいが","sentence":"映画を見ました。","translation":"I watched a movie.","definitions":["movie","film"],"notes":"common noun"}
```
''');
      expect(draft, isNotNull);
      expect(draft!.expression, '映画');
      expect(draft.reading, 'えいが');
      expect(draft.definitions, ['movie', 'film']);
      expect(draft.notes, 'common noun');

      expect(AiCardDraft.tryParse('{"expression":"only"}'), isNull);
      expect(AiCardDraft.tryParse('not json'), isNull);
    });

    test('estimates usage cost from profile prices', () {
      final priced = AiProfile(
        id: 'priced',
        name: 'Priced',
        provider: AiProvider.custom,
        baseUrl: 'http://localhost/v1',
        model: 'model',
        enabled: true,
        createdAt: DateTime.utc(2026),
        updatedAt: DateTime.utc(2026),
        params: {
          'preset': AiCostPreset.thorough.value,
          'prompt_cost_per_1k': 0.5,
          'completion_cost_per_1k': 1.5,
        },
      );
      final usage = AiUsage.tryParse({
        'prompt_tokens': 1000,
        'completion_tokens': 500,
      });
      expect(usage, isNotNull);
      expect(usage!.totalTokens, 1500);
      expect(usage.estimatedCost(priced), closeTo(1.25, 0.0001));
      expect(priced.costPreset, AiCostPreset.thorough);
    });
  });
}

extension on AiProfile {
  AiProfile withBase(String base) {
    return AiProfile(
      id: id,
      name: name,
      provider: provider,
      baseUrl: base,
      model: model,
      keyRef: keyRef,
      params: params,
      enabled: enabled,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
