import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:andillo/core/settings/secret_store.dart';
import 'package:andillo/core/settings/settings_repository.dart';
import 'package:andillo/features/settings/data/backup_service.dart';
import 'package:andillo/features/sync/data/cloud_sync_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;

final Provider<WebDavSyncService> webDavSyncServiceProvider =
    Provider<WebDavSyncService>((ref) {
      final service = WebDavSyncService(
        backups: ref.watch(backupServiceProvider),
        settings: ref.watch(settingsRepositoryProvider),
        secrets: ref.watch(secretStoreProvider),
      );
      ref.onDispose(service.close);
      return service;
    });

const webDavServerUrlKey = 'sync.webdav.url';
const webDavRemotePathKey = 'sync.webdav.path';
const webDavUsernameKey = 'sync.webdav.username';
const webDavPasswordSecretKey = 'sync.webdav.password';
const _webDavLastUploadKey = 'sync.webdav.lastUploadAt';

const _propfindXml =
    '<?xml version="1.0" encoding="utf-8"?> '
    '<d:propfind xmlns:d="DAV:"> '
    '<d:prop><d:getcontentlength/><d:getlastmodified/></d:prop> '
    '</d:propfind>';

class WebDavException implements Exception {
  const WebDavException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

class WebDavSecurityException extends WebDavException {
  const WebDavSecurityException(super.message);
}

class WebDavConfig {
  const WebDavConfig({
    required this.serverUrl,
    required this.remotePath,
    required this.username,
    required this.hasPassword,
  });

  final String serverUrl;
  final String remotePath;
  final String username;
  final bool hasPassword;

  bool get configured => serverUrl.trim().isNotEmpty;
}

class WebDavConnectionResult {
  const WebDavConnectionResult({
    required this.pathExists,
    required this.statusCode,
  });

  final bool pathExists;
  final int statusCode;
}

class WebDavStatus {
  const WebDavStatus({
    required this.config,
    required this.remoteExists,
    required this.remoteSize,
    required this.remoteUpdatedAt,
    required this.localUpdatedAt,
    required this.lastUploadAt,
    this.error,
  });

  final WebDavConfig config;
  final bool remoteExists;
  final int? remoteSize;
  final DateTime? remoteUpdatedAt;
  final DateTime? localUpdatedAt;
  final DateTime? lastUploadAt;
  final String? error;

  bool get configured => config.configured;
  bool get hasPassword => config.hasPassword;
  bool get hasRemote => remoteExists;

  bool get localIsNewer {
    final remote = remoteUpdatedAt;
    final local = localUpdatedAt;
    if (!remoteExists) {
      return true;
    }
    if (remote == null || local == null) {
      return false;
    }
    return local.isAfter(remote);
  }
}

class _RemoteMetadata {
  const _RemoteMetadata({this.size, this.modified});

  final int? size;
  final DateTime? modified;
}

/// Snapshot sync over WebDAV (Nextcloud, ownCloud, generic DAV servers).
///
/// Upload creates a complete [BackupService] snapshot and PUTs it at
/// `serverUrl/remotePath/sync.filename`. Restore downloads that snapshot and
/// stages it through [BackupService.stageRestore] for the next app start.
///
/// This is deliberately a whole-snapshot sync. It does not merge concurrent
/// edits or provide incremental uploads.
class WebDavSyncService {
  WebDavSyncService({
    required this.backups,
    required this.settings,
    required this.secrets,
    http.Client? client,
    this._timeout = const Duration(seconds: 30),
  }) : _client = client ?? http.Client();

  final BackupService backups;
  final SettingsRepository settings;
  final SecretStore secrets;
  final http.Client _client;
  final Duration _timeout;

  void close() => _client.close();

  Future<WebDavConfig> config() async {
    final serverUrl = await settings.getString(webDavServerUrlKey) ?? '';
    final remotePath = await settings.getString(webDavRemotePathKey) ?? '';
    final username = await settings.getString(webDavUsernameKey) ?? '';
    final password = await secrets.read(webDavPasswordSecretKey);
    return WebDavConfig(
      serverUrl: serverUrl,
      remotePath: remotePath,
      username: username,
      hasPassword: password != null && password.isNotEmpty,
    );
  }

  /// Saves non-secret fields to SQLite and the password to the keychain.
  ///
  /// An empty [password] leaves the existing stored password untouched; use
  /// [clearPassword] to remove it.
  Future<void> saveConfig({
    required String serverUrl,
    required String remotePath,
    required String username,
    String? password,
  }) async {
    final cleanUrl = validateServerUrl(serverUrl);
    final cleanPath = _cleanRemotePath(remotePath);
    await _setOrRemove(webDavServerUrlKey, cleanUrl);
    await _setOrRemove(webDavRemotePathKey, cleanPath);
    await _setOrRemove(webDavUsernameKey, username.trim());
    if (password != null && password.isNotEmpty) {
      await secrets.write(webDavPasswordSecretKey, password);
    }
  }

  Future<void> clearPassword() => secrets.delete(webDavPasswordSecretKey);

  static String validateServerUrl(String value) {
    final trimmed = value.trim();
    final uri = Uri.tryParse(trimmed);
    if (uri == null ||
        !uri.hasScheme ||
        uri.host.isEmpty ||
        (uri.scheme != 'http' && uri.scheme != 'https')) {
      throw const WebDavException(
        'Enter a valid http:// or https:// WebDAV server URL.',
      );
    }
    if (uri.userInfo.isNotEmpty) {
      throw const WebDavException(
        'Put WebDAV credentials in the username and password fields, not in '
        'the server URL.',
      );
    }
    if (uri.scheme == 'http' && !isLoopbackHost(uri.host)) {
      throw const WebDavSecurityException(
        'Plain HTTP is only allowed for localhost. Use HTTPS for remote servers.',
      );
    }
    return trimmed;
  }

  static bool isLoopbackHost(String host) {
    final normalized = host.toLowerCase();
    return normalized == 'localhost' ||
        normalized == '127.0.0.1' ||
        normalized == '::1' ||
        normalized == '[::1]' ||
        normalized.endsWith('.localhost');
  }

  /// True when the URL uses plain HTTP to a non-loopback host.
  static bool isInsecureUrl(String value) {
    final uri = Uri.tryParse(value.trim());
    if (uri == null || uri.scheme != 'http' || uri.host.isEmpty) {
      return false;
    }
    return !isLoopbackHost(uri.host);
  }

  Future<WebDavConnectionResult> testConnection() async {
    final cfg = await _requireConfig();
    final uri = _collectionUri(cfg);
    final headers = await _authHeaders(cfg);
    headers.addAll(_propfindHeaders);
    final response = await _send('PROPFIND', uri, headers: headers);
    if (_isAuthFailure(response.statusCode)) {
      throw _authException(response.statusCode);
    }
    if (response.statusCode == HttpStatus.notFound ||
        response.statusCode == HttpStatus.gone) {
      return WebDavConnectionResult(
        pathExists: false,
        statusCode: response.statusCode,
      );
    }
    if (response.statusCode == HttpStatus.multiStatus ||
        response.statusCode == HttpStatus.ok) {
      return WebDavConnectionResult(
        pathExists: true,
        statusCode: response.statusCode,
      );
    }
    if (response.statusCode == HttpStatus.methodNotAllowed ||
        response.statusCode == HttpStatus.notImplemented) {
      final head = await _head(cfg);
      if (_isAuthFailure(head.statusCode)) {
        throw _authException(head.statusCode);
      }
      if (head.statusCode == HttpStatus.notFound ||
          head.statusCode == HttpStatus.gone) {
        return WebDavConnectionResult(
          pathExists: false,
          statusCode: head.statusCode,
        );
      }
      if (head.statusCode >= 200 && head.statusCode < 300) {
        return WebDavConnectionResult(
          pathExists: true,
          statusCode: head.statusCode,
        );
      }
      throw _statusException(head.statusCode);
    }
    throw _statusException(response.statusCode);
  }

  Future<WebDavStatus> status() async {
    final cfg = await config();
    final local = File(backups.databasePath);
    final lastUploadRaw = await settings.getString(_webDavLastUploadKey);
    final lastUpload = lastUploadRaw == null
        ? null
        : DateTime.tryParse(lastUploadRaw);
    final localUpdated = local.existsSync() ? local.lastModifiedSync() : null;
    if (!cfg.configured) {
      return WebDavStatus(
        config: cfg,
        remoteExists: false,
        remoteSize: null,
        remoteUpdatedAt: null,
        localUpdatedAt: localUpdated,
        lastUploadAt: lastUpload,
      );
    }
    try {
      final metadata = await _remoteMetadata(cfg);
      return WebDavStatus(
        config: cfg,
        remoteExists: metadata != null,
        remoteSize: metadata?.size,
        remoteUpdatedAt: metadata?.modified,
        localUpdatedAt: localUpdated,
        lastUploadAt: lastUpload,
      );
    } on WebDavException catch (error) {
      return WebDavStatus(
        config: cfg,
        remoteExists: false,
        remoteSize: null,
        remoteUpdatedAt: null,
        localUpdatedAt: localUpdated,
        lastUploadAt: lastUpload,
        error: error.message,
      );
    }
  }

  Future<BackupResult> upload() async {
    final cfg = await _requireConfig();
    final result = await backups.create();
    final headers = await _authHeaders(cfg);
    headers['Content-Type'] = 'application/zip';
    final response = await _send(
      'PUT',
      await _fileUri(cfg),
      headers: headers,
      body: await result.file.readAsBytes(),
    );
    if (_isAuthFailure(response.statusCode)) {
      throw _authException(response.statusCode);
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw _statusException(response.statusCode);
    }
    await settings.setString(
      _webDavLastUploadKey,
      DateTime.now().toIso8601String(),
    );
    return result;
  }

  /// Downloads the remote snapshot into the local backups folder.
  Future<File> download() async {
    final cfg = await _requireConfig();
    final response = await _send(
      'GET',
      await _fileUri(cfg),
      headers: await _authHeaders(cfg),
    );
    if (_isAuthFailure(response.statusCode)) {
      throw _authException(response.statusCode);
    }
    if (response.statusCode == HttpStatus.notFound ||
        response.statusCode == HttpStatus.gone) {
      throw const WebDavException(
        'No cloud snapshot found on the WebDAV server.',
        statusCode: HttpStatus.notFound,
      );
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw _statusException(response.statusCode);
    }
    if (response.bodyBytes.isEmpty) {
      throw const WebDavException('The downloaded WebDAV snapshot is empty.');
    }
    final local = File(
      p.join(
        backups.supportDirectory.path,
        'backups',
        'andillo-webdav-${DateTime.now().millisecondsSinceEpoch}.zip',
      ),
    );
    await local.parent.create(recursive: true);
    await local.writeAsBytes(response.bodyBytes);
    return local;
  }

  /// Downloads the remote snapshot and stages it for the next application start.
  Future<File> stageRestore() async {
    final local = await download();
    await backups.stageRestore(local);
    return local;
  }

  Future<WebDavConfig> _requireConfig() async {
    final cfg = await config();
    if (!cfg.configured) {
      throw const WebDavException('WebDAV server URL is not configured.');
    }
    return cfg;
  }

  Future<Map<String, String>> _authHeaders(WebDavConfig cfg) async {
    final password = await secrets.read(webDavPasswordSecretKey) ?? '';
    final headers = <String, String>{
      'User-Agent': 'Andillo WebDAV sync',
      'Accept': '*/*',
    };
    if (cfg.username.isNotEmpty || password.isNotEmpty) {
      final token = base64Encode(utf8.encode('${cfg.username}:$password'));
      headers['Authorization'] = 'Basic $token';
    }
    return headers;
  }

  static const _propfindHeaders = <String, String>{
    'Depth': '0',
    'Content-Type': 'application/xml; charset=utf-8',
  };

  Future<_RemoteMetadata?> _remoteMetadata(WebDavConfig cfg) async {
    final uri = await _fileUri(cfg);
    final headers = await _authHeaders(cfg);
    headers.addAll(_propfindHeaders);
    final response = await _send(
      'PROPFIND',
      uri,
      headers: headers,
      body: utf8.encode(_propfindXml),
    );
    if (_isAuthFailure(response.statusCode)) {
      throw _authException(response.statusCode);
    }
    if (response.statusCode == HttpStatus.notFound ||
        response.statusCode == HttpStatus.gone) {
      return null;
    }
    if (response.statusCode == HttpStatus.multiStatus ||
        response.statusCode == HttpStatus.ok) {
      final metadata = _parseMultiStatus(response.body);
      if (metadata != null) {
        return metadata;
      }
      if (response.statusCode == HttpStatus.multiStatus) {
        return const _RemoteMetadata();
      }
    }
    if (response.statusCode == HttpStatus.methodNotAllowed ||
        response.statusCode == HttpStatus.notImplemented) {
      return await _headMetadata(cfg);
    }
    throw _statusException(response.statusCode);
  }

  Future<_RemoteMetadata?> _headMetadata(WebDavConfig cfg) async {
    final response = await _head(cfg);
    if (_isAuthFailure(response.statusCode)) {
      throw _authException(response.statusCode);
    }
    if (response.statusCode == HttpStatus.notFound ||
        response.statusCode == HttpStatus.gone) {
      return null;
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw _statusException(response.statusCode);
    }
    final size = int.tryParse(response.headers['content-length'] ?? '');
    final modified = _parseHttpDate(response.headers['last-modified']);
    return _RemoteMetadata(size: size, modified: modified);
  }

  Future<http.Response> _head(WebDavConfig cfg) async {
    final headers = await _authHeaders(cfg);
    return await _send('HEAD', await _fileUri(cfg), headers: headers);
  }

  Uri _collectionUri(WebDavConfig cfg) => _uri(cfg);

  Future<Uri> _fileUri(WebDavConfig cfg) async {
    return _uri(cfg, fileName: await _syncFileName());
  }

  Future<String> _syncFileName() async {
    final value = await settings.getString(syncFileNameSettingKey);
    if (value == null || value.trim().isEmpty) {
      return defaultSyncFileName;
    }
    return value.trim();
  }

  Uri _uri(WebDavConfig cfg, {String? fileName}) {
    final base = Uri.parse(cfg.serverUrl);
    final segments = <String>[
      ...base.pathSegments.where((segment) => segment.isNotEmpty),
      ...cfg.remotePath
          .split('/')
          .map((segment) => segment.trim())
          .where((segment) => segment.isNotEmpty),
      ?fileName,
    ];
    return base.replace(pathSegments: segments);
  }

  Future<http.Response> _send(
    String method,
    Uri uri, {
    Map<String, String>? headers,
    List<int>? body,
  }) async {
    try {
      final request = http.Request(method, uri)..followRedirects = true;
      if (headers != null) {
        request.headers.addAll(headers);
      }
      if (body != null) {
        request.bodyBytes = body;
      }
      final streamed = await _client.send(request).timeout(_timeout);
      return await http.Response.fromStream(streamed).timeout(_timeout);
    } on TimeoutException {
      throw const WebDavException('WebDAV request timed out.');
    } on IOException catch (error) {
      throw WebDavException('Network error: $error');
    } on http.ClientException catch (error) {
      throw WebDavException('Network error: ${error.message}');
    }
  }

  static bool _isAuthFailure(int statusCode) =>
      statusCode == HttpStatus.unauthorized ||
      statusCode == HttpStatus.forbidden;

  static WebDavException _authException(int statusCode) {
    return WebDavException(
      'WebDAV authentication failed ($statusCode). Check the username and '
      'password.',
      statusCode: statusCode,
    );
  }

  static WebDavException _statusException(int statusCode) {
    return WebDavException(
      'WebDAV request failed ($statusCode).',
      statusCode: statusCode,
    );
  }

  static _RemoteMetadata? _parseMultiStatus(String body) {
    if (body.trim().isEmpty) {
      return null;
    }
    final sizeMatch = RegExp(
      r'<(?:[A-Za-z0-9_-]+:)?getcontentlength[^>]*>\s*(\d+)',
      caseSensitive: false,
    ).firstMatch(body);
    final modifiedMatch = RegExp(
      '<(?:[A-Za-z0-9_-]+:)?getlastmodified[^>]*>([^<]+)<',
      caseSensitive: false,
    ).firstMatch(body);
    final size = sizeMatch == null ? null : int.tryParse(sizeMatch.group(1)!);
    final modified = modifiedMatch == null
        ? null
        : _parseHttpDate(modifiedMatch.group(1));
    if (size == null && modified == null) {
      return null;
    }
    return _RemoteMetadata(size: size, modified: modified);
  }

  static DateTime? _parseHttpDate(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }
    final trimmed = value.trim();
    try {
      return HttpDate.parse(trimmed);
    } on FormatException {
      return DateTime.tryParse(trimmed);
    }
  }

  Future<void> _setOrRemove(String key, String value) {
    if (value.isEmpty) {
      return settings.remove(key);
    }
    return settings.setString(key, value);
  }

  static String _cleanRemotePath(String value) {
    return value
        .trim()
        .split('/')
        .map((segment) => segment.trim())
        .where((segment) => segment.isNotEmpty)
        .join('/');
  }
}
