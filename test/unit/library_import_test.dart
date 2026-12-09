import 'dart:convert';
import 'dart:io';

import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/features/library/data/anilist_client.dart';
import 'package:andillo/features/library/data/library_import.dart';
import 'package:andillo/features/library/data/library_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;

import '../helpers/mock_http_server.dart';

void main() {
  group('filename parser', () {
    const parser = LibraryNameParser();
    final cases = <String, (String, double?)>{
      '[SubsPlease] Frieren - 03 (1080p) [ABCD1234].mkv': ('Frieren', 3),
      'Frieren_S01E03.mkv': ('Frieren', 3),
      'Sousou no Frieren - 03.ass': ('Sousou no Frieren', 3),
      'Show - 12.5.mkv': ('Show', 12.5),
      'Show EP05.mkv': ('Show', 5),
      'Show_Episode_07.mp4': ('Show', 7),
      '[Group] Show Title [01][1080p].mkv': ('Show Title', 1),
      'Show Title - 01v2.mkv': ('Show Title', 1),
      'Show.Name.02.1080p.WEB-DL.mkv': ('Show Name', 2),
      'Show_Name_03_720p.mp4': ('Show Name', 3),
      'Show S2E11.mkv': ('Show', 11),
      'Show - 1.mkv': ('Show', 1),
      'Show - 001.mkv': ('Show', 1),
      'Show - 13.mkv': ('Show', 13),
      'Show - 0.mkv': ('Show', 0),
      'Show [04].mkv': ('Show', 4),
      'Show 05 [ABCD].mkv': ('Show', 5),
      'Show - 06 - Title.mkv': ('Show', 6),
      'Show (2024) - 07.mkv': ('Show (2024)', 7),
      'Show_08_END.mkv': ('Show', 8),
      'Show - 09 [1080p][HEVC].mkv': ('Show', 9),
      'Show - 10 (BD).mkv': ('Show', 10),
      'Show - 11.5.mkv': ('Show', 11.5),
      'Show - 12 (Special).mkv': ('Show', 12),
      'Show S01E01 - Pilot.mkv': ('Show', 1),
      'Show - OVA.mkv': ('Show', null),
      'Show - SP1.mkv': ('Show', null),
      'Show - Movie.mkv': ('Show', null),
      '[Group] Show - 14 [x265].mkv': ('Show', 14),
      'Show - 15v3.mkv': ('Show', 15),
    };
    for (final entry in cases.entries) {
      test(entry.key, () {
        final parsed = parser.parse(entry.key);
        expect(parsed.showName, entry.value.$1);
        expect(parsed.episode, entry.value.$2);
      });
    }
  });

  test('scans folders, pairs subtitles and imports episodes', () async {
    final directory = await Directory.systemTemp.createTemp('andillo-lib-');
    addTearDown(() async {
      if (directory.existsSync()) {
        await directory.delete(recursive: true);
      }
    });
    final root = Directory(p.join(directory.path, 'Frieren'))..createSync();
    final subs = Directory(p.join(root.path, 'Subs'))..createSync();
    for (final name in ['Frieren - 01.mkv', 'Frieren - 02.mkv']) {
      File(p.join(root.path, name)).writeAsStringSync('video');
    }
    File(p.join(subs.path, 'Frieren - 01.ja.ass')).writeAsStringSync('subs');
    File(p.join(subs.path, 'Frieren - 02.en.srt')).writeAsStringSync('subs');

    final scan = await const LibraryScanner().scan(directory);
    expect(scan.groups, hasLength(1));
    final group = scan.groups.single;
    expect(group.showName, 'Frieren');
    expect(group.episodes, hasLength(2));
    expect(group.episodes.first.subtitles.first.language, 'ja');
    expect(group.episodes.last.subtitles.first.language, 'en');

    final database = AppDatabase.memory();
    addTearDown(database.close);
    final repository = LibraryRepository(database);
    final result = await LibraryImportService(repository).importGroup(group);
    expect(result.showsCreated, 1);
    expect(result.episodesImported, 2);
    expect(result.subtitlesLinked, 2);

    final shows = await repository.getShows();
    expect(shows.single.title, 'Frieren');
    final episodes = await repository.getEpisodes(shows.single.id);
    expect(episodes, hasLength(2));
    final tracks = await repository.getTracks(episodes.first.id);
    expect(tracks, hasLength(1));
    expect(tracks.single.language, 'ja');
  });

  test('AniList search maps the fixture and caches results', () async {
    final body = File('test/fixtures/anilist/search.json').readAsStringSync();
    final server = await MockHttpServer.start((request) async {
      expect(request.uri.path, '/');
      final payload = jsonDecode(
        await utf8.decoder.bind(request).join(),
      ) as Map<String, dynamic>;
      final query = payload['query'] as String;
      expect(query, contains(r'$search'));
      expect(query, isNot(contains(r'\$search')));
      expect(payload['variables'], {'search': 'Frieren'});
      request.response.headers.contentType = ContentType.json;
      request.response.write(body);
      await request.response.close();
    });
    addTearDown(server.close);
    final client = AniListClient(
      http.Client(),
      endpoint: server.baseUri,
      rateLimit: Duration.zero,
    );
    final results = await client.search('Frieren');
    expect(results, isNotEmpty);
    expect(results.first.id, 52991);
    expect(results.first.title, "Frieren: Beyond Journey's End");
    expect(results.first.romaji, 'Sousou no Frieren');
    expect(results.first.genres, contains('Fantasy'));
    expect(results.first.description, isNotEmpty);

    final cached = await client.search('frieren');
    expect(identical(cached, results), isTrue);
  });

  test('cover cache stores bytes locally', () async {
    final server = await MockHttpServer.start((request) async {
      request.response.headers.contentType = ContentType('image', 'jpeg');
      request.response.add([1, 2, 3, 4]);
      await request.response.close();
    });
    addTearDown(server.close);
    final directory = await Directory.systemTemp.createTemp('andillo-cover-');
    addTearDown(() async {
      if (directory.existsSync()) {
        await directory.delete(recursive: true);
      }
    });
    final cache = CoverCache(directory);
    final path = await cache.cache(7, '${server.baseUri}/cover.jpg');
    expect(path, isNotNull);
    expect(File(path!).existsSync(), isTrue);
    expect(File(path).readAsBytesSync(), [1, 2, 3, 4]);
    final again = await cache.cache(7, '${server.baseUri}/other.jpg');
    expect(again, path);
  });

  test('cover cache replaces a cover downloaded from a new URL', () async {
    var body = <int>[1, 2, 3];
    var contentType = ContentType('image', 'jpeg');
    final server = await MockHttpServer.start((request) async {
      request.response.headers.contentType = contentType;
      request.response.add(body);
      await request.response.close();
    });
    addTearDown(server.close);
    final directory = await Directory.systemTemp.createTemp('andillo-cover-');
    addTearDown(() async {
      if (directory.existsSync()) {
        await directory.delete(recursive: true);
      }
    });
    final cache = CoverCache(directory);

    final first = await cache.cacheUrl('show-id', '${server.baseUri}/one');
    expect(first, endsWith('.jpg'));
    expect(File(first!).readAsBytesSync(), [1, 2, 3]);

    body = [4, 5, 6];
    contentType = ContentType('image', 'png');
    final second = await cache.cacheUrl('show-id', '${server.baseUri}/two');
    expect(second, endsWith('.png'));
    expect(File(second!).readAsBytesSync(), [4, 5, 6]);
    expect(File(first).existsSync(), isFalse);

    expect(await cache.cacheUrl('show-id', '  '), isNull);
  });

  test('cover cache stores a local image under a stable key', () async {
    final directory = await Directory.systemTemp.createTemp('andillo-cover-');
    final sourceDirectory = await Directory.systemTemp.createTemp(
      'andillo-cover-source-',
    );
    addTearDown(() async {
      if (directory.existsSync()) {
        await directory.delete(recursive: true);
      }
      if (sourceDirectory.existsSync()) {
        await sourceDirectory.delete(recursive: true);
      }
    });
    final cache = CoverCache(directory);
    final source = File(p.join(sourceDirectory.path, 'cover.png'));
    await source.writeAsBytes(base64Decode(_pngBase64));

    final path = await cache.storeLocalFile('show-1', source);
    expect(path, p.join(directory.path, 'show-1.png'));
    expect(File(path!).existsSync(), isTrue);

    final replacement = File(p.join(sourceDirectory.path, 'replacement.webp'));
    await replacement.writeAsBytes([
      ...'RIFF'.codeUnits,
      0,
      0,
      0,
      0,
      ...'WEBP'.codeUnits,
      1,
      2,
      3,
    ]);
    final replaced = await cache.storeLocalFile('show-1', replacement);
    expect(replaced, p.join(directory.path, 'show-1.webp'));
    expect(File(path).existsSync(), isFalse);

    final unsupported = File(p.join(sourceDirectory.path, 'cover.gif'));
    await unsupported.writeAsBytes(base64Decode(_pngBase64));
    expect(await cache.storeLocalFile('show-2', unsupported), isNull);

    final corrupt = File(p.join(sourceDirectory.path, 'corrupt.png'));
    await corrupt.writeAsBytes([1, 2, 3, 4]);
    expect(await cache.storeLocalFile('show-3', corrupt), isNull);
  });
}

const _pngBase64 =
    'iVBORw0KGgoAAAANSUhEUgAAAAIAAAACAQMAAABIeJ9nAAAAIGNIUk0AAHomAACAhAAA'
    '+gAAAIDoAAB1MAAA6mAAADqYAAAXcJy6UTwAAAADUExURS+eYtgVm+cAAAAHdElNRQfq'
    'DAkGGjkoVj6uAAAAJXRFWHRkYXRlOmNyZWF0ZQAyMDI2LTEyLTA5VDA2OjI2OjU3KzAw'
    'OjAwyhUpqgAAACV0RVh0ZGF0ZTptb2RpZnkAMjAyNi0xMi0wOVQwNjoyNjo1NyswMDow'
    'MLtIkRYAAAAodEVYdGRhdGU6dGltZXN0YW1wADIwMjYtMTItMDlUMDY6MjY6NTcrMDA6'
    'MDDsXbDJAAAADElEQVQI12NgYGAAAAAEAAEnNCcKAAAAAElFTkSuQmCC';
