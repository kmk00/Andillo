import 'dart:async';
import 'dart:convert';
import 'dart:io';

/// Minimal loopback HTTP server for AI/AniList contract tests.
class MockHttpServer {
  MockHttpServer._(this._server);

  final HttpServer _server;

  Uri get baseUri =>
      Uri.parse('http://${_server.address.address}:${_server.port}');

  int get port => _server.port;

  static Future<MockHttpServer> start(
    FutureOr<void> Function(HttpRequest request) handler,
  ) async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) async {
      try {
        await handler(request);
      } on Object catch (error) {
        try {
          request.response.statusCode = HttpStatus.internalServerError;
          request.response.write('$error');
          await request.response.close();
        } on Object {
          // Client may already be gone.
        }
      }
    });
    return MockHttpServer._(server);
  }

  static Future<void> respondJson(
    HttpRequest request,
    Object body, {
    int status = HttpStatus.ok,
  }) async {
    request.response
      ..statusCode = status
      ..headers.contentType = ContentType.json
      ..write(jsonEncode(body));
    await request.response.close();
  }

  static Future<void> respondSse(HttpRequest request, String body) async {
    request.response
      ..statusCode = HttpStatus.ok
      ..headers.contentType = ContentType(
        'text',
        'event-stream',
        charset: 'utf-8',
      )
      ..write(body);
    await request.response.close();
  }

  Future<void> close() => _server.close(force: true);
}
