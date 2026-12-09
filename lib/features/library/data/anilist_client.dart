import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:andillo/core/settings/settings_repository.dart';
import 'package:andillo/features/library/domain/anilist_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;

final Provider<http.Client> anilistHttpClientProvider = Provider<http.Client>((
  ref,
) {
  final client = http.Client();
  ref.onDispose(client.close);
  return client;
});

final Provider<AniListClient> anilistClientProvider = Provider<AniListClient>(
  (ref) => AniListClient(ref.watch(anilistHttpClientProvider)),
);

final Provider<CoverCache> coverCacheProvider = Provider<CoverCache>((ref) {
  final dbPath = ref.watch(databaseFilePathProvider);
  if (dbPath == null) {
    throw StateError('CoverCache requires a file-backed database');
  }
  return CoverCache(Directory(p.join(p.dirname(dbPath), 'covers')));
});

const _searchQuery = r'''
query Search($search: String) {
  Page(page: 1, perPage: 10) {
    media(search: $search, type: ANIME, sort: SEARCH_MATCH) {
      id
      title { romaji native english }
      coverImage { large extraLarge }
      bannerImage
      description(asHtml: false)
      genres
      episodes
      seasonYear
      format
      status
    }
  }
}
''';

class AniListClient {
  AniListClient(
    this._http, {
    Uri? endpoint,
    this.rateLimit = const Duration(seconds: 1),
  }) : _endpoint =
           endpoint ??
           Uri.parse(
             Platform.environment['ANDILLO_ANILIST_URL'] ??
                 'https://graphql.anilist.co',
           );

  final http.Client _http;
  final Uri _endpoint;
  final Duration rateLimit;
  final _cache = <String, List<AniListMedia>>{};
  DateTime? _lastRequest;

  Future<List<AniListMedia>> search(String query) async {
    final clean = query.trim();
    if (clean.isEmpty) {
      return const [];
    }
    final cached = _cache[clean.toLowerCase()];
    if (cached != null) {
      return cached;
    }
    final last = _lastRequest;
    if (last != null && rateLimit > Duration.zero) {
      final elapsed = DateTime.now().difference(last);
      if (elapsed < rateLimit) {
        await Future<void>.delayed(rateLimit - elapsed);
      }
    }
    _lastRequest = DateTime.now();
    final response = await _http
        .post(
          _endpoint,
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
          body: jsonEncode({
            'query': _searchQuery,
            'variables': {'search': clean},
          }),
        )
        .timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw AniListFailure(
        _message(response.body),
        statusCode: response.statusCode,
      );
    }
    final decoded = jsonDecode(response.body);
    if (decoded is! Map) {
      throw const AniListFailure('Unexpected AniList response');
    }
    final data = decoded['data'];
    final page = data is Map ? data['Page'] : null;
    final media = page is Map ? page['media'] : null;
    if (media is! List) {
      throw const AniListFailure('AniList returned no media list');
    }
    final result = <AniListMedia>[];
    for (final item in media) {
      if (item is! Map) {
        continue;
      }
      final title = item['title'];
      final titleMap = title is Map ? title : const <String, dynamic>{};
      final english = titleMap['english'];
      final romaji = titleMap['romaji'];
      final native = titleMap['native'];
      final display = (english is String && english.isNotEmpty)
          ? english
          : (romaji is String && romaji.isNotEmpty)
          ? romaji
          : native is String
          ? native
          : 'Unknown';
      final cover = item['coverImage'];
      final coverMap = cover is Map ? cover : const <String, dynamic>{};
      result.add(
        AniListMedia(
          id: item['id'] is int ? item['id'] as int : 0,
          title: display,
          romaji: romaji is String ? romaji : null,
          native: native is String ? native : null,
          coverUrl: coverMap['extraLarge'] is String
              ? coverMap['extraLarge'] as String
              : coverMap['large'] is String
              ? coverMap['large'] as String
              : null,
          bannerUrl: item['bannerImage'] is String
              ? item['bannerImage'] as String
              : null,
          description: stripHtml(item['description'] as String?),
          genres:
              (item['genres'] as List?)?.whereType<String>().toList() ??
              const [],
          episodes: item['episodes'] is int ? item['episodes'] as int : null,
          seasonYear: item['seasonYear'] is int
              ? item['seasonYear'] as int
              : null,
          format: item['format'] as String?,
          status: item['status'] as String?,
        ),
      );
    }
    _cache[clean.toLowerCase()] = result;
    return result;
  }

  static String _message(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map) {
        final errors = decoded['errors'];
        if (errors is List && errors.isNotEmpty) {
          final first = errors.first;
          if (first is Map && first['message'] is String) {
            return first['message'] as String;
          }
        }
      }
    } on FormatException {
      // Fall through.
    }
    return body.length > 300 ? body.substring(0, 300) : body;
  }
}

class CoverCache {
  CoverCache(this.directory, {this.client});

  final Directory directory;
  final http.Client? client;

  static const _extensions = ['jpg', 'png', 'webp'];
  static const _localExtensions = {'jpg', 'jpeg', 'png', 'webp'};

  /// Whether [path] has an extension accepted for locally selected covers.
  static bool isSupportedLocalFile(String path) {
    final extension = p.extension(path).toLowerCase().replaceFirst('.', '');
    return _localExtensions.contains(extension);
  }

  /// Checks the file signature so a renamed or truncated image is rejected.
  static Future<bool> hasValidImageHeader(File file) async {
    if (!file.existsSync()) {
      return false;
    }
    final handle = await file.open();
    try {
      return hasValidImageHeaderBytes(await handle.read(12));
    } finally {
      await handle.close();
    }
  }

  /// Returns the magic-byte image format for [header], or `null`.
  static String? imageFormatFromHeader(List<int> header) {
    if (header.length >= 8 &&
        header[0] == 0x89 &&
        header[1] == 0x50 &&
        header[2] == 0x4E &&
        header[3] == 0x47 &&
        header[4] == 0x0D &&
        header[5] == 0x0A &&
        header[6] == 0x1A &&
        header[7] == 0x0A) {
      return 'png';
    }
    if (header.length >= 3 &&
        header[0] == 0xFF &&
        header[1] == 0xD8 &&
        header[2] == 0xFF) {
      return 'jpg';
    }
    if (header.length >= 12 &&
        header[0] == 0x52 &&
        header[1] == 0x49 &&
        header[2] == 0x46 &&
        header[3] == 0x46 &&
        header[8] == 0x57 &&
        header[9] == 0x45 &&
        header[10] == 0x42 &&
        header[11] == 0x50) {
      return 'webp';
    }
    return null;
  }

  /// Checks an in-memory header (at least 12 bytes) for a supported image.
  static bool hasValidImageHeaderBytes(List<int> header) =>
      imageFormatFromHeader(header) != null;

  /// Copies a user-selected local image into the covers directory.
  ///
  /// The image is stored under a stable [key] (normally the show id) so the
  /// database can keep pointing at the same file when the cover is replaced.
  /// Returns `null` for missing files, unsupported extensions or invalid images.
  Future<String?> storeLocalFile(String key, File source) async {
    final cleanKey = key.trim();
    if (cleanKey.isEmpty || !source.existsSync()) {
      return null;
    }
    if (!isSupportedLocalFile(source.path)) {
      return null;
    }
    if (!await hasValidImageHeader(source)) {
      return null;
    }
    final extension = switch (p.extension(source.path).toLowerCase()) {
      '.jpeg' => '.jpg',
      final value => value,
    };
    await directory.create(recursive: true);
    for (final other in const ['.jpg', '.jpeg', '.png', '.webp']) {
      if (other == extension) {
        continue;
      }
      final stale = File(p.join(directory.path, '$cleanKey$other'));
      if (stale.existsSync()) {
        await stale.delete();
      }
    }
    final target = File(p.join(directory.path, '$cleanKey$extension'));
    final tmp = File('${target.path}.tmp');
    try {
      await source.openRead().pipe(tmp.openWrite());
      final handle = await tmp.open(mode: FileMode.append);
      try {
        await handle.flush();
      } finally {
        await handle.close();
      }
      if (target.existsSync()) {
        await target.delete();
      }
      await tmp.rename(target.path);
      return target.path;
    } on Object {
      if (tmp.existsSync()) {
        await tmp.delete();
      }
      return null;
    }
  }

  Future<String?> cache(int id, String url) {
    if (id <= 0 || url.isEmpty) {
      return Future<String?>.value();
    }
    for (final extension in _extensions) {
      final existing = File(p.join(directory.path, '$id.$extension'));
      if (existing.existsSync()) {
        return Future<String?>.syncValue(existing.path);
      }
    }
    return _download('$id', url);
  }

  /// Downloads [url] and stores it locally under a stable [key].
  ///
  /// Unlike [cache], this always replaces a previously stored image so the
  /// caller can change a cover to a new URL.
  Future<String?> cacheUrl(String key, String url) {
    final cleanKey = key.trim();
    final cleanUrl = url.trim();
    if (cleanKey.isEmpty || cleanUrl.isEmpty) {
      return Future<String?>.value();
    }
    return _download(cleanKey, cleanUrl);
  }

  /// Returns an existing cached image for [key] or downloads it once.
  Future<String?> cacheStable(String key, String url) {
    final cleanKey = key.trim();
    final cleanUrl = url.trim();
    if (cleanKey.isEmpty || cleanUrl.isEmpty) {
      return Future<String?>.value();
    }
    for (final extension in _extensions) {
      final existing = File(p.join(directory.path, '$cleanKey.$extension'));
      if (existing.existsSync()) {
        return Future<String?>.syncValue(existing.path);
      }
    }
    return _download(cleanKey, cleanUrl);
  }

  Future<String?> _download(String key, String url) async {
    await directory.create(recursive: true);
    final client = this.client ?? http.Client();
    try {
      final response = await client
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 20));
      if (response.statusCode != 200) {
        return null;
      }
      final extension = switch (response.headers['content-type']) {
        final type? when type.contains('png') => 'png',
        final type? when type.contains('webp') => 'webp',
        _ => 'jpg',
      };
      for (final other in _extensions) {
        if (other == extension) {
          continue;
        }
        final stale = File(p.join(directory.path, '$key.$other'));
        if (stale.existsSync()) {
          await stale.delete();
        }
      }
      final file = File(p.join(directory.path, '$key.$extension'));
      final tmp = File('${file.path}.tmp');
      await tmp.writeAsBytes(response.bodyBytes);
      await tmp.rename(file.path);
      return file.path;
    } on Object {
      return null;
    } finally {
      if (this.client == null) {
        client.close();
      }
    }
  }
}
