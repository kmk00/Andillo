import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:andillo/features/mobile/data/lan_interfaces.dart';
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
      lanInterfaces: () async => const [
        LanAddress(
          interfaceName: 'wlp2s0',
          address: '192.168.1.42',
          kind: LanInterfaceKind.wifi,
          isRecommended: true,
        ),
        LanAddress(
          interfaceName: 'enp3s0',
          address: '10.0.0.5',
          kind: LanInterfaceKind.ethernet,
        ),
      ],
      iconLoader: () async => Uint8List.fromList(const [137, 80, 78, 71]),
    );
    addTearDown(server.stop);

    final info = await server.start();
    expect(server.isRunning, isTrue);
    expect(info.port, greaterThan(0));
    expect(info.token, 'test-token');
    expect(info.lanUrls, hasLength(2));
    expect(info.lanLinks.first.label, 'Wi-Fi · 192.168.1.42');
    expect(info.lanLinks.first.isRecommended, isTrue);
    expect(info.primaryLabel, 'Wi-Fi · 192.168.1.42');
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
    expect(
      info.healthUrl.toString(),
      'http://192.168.1.42:${info.port}/health',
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

  test('public health endpoint works without a token', () async {
    final server = MobileCardServer(
      html: () async => 'ok',
      port: 0,
      bindAddress: InternetAddress.loopbackIPv4,
      token: 'health-token',
      lanInterfaces: () async => const [],
    );
    addTearDown(server.stop);
    final info = await server.start();

    final health = await _request(
      Uri.parse('http://127.0.0.1:${info.port}/health'),
    );
    expect(health.statusCode, 200);
    expect(health.headers['content-type'], contains('application/json'));
    final payload = jsonDecode(health.body) as Map<String, Object?>;
    expect(payload['status'], 'ok');
    expect(payload['app'], 'andillo');
    expect(payload.containsKey('requestCount'), isFalse);

    final post = await _request(
      Uri.parse('http://127.0.0.1:${info.port}/health'),
      method: 'POST',
    );
    expect(post.statusCode, 405);
  });

  test('token-gated health reports diagnostics and request counters', () async {
    final server = MobileCardServer(
      html: () async => 'ok',
      port: 0,
      bindAddress: InternetAddress.loopbackIPv4,
      token: 'diag-token',
      lanInterfaces: () async => const [
        LanAddress(
          interfaceName: 'wlp2s0',
          address: '192.168.1.42',
          kind: LanInterfaceKind.wifi,
          isRecommended: true,
        ),
      ],
    );
    addTearDown(server.stop);
    final info = await server.start();

    expect(server.stats.requestCount, 0);
    await _request(info.localUrl);
    await _request(Uri.parse('http://127.0.0.1:${info.port}/health'));
    expect(server.stats.requestCount, 2);
    expect(server.stats.lastRequestIp, isNotNull);

    final diagnostics = await _request(info.localUrl.resolve('health'));
    expect(diagnostics.statusCode, 200);
    final payload = jsonDecode(diagnostics.body) as Map<String, Object?>;
    expect(payload['status'], 'ok');
    expect(payload['port'], info.port);
    expect(payload['bindAddress'], '127.0.0.1');
    expect(payload['recommendedInterface'], 'Wi-Fi · 192.168.1.42');
    expect(payload['requestCount'], 3);
    expect(payload['lastRequestIp'], '127.0.0.1');
  });

  test('binds to a specific LAN address when requested', () async {
    final server = MobileCardServer(
      html: () async => 'ok',
      port: 0,
      bindAddress: InternetAddress.loopbackIPv4,
      token: 'bound-token',
      lanInterfaces: () async => const [],
    );
    addTearDown(server.stop);
    final info = await server.start();
    expect(info.bindAddress, '127.0.0.1');
    expect(info.localUrl.host, '127.0.0.1');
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

  group('LanInterfaceDiscovery', () {
    test('keeps physical Wi-Fi and Ethernet addresses only', () {
      final interfaces = LanInterfaceDiscovery.candidates(const [
        LanInterfaceCandidate(name: 'lo', address: '127.0.0.1'),
        LanInterfaceCandidate(name: 'docker0', address: '172.17.0.1'),
        LanInterfaceCandidate(name: 'br-1a2b3c', address: '172.20.0.1'),
        LanInterfaceCandidate(name: 'veth9f', address: '172.19.0.1'),
        LanInterfaceCandidate(name: 'wlp2s0', address: '192.168.1.110'),
        LanInterfaceCandidate(name: 'enp3s0', address: '192.168.1.109'),
        LanInterfaceCandidate(name: 'tailscale0', address: '100.101.1.2'),
        LanInterfaceCandidate(name: 'enp3s0', address: '169.254.10.20'),
      ]);

      expect(interfaces.map((interface) => interface.address), [
        '192.168.1.110',
        '192.168.1.109',
      ]);
      expect(interfaces.first.kind, LanInterfaceKind.wifi);
      expect(interfaces.first.isRecommended, isTrue);
      expect(interfaces.first.label, 'Wi-Fi · 192.168.1.110');
      expect(interfaces.last.label, 'Ethernet · 192.168.1.109');
      expect(interfaces.last.isRecommended, isFalse);
    });

    test('deduplicates addresses and ranks 192.168 before 10.x', () {
      final interfaces = LanInterfaceDiscovery.candidates(const [
        LanInterfaceCandidate(name: 'enp3s0', address: '10.0.0.5'),
        LanInterfaceCandidate(name: 'wlp2s0', address: '192.168.0.20'),
        LanInterfaceCandidate(name: 'wlp2s0', address: '192.168.0.20'),
      ]);
      expect(interfaces, hasLength(2));
      expect(interfaces.first.address, '192.168.0.20');
      expect(interfaces.last.isRecommended, isFalse);
    });

    test('handles Windows-style interface names', () {
      final interfaces = LanInterfaceDiscovery.candidates(const [
        LanInterfaceCandidate(name: 'Wi-Fi', address: '192.168.1.50'),
        LanInterfaceCandidate(name: 'Ethernet 2', address: '192.168.1.51'),
        LanInterfaceCandidate(
          name: 'Loopback Pseudo-Interface 1',
          address: '127.0.0.1',
        ),
      ]);
      expect(interfaces, hasLength(2));
      expect(interfaces.first.kind, LanInterfaceKind.wifi);
      expect(interfaces.last.kind, LanInterfaceKind.ethernet);
    });

    test('detects interfaces that share a /24 subnet', () {
      expect(
        LanInterfaceDiscovery.sharesSubnet24('192.168.1.109', '192.168.1.110'),
        isTrue,
      );
      expect(
        LanInterfaceDiscovery.sharesSubnet24('192.168.1.109', '192.168.2.110'),
        isFalse,
      );
      expect(
        LanInterfaceDiscovery.sharesSubnet24('192.168.1', '192.168.1.110'),
        isFalse,
      );
      expect(
        LanInterfaceDiscovery.sharesSubnet24('not-an-ip', '192.168.1.110'),
        isFalse,
      );
    });

    test('returns an empty list when discovery fails', () async {
      final interfaces = await LanInterfaceDiscovery.discover(
        list: () async => throw const SocketException('no network'),
      );
      expect(interfaces, isEmpty);
    });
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
