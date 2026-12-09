import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:andillo/features/mobile/data/lan_interfaces.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Default port for the read-only LAN card browser.
const defaultMobileCardServerPort = 8642;

/// Builds the current mobile browser HTML for one request.
typedef CardHtmlBuilder = Future<String> Function();

/// Test seam so unit/widget tests can bind to loopback and use a fixed token.
typedef MobileCardServerFactory = MobileCardServer Function({
  required CardHtmlBuilder html,
  required int port,
  InternetAddress? bindAddress,
  String? token,
  Future<List<LanAddress>> Function()? lanInterfaces,
});

final Provider<MobileCardServerFactory> mobileCardServerFactoryProvider =
    Provider<MobileCardServerFactory>(
      (ref) =>
          ({required html, required port, bindAddress, token, lanInterfaces}) =>
              MobileCardServer(
                html: html,
                port: port,
                bindAddress: bindAddress,
                token: token,
                lanInterfaces: lanInterfaces,
              ),
    );

class MobileCardServerException implements Exception {
  const MobileCardServerException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// One phone-reachable link with its interface label.
class MobileServerUrl {
  const MobileServerUrl({
    required this.uri,
    required this.label,
    required this.address,
    this.isRecommended = false,
  });

  final Uri uri;
  final String label;
  final String address;
  final bool isRecommended;
}

/// Live request counters so the desktop can confirm the phone reached it.
class MobileCardServerStats {
  const MobileCardServerStats({
    this.requestCount = 0,
    this.lastRequestAt,
    this.lastRequestIp,
    this.lastRequestPath,
  });

  final int requestCount;
  final DateTime? lastRequestAt;
  final String? lastRequestIp;
  final String? lastRequestPath;

  bool get hasRequest => requestCount > 0;

  MobileCardServerStats record({
    required DateTime at,
    required String? ip,
    required String path,
  }) {
    return MobileCardServerStats(
      requestCount: requestCount + 1,
      lastRequestAt: at,
      lastRequestIp: ip,
      lastRequestPath: path,
    );
  }
}

class MobileCardServerInfo {
  const MobileCardServerInfo({
    required this.port,
    required this.token,
    required this.lanLinks,
    required this.localUrl,
    required this.bindAddress,
  });

  final int port;
  final String token;
  final List<MobileServerUrl> lanLinks;
  final Uri localUrl;

  /// Address the server is bound to (`0.0.0.0` means every interface).
  final String bindAddress;

  List<Uri> get lanUrls => [for (final link in lanLinks) link.uri];

  /// Best URL to show first: a LAN address when one exists, otherwise loopback.
  Uri get primaryUrl => lanLinks.isEmpty ? localUrl : lanLinks.first.uri;

  /// Best interface label, e.g. `Wi-Fi · 192.168.1.110`.
  String? get primaryLabel => lanLinks.isEmpty ? null : lanLinks.first.label;

  /// Token-free endpoint for a quick "can the phone reach me?" check.
  Uri get healthUrl {
    final host = lanLinks.isEmpty ? localUrl.host : lanLinks.first.address;
    return Uri(scheme: 'http', host: host, port: port, path: '/health');
  }
}

/// Minimal read-only HTTP server for the phone card browser.
///
/// Every route is gated by a random token in the first path segment. The HTML
/// is generated on demand through [html], so the server always reflects the
/// current deck while remaining strictly read-only.
class MobileCardServer {
  MobileCardServer({
    required this.html,
    this.port = defaultMobileCardServerPort,
    InternetAddress? bindAddress,
    String? token,
    Future<List<LanAddress>> Function()? lanInterfaces,
    Future<Uint8List> Function()? iconLoader,
  }) : _bindAddress = bindAddress ?? InternetAddress.anyIPv4,
       _token = token ?? generateToken(),
       _lanInterfaces = lanInterfaces ?? LanInterfaceDiscovery.discover,
       _iconLoader = iconLoader ?? _loadBundledIcon;

  final CardHtmlBuilder html;
  final int port;
  final InternetAddress _bindAddress;
  final String _token;
  final Future<List<LanAddress>> Function() _lanInterfaces;
  final Future<Uint8List> Function() _iconLoader;

  HttpServer? _server;
  MobileCardServerInfo? _info;
  Uint8List? _iconCache;
  MobileCardServerStats _stats = const MobileCardServerStats();

  bool get isRunning => _server != null;

  MobileCardServerInfo? get info => _info;

  MobileCardServerStats get stats => _stats;

  String get token => _token;

  Future<MobileCardServerInfo> start() async {
    final existing = _info;
    if (existing != null) {
      return existing;
    }
    try {
      final server = await HttpServer.bind(_bindAddress, port);
      try {
        server.autoCompress = true;
        final interfaces = await _lanInterfaces();
        final bindAddress = _bindAddress.address;
        final info = MobileCardServerInfo(
          port: server.port,
          token: _token,
          bindAddress: bindAddress,
          lanLinks: [
            for (final interface in interfaces)
              MobileServerUrl(
                uri: urlFor(
                  host: interface.address,
                  port: server.port,
                  token: _token,
                ),
                label: interface.label,
                address: interface.address,
                isRecommended: interface.isRecommended,
              ),
          ],
          localUrl: urlFor(
            host: _localHost(bindAddress),
            port: server.port,
            token: _token,
          ),
        );
        _server = server;
        _info = info;
        _stats = const MobileCardServerStats();
        server.listen(
          (request) => unawaited(_handle(request)),
          onError: (Object error, StackTrace stackTrace) {
            // A single broken client connection must not tear down the server.
          },
        );
        return info;
      } on Object {
        await server.close(force: true);
        rethrow;
      }
    } on SocketException catch (error) {
      throw MobileCardServerException(
        'Could not bind to ${_bindAddress.address}:$port (${error.message})',
      );
    }
  }

  Future<void> stop() async {
    final server = _server;
    _server = null;
    _info = null;
    await server?.close(force: true);
  }

  Future<void> dispose() => stop();

  Future<void> _handle(HttpRequest request) async {
    final response = request.response;
    _stats = _stats.record(
      at: DateTime.now(),
      ip: request.connectionInfo?.remoteAddress.address,
      path: request.uri.path,
    );
    try {
      _securityHeaders(response);
      final segments = request.uri.pathSegments;
      if (segments.length == 1 && segments.first == 'health') {
        await _servePublicHealth(request, response);
        return;
      }
      final candidate = segments.isEmpty ? null : segments.first;
      if (!_tokenMatches(candidate)) {
        await _notFound(response);
        return;
      }
      if (request.method != 'GET' && request.method != 'HEAD') {
        response.statusCode = HttpStatus.methodNotAllowed;
        response.headers.set(HttpHeaders.allowHeader, 'GET, HEAD');
        await response.close();
        return;
      }
      if (segments.length == 1 && !request.uri.path.endsWith('/')) {
        response.statusCode = HttpStatus.permanentRedirect;
        response.headers.set(HttpHeaders.locationHeader, '/$_token/');
        await response.close();
        return;
      }
      final rest = segments.skip(1).join('/');
      switch (rest) {
        case '':
          await _serveHtml(request, response);
        case 'health':
          await _serveHealth(request, response);
        case 'manifest.webmanifest':
          await _serveText(
            request,
            response,
            _manifest(),
            contentType: ContentType(
              'application',
              'manifest+json',
              charset: 'utf-8',
            ),
            cacheControl: 'no-cache',
          );
        case 'sw.js':
          await _serveText(
            request,
            response,
            _serviceWorker(),
            contentType: ContentType('text', 'javascript', charset: 'utf-8'),
            cacheControl: 'no-cache',
          );
        case 'icon-512.png':
          await _serveIcon(request, response);
        default:
          await _notFound(response);
      }
    } on Object {
      // Keep the server alive even if one request fails mid-flight.
      try {
        response.statusCode = HttpStatus.internalServerError;
        await response.close();
      } on Object {
        // Response already closed.
      }
    }
  }

  Future<void> _serveHtml(HttpRequest request, HttpResponse response) async {
    final body = await html();
    response.headers.contentType = ContentType.html;
    response.headers.set(HttpHeaders.cacheControlHeader, 'no-cache');
    await _write(request, response, utf8.encode(body));
  }

  /// Token-free reachability probe: `http://<lan-ip>:<port>/health`.
  Future<void> _servePublicHealth(
    HttpRequest request,
    HttpResponse response,
  ) async {
    if (request.method != 'GET' && request.method != 'HEAD') {
      response.statusCode = HttpStatus.methodNotAllowed;
      response.headers.set(HttpHeaders.allowHeader, 'GET, HEAD');
      await response.close();
      return;
    }
    await _serveJson(request, response, {
      'status': 'ok',
      'app': 'andillo',
      'message': 'Andillo is reachable from this device.',
    });
  }

  /// Token-gated diagnostics for the desktop UI.
  Future<void> _serveHealth(HttpRequest request, HttpResponse response) async {
    final info = _info;
    final stats = _stats;
    await _serveJson(request, response, {
      'status': 'ok',
      'app': 'andillo',
      'port': info?.port ?? port,
      'bindAddress': info?.bindAddress ?? _bindAddress.address,
      'recommendedUrl': info?.primaryUrl.toString(),
      'recommendedInterface': info?.primaryLabel,
      'requestCount': stats.requestCount,
      'lastRequestAt': stats.lastRequestAt?.toIso8601String(),
      'lastRequestIp': stats.lastRequestIp,
      'lastRequestPath': stats.lastRequestPath,
    });
  }

  Future<void> _serveJson(
    HttpRequest request,
    HttpResponse response,
    Map<String, Object?> payload,
  ) async {
    response.headers.contentType = ContentType(
      'application',
      'json',
      charset: 'utf-8',
    );
    response.headers.set(HttpHeaders.cacheControlHeader, 'no-cache');
    await _write(request, response, utf8.encode(jsonEncode(payload)));
  }

  Future<void> _serveText(
    HttpRequest request,
    HttpResponse response,
    String body, {
    required ContentType contentType,
    required String cacheControl,
  }) async {
    response.headers.contentType = contentType;
    response.headers.set(HttpHeaders.cacheControlHeader, cacheControl);
    await _write(request, response, utf8.encode(body));
  }

  Future<void> _serveIcon(HttpRequest request, HttpResponse response) async {
    var bytes = _iconCache;
    if (bytes == null) {
      try {
        bytes = await _iconLoader();
        _iconCache = bytes;
      } on Object {
        await _notFound(response);
        return;
      }
    }
    response.headers.contentType = ContentType('image', 'png');
    response.headers.set(
      HttpHeaders.cacheControlHeader,
      'public, max-age=31536000, immutable',
    );
    await _write(request, response, bytes);
  }

  Future<void> _write(
    HttpRequest request,
    HttpResponse response,
    List<int> bytes,
  ) async {
    response.headers.contentLength = bytes.length;
    if (request.method != 'HEAD') {
      response.add(bytes);
    }
    await response.close();
  }

  Future<void> _notFound(HttpResponse response) async {
    final body = utf8.encode('Not found');
    response.statusCode = HttpStatus.notFound;
    response.headers.contentType = ContentType.text;
    response.headers.contentLength = body.length;
    response.add(body);
    await response.close();
  }

  static void _securityHeaders(HttpResponse response) {
    response.headers.set('X-Content-Type-Options', 'nosniff');
    response.headers.set('Referrer-Policy', 'no-referrer');
    response.headers.set('X-Frame-Options', 'DENY');
  }

  bool _tokenMatches(String? candidate) {
    if (candidate == null || candidate.length != _token.length) {
      return false;
    }
    var difference = 0;
    for (var index = 0; index < _token.length; index++) {
      difference |= candidate.codeUnitAt(index) ^ _token.codeUnitAt(index);
    }
    return difference == 0;
  }

  String _manifest() {
    return jsonEncode({
      'name': 'Andillo cards',
      'short_name': 'Andillo',
      'description': 'Read-only Andillo card browser',
      'id': '/$_token/',
      'start_url': '/$_token/',
      'scope': '/$_token/',
      'display': 'standalone',
      'orientation': 'portrait',
      'background_color': '#07120c',
      'theme_color': '#07120c',
      'icons': [
        {
          'src': '/$_token/icon-512.png',
          'sizes': '512x512',
          'type': 'image/png',
          'purpose': 'any',
        },
      ],
    });
  }

  String _serviceWorker() {
    return '''
const CACHE = 'andillo-$_token-v1';
const SHELL = ['./', 'manifest.webmanifest'];
self.addEventListener('install', (event) => {
  event.waitUntil(
    caches.open(CACHE).then((cache) => cache.addAll(SHELL)).then(() => self.skipWaiting())
  );
});
self.addEventListener('activate', (event) => {
  event.waitUntil(
    caches.keys().then((keys) => Promise.all(
      keys.filter((key) => key !== CACHE).map((key) => caches.delete(key))
    )).then(() => self.clients.claim())
  );
});
self.addEventListener('fetch', (event) => {
  if (event.request.method !== 'GET') return;
  event.respondWith((async () => {
    if (event.request.mode === 'navigate') {
      try {
        const response = await fetch(event.request);
        const cache = await caches.open(CACHE);
        cache.put('./', response.clone());
        return response;
      } catch (error) {
        const cached = await caches.match('./');
        return cached || Response.error();
      }
    }
    const cached = await caches.match(event.request);
    if (cached) return cached;
    const response = await fetch(event.request);
    const cache = await caches.open(CACHE);
    cache.put(event.request, response.clone());
    return response;
  })());
});
''';
  }

  static String generateToken([Random? random]) {
    final source = random ?? Random.secure();
    final bytes = List<int>.generate(18, (_) => source.nextInt(256));
    return base64UrlEncode(bytes).replaceAll('=', '');
  }

  static Uri urlFor({
    required String host,
    required int port,
    required String token,
  }) {
    return Uri(scheme: 'http', host: host, port: port, path: '/$token/');
  }

  /// When bound to a specific LAN address, "this computer" is that address;
  /// otherwise loopback still reaches an `anyIPv4` listener.
  static String _localHost(String bindAddress) {
    if (bindAddress == InternetAddress.anyIPv4.address ||
        bindAddress == InternetAddress.loopbackIPv4.address) {
      return InternetAddress.loopbackIPv4.address;
    }
    return bindAddress;
  }

  static Future<Uint8List> _loadBundledIcon() async {
    final data = await rootBundle.load('assets/images/app_icon.png');
    return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
  }
}
