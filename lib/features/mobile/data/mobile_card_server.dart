import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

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
});

final Provider<MobileCardServerFactory> mobileCardServerFactoryProvider =
    Provider<MobileCardServerFactory>(
      (ref) =>
          ({required html, required port, bindAddress, token}) =>
              MobileCardServer(
                html: html,
                port: port,
                bindAddress: bindAddress,
                token: token,
              ),
    );

class MobileCardServerException implements Exception {
  const MobileCardServerException(this.message);

  final String message;

  @override
  String toString() => message;
}

class MobileCardServerInfo {
  const MobileCardServerInfo({
    required this.port,
    required this.token,
    required this.lanUrls,
    required this.localUrl,
  });

  final int port;
  final String token;
  final List<Uri> lanUrls;
  final Uri localUrl;

  /// Best URL to show first: a LAN address when one exists, otherwise loopback.
  Uri get primaryUrl => lanUrls.isEmpty ? localUrl : lanUrls.first;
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
    Future<List<InternetAddress>> Function()? interfaces,
    Future<Uint8List> Function()? iconLoader,
  }) : _bindAddress = bindAddress ?? InternetAddress.anyIPv4,
       _token = token ?? generateToken(),
       _interfaces = interfaces ?? _defaultInterfaces,
       _iconLoader = iconLoader ?? _loadBundledIcon;

  final CardHtmlBuilder html;
  final int port;
  final InternetAddress _bindAddress;
  final String _token;
  final Future<List<InternetAddress>> Function() _interfaces;
  final Future<Uint8List> Function() _iconLoader;

  HttpServer? _server;
  MobileCardServerInfo? _info;
  Uint8List? _iconCache;

  bool get isRunning => _server != null;

  MobileCardServerInfo? get info => _info;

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
        final addresses = await _interfaces();
        final info = MobileCardServerInfo(
          port: server.port,
          token: _token,
          lanUrls: _lanUrls(addresses, server.port, _token),
          localUrl: urlFor(
            host: InternetAddress.loopbackIPv4.address,
            port: server.port,
            token: _token,
          ),
        );
        _server = server;
        _info = info;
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
    try {
      _securityHeaders(response);
      final segments = request.uri.pathSegments;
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

  static Future<List<InternetAddress>> _defaultInterfaces() async {
    try {
      final interfaces = await NetworkInterface.list(
        type: InternetAddressType.IPv4,
      );
      return [
        for (final interface in interfaces)
          ...interface.addresses.where(
            (address) =>
                address.type == InternetAddressType.IPv4 &&
                !address.isLoopback &&
                !address.address.startsWith('169.254.'),
          ),
      ];
    } on Object {
      return const [];
    }
  }

  static List<Uri> _lanUrls(
    List<InternetAddress> addresses,
    int port,
    String token,
  ) {
    final seen = <String>{};
    final usable =
        addresses
            .where(
              (address) =>
                  address.type == InternetAddressType.IPv4 &&
                  !address.isLoopback &&
                  !address.address.startsWith('169.254.'),
            )
            .toList()
          ..sort((left, right) => _rank(left).compareTo(_rank(right)));
    return [
      for (final address in usable)
        if (seen.add(address.address))
          urlFor(host: address.address, port: port, token: token),
    ];
  }

  /// Prefer common home/office LAN ranges over VPN/docker interfaces.
  static int _rank(InternetAddress address) {
    final value = address.address;
    if (value.startsWith('192.168.')) {
      return 0;
    }
    if (value.startsWith('10.')) {
      return 1;
    }
    if (value.startsWith('172.')) {
      final parts = value.split('.');
      final second = parts.length > 1 ? int.tryParse(parts[1]) : null;
      if (second != null && second >= 16 && second <= 31) {
        return 2;
      }
    }
    return 3;
  }

  static Future<Uint8List> _loadBundledIcon() async {
    final data = await rootBundle.load('assets/images/app_icon.png');
    return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
  }
}
