import 'dart:convert';
import 'dart:io';

import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/media/media_repository.dart';
import 'package:andillo/core/media/media_store.dart';
import 'package:andillo/core/settings/secret_store.dart';
import 'package:andillo/core/settings/settings_repository.dart';
import 'package:andillo/features/settings/data/backup_service.dart';
import 'package:andillo/features/sync/data/webdav_sync_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import '../helpers/mock_http_server.dart';

void main() {
  late Directory support;
  late AppDatabase database;
  late BackupService backups;
  late SettingsRepository settings;
  late MemorySecretStore secrets;
  late WebDavSyncService service;

  const username = 'alice';
  const password = 's3cret';
  final authHeader =
      'Basic ${base64Encode(utf8.encode('$username:$password'))}';

  setUp(() async {
    support = await Directory.systemTemp.createTemp('andillo-webdav-');
    final databasePath = p.join(support.path, 'andillo.sqlite');
    database = AppDatabase.open(databasePath);
    backups = BackupService(
      supportDirectory: support,
      databasePath: databasePath,
      database: database,
      mediaRepository: MediaRepository(database),
      store: MediaStore(support),
    );
    settings = SettingsRepository(database);
    secrets = MemorySecretStore();
    service = WebDavSyncService(
      backups: backups,
      settings: settings,
      secrets: secrets,
    );
  });

  tearDown(() async {
    service.close();
    await database.close();
    if (support.existsSync()) {
      await support.delete(recursive: true);
    }
  });

  Future<void> configure(Uri baseUri, {String remotePath = 'andillo'}) {
    return service.saveConfig(
      serverUrl: baseUri.toString(),
      remotePath: remotePath,
      username: username,
      password: password,
    );
  }

  test('stores the password only in the secret store', () async {
    final server = await MockHttpServer.start((request) async {
      await _respondMultiStatus(request);
    });
    addTearDown(server.close);

    await configure(server.baseUri);

    final values = await settings.getAll();
    expect(values.values.any((value) => value.contains(password)), isFalse);
    expect(await secrets.read(webDavPasswordSecretKey), password);
    final config = await service.config();
    expect(config.serverUrl, server.baseUri.toString());
    expect(config.remotePath, 'andillo');
    expect(config.username, username);
    expect(config.hasPassword, isTrue);

    await service.clearPassword();
    expect(await secrets.read(webDavPasswordSecretKey), isNull);
    expect((await service.config()).hasPassword, isFalse);
  });

  test('rejects plain HTTP for non-loopback hosts', () async {
    expect(
      () => WebDavSyncService.validateServerUrl('http://cloud.example.com'),
      throwsA(isA<WebDavSecurityException>()),
    );
    expect(
      WebDavSyncService.validateServerUrl('https://cloud.example.com/dav'),
      'https://cloud.example.com/dav',
    );
    expect(
      WebDavSyncService.validateServerUrl('http://127.0.0.1:8080'),
      'http://127.0.0.1:8080',
    );
    expect(
      () => WebDavSyncService.validateServerUrl(
        'https://alice:secret@cloud.example.com',
      ),
      throwsA(
        isA<WebDavException>().having(
          (error) => error.message,
          'message',
          contains('username and password fields'),
        ),
      ),
    );
    expect(WebDavSyncService.isInsecureUrl('http://cloud.example.com'), isTrue);
    expect(WebDavSyncService.isInsecureUrl('http://localhost:8080'), isFalse);
    expect(
      WebDavSyncService.isInsecureUrl('https://cloud.example.com'),
      isFalse,
    );
  });

  test('tests the connection against the remote collection', () async {
    final server = await MockHttpServer.start((request) async {
      if (request.headers.value(HttpHeaders.authorizationHeader) !=
          authHeader) {
        request.response.statusCode = HttpStatus.unauthorized;
        await request.response.close();
        return;
      }
      expect(request.method, 'PROPFIND');
      expect(request.uri.path, '/andillo');
      await _respondMultiStatus(request);
    });
    addTearDown(server.close);
    await configure(server.baseUri);

    final result = await service.testConnection();

    expect(result.pathExists, isTrue);
    expect(result.statusCode, HttpStatus.multiStatus);
  });

  test('reports an existing remote snapshot with size and timestamp', () async {
    final modified = DateTime.utc(2025, 10, 8, 10, 20, 30);
    final server = await MockHttpServer.start((request) async {
      if (request.headers.value(HttpHeaders.authorizationHeader) !=
          authHeader) {
        request.response.statusCode = HttpStatus.unauthorized;
        await request.response.close();
        return;
      }
      expect(request.method, 'PROPFIND');
      expect(request.uri.path, '/andillo/andillo-sync.zip');
      await _respondMultiStatus(request, size: 123456, modified: modified);
    });
    addTearDown(server.close);
    await configure(server.baseUri);

    final status = await service.status();

    expect(status.configured, isTrue);
    expect(status.hasRemote, isTrue);
    expect(status.remoteSize, 123456);
    expect(status.remoteUpdatedAt, modified);
    expect(status.localUpdatedAt, isNotNull);
    expect(status.error, isNull);
  });

  test('falls back to HEAD when PROPFIND is not supported', () async {
    final modified = DateTime.utc(2025, 10, 9, 8, 5, 1);
    final server = await MockHttpServer.start((request) async {
      if (request.method == 'PROPFIND') {
        request.response.statusCode = HttpStatus.methodNotAllowed;
        await request.response.close();
        return;
      }
      expect(request.method, 'HEAD');
      expect(request.uri.path, '/andillo/andillo-sync.zip');
      request.response.headers.contentLength = 987;
      request.response.headers.set(
        HttpHeaders.lastModifiedHeader,
        HttpDate.format(modified),
      );
      await request.response.close();
    });
    addTearDown(server.close);
    await configure(server.baseUri);

    final status = await service.status();

    expect(status.hasRemote, isTrue);
    expect(status.remoteSize, 987);
    expect(status.remoteUpdatedAt, modified);
  });

  test(
    'uploads a backup ZIP with basic auth and records the upload time',
    () async {
      List<int>? uploaded;
      final modified = DateTime.utc(2025, 10, 10, 12);
      final server = await MockHttpServer.start((request) async {
        if (request.headers.value(HttpHeaders.authorizationHeader) !=
            authHeader) {
          request.response.statusCode = HttpStatus.unauthorized;
          await request.response.close();
          return;
        }
        if (request.method == 'PROPFIND') {
          await _respondMultiStatus(
            request,
            size: uploaded?.length,
            modified: modified,
          );
          return;
        }
        expect(request.method, 'PUT');
        expect(request.uri.path, '/andillo/andillo-sync.zip');
        expect(request.headers.contentType?.mimeType, 'application/zip');
        final bytes = <int>[];
        await request.forEach(bytes.addAll);
        uploaded = bytes;
        request.response.statusCode = HttpStatus.created;
        await request.response.close();
      });
      addTearDown(server.close);
      await configure(server.baseUri);

      final result = await service.upload();

      expect(result.bytes, greaterThan(0));
      expect(uploaded, isNotNull);
      expect(uploaded!.length, result.bytes);
      expect(uploaded!.first, 0x50);
      expect(uploaded![1], 0x4B);
      final status = await service.status();
      expect(status.hasRemote, isTrue);
      expect(status.lastUploadAt, isNotNull);
    },
  );

  test('downloads the remote snapshot and stages a restore', () async {
    final backup = await backups.create();
    final zipBytes = await backup.file.readAsBytes();
    final server = await MockHttpServer.start((request) async {
      if (request.headers.value(HttpHeaders.authorizationHeader) !=
          authHeader) {
        request.response.statusCode = HttpStatus.unauthorized;
        await request.response.close();
        return;
      }
      expect(request.method, 'GET');
      expect(request.uri.path, '/andillo/andillo-sync.zip');
      request.response
        ..statusCode = HttpStatus.ok
        ..headers.contentType = ContentType('application', 'zip')
        ..add(zipBytes);
      await request.response.close();
    });
    addTearDown(server.close);
    await configure(server.baseUri);

    final downloaded = await service.download();
    expect(await downloaded.readAsBytes(), zipBytes);

    final staged = await service.stageRestore();
    expect(staged.existsSync(), isTrue);
    expect(
      File(p.join(support.path, 'restore-staging', 'andillo.sqlite'))
          .existsSync(),
      isTrue,
    );
    expect(File(p.join(support.path, 'restore-pending')).existsSync(), isTrue);
  });

  test('reports failed authentication', () async {
    final server = await MockHttpServer.start((request) async {
      request.response.statusCode = HttpStatus.unauthorized;
      await request.response.close();
    });
    addTearDown(server.close);
    await configure(server.baseUri);

    await expectLater(
      service.testConnection(),
      throwsA(
        isA<WebDavException>().having(
          (error) => error.statusCode,
          'statusCode',
          HttpStatus.unauthorized,
        ),
      ),
    );
    final status = await service.status();
    expect(status.hasRemote, isFalse);
    expect(status.error, contains('authentication'));
    await expectLater(service.upload(), throwsA(isA<WebDavException>()));
  });

  test('reports a missing remote snapshot', () async {
    final server = await MockHttpServer.start((request) async {
      request.response.statusCode = HttpStatus.notFound;
      await request.response.close();
    });
    addTearDown(server.close);
    await configure(server.baseUri);

    final connection = await service.testConnection();
    expect(connection.pathExists, isFalse);

    final status = await service.status();
    expect(status.hasRemote, isFalse);
    expect(status.error, isNull);

    await expectLater(
      service.stageRestore(),
      throwsA(
        isA<WebDavException>().having(
          (error) => error.statusCode,
          'statusCode',
          HttpStatus.notFound,
        ),
      ),
    );
  });

  test('surfaces network errors', () async {
    final server = await MockHttpServer.start((request) async {
      request.response.statusCode = HttpStatus.ok;
      await request.response.close();
    });
    final baseUri = server.baseUri;
    await server.close();
    await configure(baseUri);

    final status = await service.status();
    expect(status.hasRemote, isFalse);
    expect(status.error, contains('Network error'));

    await expectLater(
      service.testConnection(),
      throwsA(
        isA<WebDavException>().having(
          (error) => error.message,
          'message',
          contains('Network error'),
        ),
      ),
    );
  });
}

Future<void> _respondMultiStatus(
  HttpRequest request, {
  int? size,
  DateTime? modified,
}) async {
  final buffer = StringBuffer(
    '<?xml version="1.0" encoding="utf-8"?> '
    '<d:multistatus xmlns:d="DAV:"><d:response><d:href>/</d:href> '
    '<d:propstat><d:prop>',
  );
  if (size != null) {
    buffer.write('<d:getcontentlength>$size</d:getcontentlength>');
  }
  if (modified != null) {
    buffer.write(
      '<d:getlastmodified>${HttpDate.format(modified.toUtc())}'
      '</d:getlastmodified>',
    );
  }
  buffer.write(
    '</d:prop><d:status>HTTP/1.1 200 OK</d:status> '
    '</d:propstat></d:response></d:multistatus>',
  );
  request.response
    ..statusCode = HttpStatus.multiStatus
    ..headers.contentType = ContentType('application', 'xml', charset: 'utf-8')
    ..write(buffer.toString());
  await request.response.close();
}
