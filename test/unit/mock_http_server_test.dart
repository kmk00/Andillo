import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../helpers/mock_http_server.dart';

void main() {
  late MockHttpServer server;

  setUp(() async {
    server = await MockHttpServer.start((request) async {
      switch (request.uri.path) {
        case '/models':
          await MockHttpServer.respondJson(
            request,
            jsonDecode(File('test/fixtures/ai/models.json').readAsStringSync())
                as Object,
          );
        case '/stream':
          await MockHttpServer.respondSse(
            request,
            File('test/fixtures/ai/stream_ok.sse').readAsStringSync(),
          );
        default:
          await MockHttpServer.respondJson(request, {
            'error': 'not found',
          }, status: HttpStatus.notFound);
      }
    });
  });

  tearDown(() async {
    await server.close();
  });

  test('serves JSON from loopback', () async {
    final body = await _get(server.baseUri.replace(path: '/models'));

    final models = jsonDecode(body) as Map<String, dynamic>;
    expect((models['data'] as List<dynamic>).length, 2);
  });

  test('serves SSE chunks', () async {
    final body = await _get(server.baseUri.replace(path: '/stream'));

    expect(body, contains('data: '));
    expect(body, contains('こん'));
    expect(body, contains('data: [DONE]'));
  });

  test('returns 404 for unknown paths', () async {
    final client = HttpClient();
    addTearDown(client.close);

    final request = await client.getUrl(
      server.baseUri.replace(path: '/missing'),
    );
    final response = await request.close();

    expect(response.statusCode, HttpStatus.notFound);
    await response.drain<void>();
  });
}

Future<String> _get(Uri uri) async {
  final client = HttpClient();
  try {
    final request = await client.getUrl(uri);
    final response = await request.close();
    return await response.transform(utf8.decoder).join();
  } finally {
    client.close(force: true);
  }
}
