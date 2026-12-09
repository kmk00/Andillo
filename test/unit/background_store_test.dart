import 'dart:convert';
import 'dart:io';

import 'package:andillo/features/library/data/anilist_client.dart';
import 'package:andillo/features/library/domain/anilist_models.dart';
import 'package:andillo/features/library/domain/library_models.dart';
import 'package:andillo/features/settings/data/background_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;

import '../helpers/mock_http_server.dart';

void main() {
  late Directory temp;
  late Directory backgrounds;
  late Directory covers;
  late BackgroundStore store;

  setUp(() {
    temp = Directory.systemTemp.createTempSync('andillo-backgrounds-');
    backgrounds = Directory(p.join(temp.path, 'backgrounds'));
    covers = Directory(p.join(temp.path, 'covers'));
    store = BackgroundStore(
      backgroundsDirectory: backgrounds,
      coversDirectory: covers,
    );
  });

  tearDown(() {
    if (temp.existsSync()) {
      temp.deleteSync(recursive: true);
    }
  });

  File writeImage(String name) {
    return File(p.join(temp.path, name))
      ..writeAsBytesSync(base64Decode(_pngBase64));
  }

  Show show({
    String id = 'show-1',
    String? bannerPath,
    String? coverPath,
    Map<String, dynamic> metadata = const {},
    int? anilistId,
  }) {
    final now = DateTime(2026);
    return Show(
      id: id,
      title: 'Frieren',
      bannerPath: bannerPath,
      coverPath: coverPath,
      metadata: metadata,
      anilistId: anilistId,
      createdAt: now,
      updatedAt: now,
    );
  }

  test('local import copies a validated image into backgrounds', () async {
    final source = writeImage('cover.png');

    final result = await store.importLocal(source);

    expect(result.ok, isTrue);
    expect(result.path, endsWith('custom.png'));
    expect(File(result.path!).existsSync(), isTrue);
    expect(File(result.path!).readAsBytesSync(), source.readAsBytesSync());
    expect(p.dirname(result.path!), backgrounds.path);

    final broken = File(p.join(temp.path, 'broken.png'))
      ..writeAsBytesSync(const [1, 2, 3, 4]);
    expect(
      (await store.importLocal(broken)).failure,
      BackgroundFailure.unreadableImage,
    );

    final gif = writeImage('cover.gif');
    expect(
      (await store.importLocal(gif)).failure,
      BackgroundFailure.unsupportedFormat,
    );

    expect(
      (await store.importLocal(File(p.join(temp.path, 'missing.png')))).failure,
      BackgroundFailure.missingFile,
    );
  });

  test('URL import downloads through the mock HTTP server', () async {
    final server = await MockHttpServer.start((request) async {
      request.response
        ..statusCode = HttpStatus.ok
        ..headers.contentType = ContentType('image', 'png')
        ..add(base64Decode(_pngBase64));
      await request.response.close();
    });
    addTearDown(server.close);

    final progress = <double?>[];
    final result = await store.downloadFromUrl(
      '${server.baseUri}/wallpaper.png',
      onProgress: progress.add,
    );

    expect(result.ok, isTrue);
    expect(result.path, endsWith('url.png'));
    expect(File(result.path!).existsSync(), isTrue);
    expect(File(result.path!).readAsBytesSync(), base64Decode(_pngBase64));
    expect(progress, isNotEmpty);
    expect(progress.last, 1);

    expect(
      (await store.downloadFromUrl('ftp://example.com/x.png')).failure,
      BackgroundFailure.invalidUrl,
    );
    expect(
      (await store.downloadFromUrl('not a url')).failure,
      BackgroundFailure.invalidUrl,
    );
  });

  test('library resolution prefers banner, then cover, then AniList', () async {
    final banner = writeImage('banner.png');
    final cover = writeImage('cover-local.png');

    final withBanner = await store.resolveLibrary(
      show(bannerPath: banner.path, coverPath: cover.path),
    );
    expect(withBanner, isNotNull);
    expect(withBanner!.source, BackgroundLibrarySource.banner);
    expect(withBanner.path, banner.path);

    final withCover = await store.resolveLibrary(
      show(id: 'show-2', coverPath: cover.path),
    );
    expect(withCover, isNotNull);
    expect(withCover!.source, BackgroundLibrarySource.cover);
    expect(withCover.path, cover.path);

    expect(
      await store.resolveLibrary(
        show(bannerPath: p.join(temp.path, 'missing.png')),
      ),
      isNull,
    );
  });

  test(
    'AniList search result banner downloads into the covers cache',
    () async {
      final fixture = jsonDecode(
        File('test/fixtures/anilist/search.json').readAsStringSync(),
      ) as Map<String, dynamic>;
      final server = await MockHttpServer.start((request) async {
        if (request.uri.path == '/banner.png') {
          request.response
            ..statusCode = HttpStatus.ok
            ..headers.contentType = ContentType('image', 'png')
            ..add(base64Decode(_pngBase64));
          await request.response.close();
          return;
        }
        final media =
            ((fixture['data'] as Map)['Page'] as Map)['media'] as List<dynamic>;
        (media.first as Map<String, dynamic>)['bannerImage'] = request
            .requestedUri
            .resolve('/banner.png')
            .toString();
        await MockHttpServer.respondJson(request, fixture);
      });
      addTearDown(server.close);
      final httpClient = http.Client();
      addTearDown(httpClient.close);
      final client = AniListClient(
        httpClient,
        endpoint: server.baseUri,
        rateLimit: Duration.zero,
      );

      final results = await client.search('frieren');
      expect(results, hasLength(1));
      expect(results.single.title, "Frieren: Beyond Journey's End");

      final resolved = await store.downloadAniListBanner(results.single);
      expect(resolved, isNotNull);
      expect(
        resolved!.path,
        endsWith(p.join('covers', 'background_anilist_52991.png')),
      );
      expect(File(resolved.path).existsSync(), isTrue);
      expect(File(resolved.path).readAsBytesSync(), base64Decode(_pngBase64));

      expect(
        await store.downloadAniListBanner(
          const AniListMedia(id: 7, title: 'No banner'),
        ),
        isNull,
      );
    },
  );

  test('library resolution downloads an AniList banner when needed', () async {
    final server = await MockHttpServer.start((request) async {
      request.response
        ..statusCode = HttpStatus.ok
        ..headers.contentType = ContentType('image', 'png')
        ..add(base64Decode(_pngBase64));
      await request.response.close();
    });
    addTearDown(server.close);

    final resolved = await store.resolveLibrary(
      show(
        anilistId: 42,
        metadata: {
          'anilist': {'banner': '${server.baseUri}/banner.png'},
        },
      ),
    );

    expect(resolved, isNotNull);
    expect(resolved!.source, BackgroundLibrarySource.anilist);
    expect(resolved.path, endsWith(p.join('covers', 'banner_42.png')));
    expect(File(resolved.path).existsSync(), isTrue);
  });

  test('deck import stores one prefixed file and can be cleared', () async {
    final source = writeImage('k-on.png');

    final result = await store.importDeckBackground(source, 'deck-1');

    expect(result.ok, isTrue);
    expect(result.path, endsWith('deck_deck-1.png'));
    expect(p.dirname(result.path!), backgrounds.path);
    expect(File(result.path!).existsSync(), isTrue);

    // A replacement with a different extension removes the old file.
    final replacement = File(p.join(temp.path, 'k-on.jpg'))
      ..writeAsBytesSync(base64Decode(_pngBase64));
    final replaced = await store.importDeckBackground(replacement, 'deck-1');
    expect(replaced.path, endsWith('deck_deck-1.png'));
    expect(replaced.path, result.path);

    await store.removeDeckBackground('deck-1');
    expect(File(result.path!).existsSync(), isFalse);
  });

  test(
    'deck import rejects missing, unsupported and unreadable files',
    () async {
      expect(
        (await store.importDeckBackground(
          File(p.join(temp.path, 'missing.png')),
          'deck-1',
        )).failure,
        BackgroundFailure.missingFile,
      );

      final gif = writeImage('k-on.gif');
      expect(
        (await store.importDeckBackground(gif, 'deck-1')).failure,
        BackgroundFailure.unsupportedFormat,
      );

      final broken = File(p.join(temp.path, 'broken.png'))
        ..writeAsBytesSync(const [1, 2, 3, 4]);
      expect(
        (await store.importDeckBackground(broken, 'deck-1')).failure,
        BackgroundFailure.unreadableImage,
      );
    },
  );
}

const _pngBase64 =
    'iVBORw0KGgoAAAANSUhEUgAAAAIAAAACAQMAAABIeJ9nAAAAIGNIUk0AAHomAACAhAAA'
    '+gAAAIDoAAB1MAAA6mAAADqYAAAXcJy6UTwAAAADUExURS+eYtgVm+cAAAAHdElNRQfq'
    'DAkGGjkoVj6uAAAAJXRFWHRkYXRlOmNyZWF0ZQAyMDI2LTEyLTA5VDA2OjI2OjU3KzAw'
    'OjAwyhUpqgAAACV0RVh0ZGF0ZTptb2RpZnkAMjAyNi0xMi0wOVQwNjoyNjo1NyswMDow'
    'MLtIkRYAAAAodEVYdGRhdGU6dGltZXN0YW1wADIwMjYtMTItMDlUMDY6MjY6NTcrMDA6'
    'MDDsXbDJAAAADElEQVQI12NgYGAAAAAEAAEnNCcKAAAAAElFTkSuQmCC';
