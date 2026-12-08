import 'dart:convert';
import 'dart:io';

import 'package:andillo/features/settings/data/update_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import '../helpers/mock_http_server.dart';

void main() {
  test('compares dotted versions', () {
    expect(UpdateService.isNewer('1.2.3', '1.2.2'), isTrue);
    expect(UpdateService.isNewer('1.3.0', '1.2.9'), isTrue);
    expect(UpdateService.isNewer('2.0.0', '1.99.99'), isTrue);
    expect(UpdateService.isNewer('v1.2.2', '1.2.2'), isFalse);
    expect(UpdateService.isNewer('1.2.10', '1.2.9'), isTrue);
    expect(UpdateService.isNewer('garbage', '1.0.0'), isFalse);
  });

  test('detects a newer GitHub release', () async {
    final server = await MockHttpServer.start((request) async {
      await MockHttpServer.respondJson(request, {
        'tag_name': 'v1.3.0',
        'name': 'Andillo 1.3.0',
        'html_url': 'https://github.com/kmk00/Andillo/releases/tag/v1.3.0',
        'published_at': '2026-12-01T10:00:00Z',
      });
    });
    addTearDown(server.close);
    final service = UpdateService(
      client: http.Client(),
      releasesUrl: '${server.baseUri}/releases/latest',
      currentVersion: '1.2.2',
    );

    final result = await service.check();
    expect(result.hasError, isFalse);
    expect(result.latestVersion, '1.3.0');
    expect(result.updateAvailable, isTrue);
    expect(result.releaseUrl, contains('releases/tag/v1.3.0'));
    expect(result.publishedAt, DateTime.utc(2026, 12, 1, 10));
  });

  test('reports up-to-date releases and HTTP errors', () async {
    final server = await MockHttpServer.start((request) async {
      if (request.uri.path.contains('error')) {
        request.response.statusCode = HttpStatus.internalServerError;
        await request.response.close();
        return;
      }
      await MockHttpServer.respondJson(request, {
        'tag_name': 'v1.2.2',
        'name': 'Andillo 1.2.2',
        'html_url': 'https://example.invalid/1.2.2',
      });
    });
    addTearDown(server.close);
    final ok = await UpdateService(
      client: http.Client(),
      releasesUrl: '${server.baseUri}/latest',
      currentVersion: '1.2.2',
    ).check();
    expect(ok.updateAvailable, isFalse);
    expect(ok.latestVersion, '1.2.2');

    final failed = await UpdateService(
      client: http.Client(),
      releasesUrl: '${server.baseUri}/error',
      currentVersion: '1.2.2',
    ).check();
    expect(failed.hasError, isTrue);
    expect(failed.error, contains('500'));
  });

  test('decodes a GitHub-shaped payload without whitespace drift', () {
    final payload = jsonDecode(
      '{"tag_name":"v2.0.0","html_url":"https://x"}',
    ) as Map<String, dynamic>;
    expect(payload['tag_name'], 'v2.0.0');
  });
}
