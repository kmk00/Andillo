import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:andillo/features/mobile/data/mobile_card_server.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('serves token-gated HTML, manifest and service worker', () async {
    final server = MobileCardServer(
      html: () async => '''
<!doctype html><html><head>
<link rel="manifest" href="manifest.webmanifest">
</head><body><h1>映画</h1></body></html>
''',
      port: 0,
      bindAddress: InternetAddress.loopbackIPv4,
      token: 'test-token',
      interfaces: () async => [
        InternetAddress('10.0.0.5'),
        InternetAddress('192.168.1.42'),
        InternetAddress('192.168.1.42'),
        InternetAddress('127.0.0.1'),
      ],
      iconLoader: () async => Uint8List.fromList(const [137, 80, 78, 71]),
    );
    addTearDown(server.stop);

    final info = await server.start();
    expect(server.isRunning, isTrue);
    expect(info.port, greaterThan(0));
    expect(info.token, 'test-token');
    expect(info.lanUrls, hasLength(2));
    expect(
      info.lanUrls.first.toString(),
      'http://192.168.1.42:${info.port}/test-token/',
    );
    expect(
      info.lanUrls.last.toString(),
      'http://10.0.0.5:${info.port}/test-token/',
    );
    expect(
      info.localUrl.toString(),
      'http://127.0.0.1:${info.port}/test-token/',
    );

    final home = await _request(info.localUrl);
    expect(home.statusCode, 200);
    expect(home.body, contains('映画'));
    expect(home.headers['content-type'], contains('text/html'));

    final gated = await _request(
      Uri.parse('http://127.0.0.1:${info.port}/wrong-token/'),
    );
    expect(gated.statusCode, 404);

    final noToken = await _request(Uri.parse('http://127.0.0.1:${info.port}/'));
    expect(noToken.statusCode, 404);

    final redirect = await _request(
      Uri.parse('http://127.0.0.1:${info.port}/test-token'),
      followRedirects: false,
    );
    expect(redirect.statusCode, 308);
    expect(redirect.headers['location'], '/test-token/');

    final manifest = await _request(
      info.localUrl.resolve('manifest.webmanifest'),
    );
    expect(manifest.statusCode, 200);
    expect(manifest.headers['content-type'], contains('manifest+json'));
    final manifestJson = jsonDecode(manifest.body) as Map<String, Object?>;
    expect(manifestJson['start_url'], '/test-token/');
    expect(manifestJson['scope'], '/test-token/');
    expect(manifestJson['display'], 'standalone');
    expect(manifestJson['icons'], isNotEmpty);

    final worker = await _request(info.localUrl.resolve('sw.js'));
    expect(worker.statusCode, 200);
    expect(worker.headers['content-type'], contains('javascript'));
    expect(worker.body, contains("const CACHE = 'andillo-test-token-v1'"));

    final icon = await _request(info.localUrl.resolve('icon-512.png'));
    expect(icon.statusCode, 200);
    expect(icon.headers['content-type'], contains('image/png'));

    final method = await _request(info.localUrl, method: 'POST');
    expect(method.statusCode, 405);

    await server.stop();
    expect(server.isRunning, isFalse);
  });

  test('rejects startup when the port is already in use', () async {
    final first = MobileCardServer(
      html: () async => 'ok',
      port: 0,
      bindAddress: InternetAddress.loopbackIPv4,
      token: 'first',
    );
    final info = await first.start();
    addTearDown(first.stop);

    final second = MobileCardServer(
      html: () async => 'ok',
      port: info.port,
      bindAddress: InternetAddress.loopbackIPv4,
      token: 'second',
    );
    await expectLater(
      second.start(),
      throwsA(isA<MobileCardServerException>()),
    );
  });

  test('generated tokens are URL-safe and unique', () {
    final tokens = {
      for (var index = 0; index < 20; index++) MobileCardServer.generateToken(),
    };
    expect(tokens, hasLength(20));
    for (final token in tokens) {
      expect(token, isNotEmpty);
      expect(RegExp(r'^[A-Za-z0-9_-]+$').hasMatch(token), isTrue);
    }
  });

  test('builds token URLs for a specific host and port', () {
    expect(
      MobileCardServer.urlFor(
        host: '192.168.0.10',
        port: 9000,
        token: 'abc',
      ).toString(),
      'http://192.168.0.10:9000/abc/',
    );
  });
}

class _Response {
  const _Response(this.statusCode, this.body, this.headers);

  final int statusCode;
  final String body;
  final Map<String, String> headers;
}

Future<_Response> _request(
  Uri uri, {
  String method = 'GET',
  bool followRedirects = true,
}) async {
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 5);
  try {
    final request = await client.openUrl(method, uri);
    request.followRedirects = followRedirects;
    final response = await request.close();
    final bytes = await response.fold<List<int>>(
      <int>[],
      (buffer, chunk) => buffer..addAll(chunk),
    );
    final headers = <String, String>{};
    response.headers.forEach((name, values) {
      headers[name.toLowerCase()] = values.join(', ');
    });
    return _Response(
      response.statusCode,
      utf8.decode(bytes, allowMalformed: true),
      headers,
    );
  } finally {
    client.close(force: true);
  }
}
