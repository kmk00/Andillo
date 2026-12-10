import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:andillo/core/settings/secret_store.dart';
import 'package:andillo/features/ai/domain/ai_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

const andilloAiUserAgent = 'Andillo/1.2.1';
const _openCodeSessionHeader = 'x-opencode-session';

final Provider<http.Client> aiHttpClientProvider = Provider<http.Client>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return client;
});

final Provider<OpenAiCompatibleClient> aiClientProvider =
    Provider<OpenAiCompatibleClient>(
      (ref) => OpenAiCompatibleClient(
        ref.watch(aiHttpClientProvider),
        ref.watch(secretStoreProvider),
      ),
    );

class OpenAiCompatibleClient {
  OpenAiCompatibleClient(this._http, this._secrets);

  final http.Client _http;
  final SecretStore _secrets;

  /// Generous timeout for local servers, which may spend a long time loading a
  /// model into memory before sending the first response headers.
  static const localConnectTimeout = Duration(seconds: 120);

  /// Sensible upper bound for remote providers so they never wait forever.
  static const remoteConnectTimeout = Duration(seconds: 30);

  /// Effective header/connect timeout for [profile].
  ///
  /// An explicit `request_timeout_seconds` profile parameter wins. Otherwise
  /// local providers (Ollama, LM Studio and localhost/LAN base URLs) get
  /// [localConnectTimeout] and everything else gets [remoteConnectTimeout].
  static Duration connectTimeoutFor(AiProfile profile) {
    final configured = profile.requestTimeoutSeconds;
    if (configured != null) {
      final seconds = configured < 1
          ? 1
          : configured > 3600
          ? 3600
          : configured;
      return Duration(seconds: seconds);
    }
    if (profile.provider == AiProvider.ollama ||
        profile.provider == AiProvider.lmStudio ||
        _isLocalBaseUrl(profile.baseUrl)) {
      return localConnectTimeout;
    }
    return remoteConnectTimeout;
  }

  static bool _isLocalBaseUrl(String baseUrl) {
    final host = Uri.tryParse(baseUrl.trim())?.host.toLowerCase() ?? '';
    if (host.isEmpty) {
      return false;
    }
    if (host == 'localhost' ||
        host == '127.0.0.1' ||
        host == '::1' ||
        host == '0.0.0.0' ||
        host.endsWith('.local')) {
      return true;
    }
    // Private LAN ranges are normally another machine running a local model.
    final parts = host.split('.');
    if (parts.length == 4) {
      final first = int.tryParse(parts[0]);
      final second = int.tryParse(parts[1]);
      if (first == 10) {
        return true;
      }
      if (first == 192 && second == 168) {
        return true;
      }
      if (first == 172 && second != null && second >= 16 && second <= 31) {
        return true;
      }
    }
    return false;
  }

  Future<List<String>> fetchModels(
    AiProfile profile, {
    String? keyOverride,
    Duration? timeout,
  }) async {
    final key = keyOverride ?? await _key(profile);
    final connectTimeout = timeout ?? connectTimeoutFor(profile);
    final request = http.Request('GET', _uri(profile.baseUrl, 'models'))
      ..headers.addAll(_headers(key));
    try {
      final response = await _http.send(request).timeout(connectTimeout);
      final body = await response.stream.bytesToString();
      if (response.statusCode != 200) {
        throw _failure(response.statusCode, body);
      }
      final decoded = jsonDecode(body);
      if (decoded is! Map) {
        throw const AiFailure(
          AiFailureType.server,
          'Unexpected /models response',
        );
      }
      final data = decoded['data'];
      if (data is! List) {
        return const [];
      }
      final models = <String>[];
      for (final item in data) {
        if (item is Map && item['id'] is String) {
          models.add(item['id'] as String);
        }
      }
      models.sort();
      return models;
    } on AiFailure {
      rethrow;
    } on TimeoutException {
      throw AiFailure(
        AiFailureType.timeout,
        'The model list request to ${profile.baseUrl} timed out after '
        '${connectTimeout.inSeconds}s. A local model may still be loading: '
        'try a smaller model, keep it warm, or raise the request timeout.',
      );
    } on SocketException catch (error) {
      throw AiFailure(
        AiFailureType.network,
        'Could not reach the AI server at ${profile.baseUrl}: ${error.message}',
      );
    } on http.ClientException catch (error) {
      throw AiFailure(
        AiFailureType.network,
        'Could not reach the AI server at ${profile.baseUrl}: ${error.message}',
      );
    }
  }

  Stream<AiChunk> streamChat({
    required AiProfile profile,
    required List<AiMessage> messages,
    AiCancelToken? cancelToken,
    String? keyOverride,
    double? temperature,
    int? maxTokens,
    String? sessionId,
    Duration timeout = const Duration(seconds: 120),
  }) async* {
    final key = keyOverride ?? await _key(profile);
    final body = jsonEncode({
      'model': profile.model,
      'messages': messages.map((message) => message.toJson()).toList(),
      'stream': true,
      'temperature': temperature ?? profile.temperature,
      'max_tokens': maxTokens ?? profile.maxTokens,
      if (profile.reasoningEffort != null)
        'reasoning_effort': profile.reasoningEffort,
    });
    final request =
        http.Request('POST', _uri(profile.baseUrl, 'chat/completions'))
          ..headers.addAll({
            ..._headers(
              key,
              openCodeSession:
                  profile.provider == AiProvider.opencodeGo ||
                      profile.baseUrl.contains('opencode.ai')
                  ? (sessionId ?? profile.id)
                  : null,
            ),
            'Content-Type': 'application/json',
          })
          ..body = body;

    http.StreamedResponse response;
    final connectTimeout = connectTimeoutFor(profile);
    try {
      if (cancelToken?.isCancelled ?? false) {
        throw const AiFailure(AiFailureType.cancelled, 'Cancelled');
      }
      response = await _http.send(request).timeout(connectTimeout);
    } on TimeoutException {
      throw AiFailure(
        AiFailureType.timeout,
        'No response from ${profile.model} at ${profile.baseUrl} within '
        '${connectTimeout.inSeconds}s. A local model may still be loading: '
        'try a smaller model, keep it warm, or raise the request timeout.',
      );
    } on SocketException catch (error) {
      throw AiFailure(
        AiFailureType.network,
        'Could not reach the AI server at ${profile.baseUrl}: ${error.message}',
      );
    } on http.ClientException catch (error) {
      throw AiFailure(
        AiFailureType.network,
        'Could not reach the AI server at ${profile.baseUrl}: ${error.message}',
      );
    }
    if (cancelToken?.isCancelled ?? false) {
      unawaited(response.stream.listen(null).cancel());
      throw const AiFailure(AiFailureType.cancelled, 'Cancelled');
    }
    if (response.statusCode != 200) {
      final errorBody = await response.stream.bytesToString();
      throw _failure(response.statusCode, errorBody);
    }

    final lines = response.stream
        .transform(utf8.decoder)
        .transform(const LineSplitter())
        .timeout(timeout);
    try {
      await for (final line in lines) {
        if (cancelToken?.isCancelled ?? false) {
          throw const AiFailure(AiFailureType.cancelled, 'Cancelled');
        }
        final trimmed = line.trim();
        if (trimmed.isEmpty || trimmed.startsWith(':')) {
          continue;
        }
        if (!trimmed.startsWith('data:')) {
          continue;
        }
        final data = trimmed.substring('data:'.length).trim();
        if (data == '[DONE]') {
          yield const AiChunk(done: true);
          return;
        }
        final chunk = _parseChunk(data);
        if (chunk != null) {
          yield chunk;
        }
      }
      yield const AiChunk(done: true);
    } on TimeoutException {
      throw const AiFailure(
        AiFailureType.timeout,
        'The AI response timed out. Try again or use a smaller model.',
      );
    } on http.ClientException catch (error) {
      throw AiFailure(AiFailureType.network, error.message);
    }
  }

  AiChunk? _parseChunk(String data) {
    try {
      final decoded = jsonDecode(data);
      if (decoded is! Map) {
        return null;
      }
      final choices = decoded['choices'];
      if (choices is! List || choices.isEmpty) {
        final usage = decoded['usage'];
        return usage is Map
            ? AiChunk(usage: Map<String, dynamic>.from(usage))
            : null;
      }
      final choice = choices.first;
      final delta = choice is Map ? choice['delta'] : null;
      final content = delta is Map ? delta['content'] : null;
      final reasoning = delta is Map ? delta['reasoning_content'] : null;
      final usage = decoded['usage'];
      return AiChunk(
        delta: content is String ? content : '',
        reasoning: reasoning is String ? reasoning : '',
        usage: usage is Map ? Map<String, dynamic>.from(usage) : null,
      );
    } on FormatException {
      return null;
    }
  }

  Future<String?> _key(AiProfile profile) {
    final keyRef = profile.keyRef;
    return keyRef == null ? Future.value() : _secrets.read(keyRef);
  }

  Map<String, String> _headers(String? key, {String? openCodeSession}) {
    return {
      if (key != null && key.isNotEmpty) 'Authorization': 'Bearer $key',
      'Accept': 'text/event-stream',
      'User-Agent': andilloAiUserAgent,
      if (openCodeSession != null && openCodeSession.isNotEmpty)
        _openCodeSessionHeader: openCodeSession,
    };
  }

  Uri _uri(String baseUrl, String path) {
    final clean = baseUrl.trim().replaceAll(RegExp(r'/+$'), '');
    return Uri.parse('$clean/$path');
  }

  AiFailure _failure(int status, String body) {
    final message = _errorMessage(body);
    return switch (status) {
      401 || 403 => AiFailure(
        AiFailureType.auth,
        message.isEmpty ? 'Authentication failed. Check the API key.' : message,
        statusCode: status,
        body: body,
      ),
      404 => AiFailure(
        AiFailureType.modelMissing,
        message.isEmpty ? 'Model or endpoint not found.' : message,
        statusCode: status,
        body: body,
      ),
      429 => AiFailure(
        AiFailureType.rateLimit,
        message.isEmpty ? 'Rate limit reached. Try again shortly.' : message,
        statusCode: status,
        body: body,
      ),
      >= 500 => AiFailure(
        AiFailureType.server,
        message.isEmpty ? 'The AI server returned an error.' : message,
        statusCode: status,
        body: body,
      ),
      _ => AiFailure(
        AiFailureType.unknown,
        message.isEmpty ? 'AI request failed ($status).' : message,
        statusCode: status,
        body: body,
      ),
    };
  }

  static String _errorMessage(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map) {
        final error = decoded['error'];
        if (error is Map && error['message'] is String) {
          return error['message'] as String;
        }
        if (decoded['message'] is String) {
          return decoded['message'] as String;
        }
      }
    } on FormatException {
      // Fall through to the raw body.
    }
    return body.length > 300 ? body.substring(0, 300) : body;
  }
}
