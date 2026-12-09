import 'dart:io';
import 'dart:typed_data';

import 'package:andillo/core/settings/settings_repository.dart';
import 'package:andillo/features/library/data/anilist_client.dart';
import 'package:andillo/features/library/data/library_repository.dart';
import 'package:andillo/features/library/domain/anilist_models.dart';
import 'package:andillo/features/library/domain/library_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;

/// Library shows offered by the background editor, newest first.
final FutureProvider<List<Show>> backgroundLibraryShowsProvider =
    FutureProvider<List<Show>>(
      (ref) => ref.watch(libraryRepositoryProvider).getShows(),
    );

final Provider<BackgroundStore> backgroundStoreProvider =
    Provider<BackgroundStore>((ref) {
      final databasePath = ref.watch(databaseFilePathProvider);
      if (databasePath == null) {
        throw StateError('BackgroundStore requires a file-backed database');
      }
      final support = Directory(p.dirname(databasePath));
      return BackgroundStore(
        backgroundsDirectory: Directory(p.join(support.path, 'backgrounds')),
        coversDirectory: Directory(p.join(support.path, 'covers')),
        client: ref.watch(anilistHttpClientProvider),
      );
    });

/// Why a background image could not be imported.
enum BackgroundFailure {
  missingFile,
  unsupportedFormat,
  unreadableImage,
  invalidUrl,
  downloadFailed,
  tooLarge,
}

class BackgroundImportResult {
  const BackgroundImportResult.success(this.path) : failure = null;

  const BackgroundImportResult.failed(this.failure) : path = null;

  final String? path;
  final BackgroundFailure? failure;

  bool get ok => path != null;
}

/// Where a library background image came from.
enum BackgroundLibrarySource { banner, cover, anilist }

class LibraryBackground {
  const LibraryBackground({required this.path, required this.source});

  final String path;
  final BackgroundLibrarySource source;
}

/// Copies, downloads and resolves user-selected background images.
///
/// Files are stored under the support directory so they travel with backups.
class BackgroundStore {
  BackgroundStore({
    required this.backgroundsDirectory,
    required this.coversDirectory,
    this.client,
  });

  final Directory backgroundsDirectory;
  final Directory coversDirectory;
  final http.Client? client;

  static const int maxDownloadBytes = 20 * 1024 * 1024;
  static const _extensions = {'jpg', 'jpeg', 'png', 'webp'};

  /// Copies a local JPG/PNG/WebP into `backgrounds/custom.<ext>`.
  Future<BackgroundImportResult> importLocal(File source) {
    return _import(source, 'custom');
  }

  /// Copies a local image into `backgrounds/deck_<deckId>.<ext>`.
  ///
  /// Each deck owns a single background file, so importing a replacement with
  /// a different extension removes the previous one.
  Future<BackgroundImportResult> importDeckBackground(
    File source,
    String deckId,
  ) {
    return _import(source, _deckPrefix(deckId));
  }

  /// Removes every stored background file belonging to [deckId].
  Future<void> removeDeckBackground(String deckId) async {
    final prefix = _deckPrefix(deckId);
    for (final extension in const ['jpg', 'jpeg', 'png', 'webp']) {
      final file = File(
        p.join(backgroundsDirectory.path, '$prefix.$extension'),
      );
      if (file.existsSync()) {
        await file.delete();
      }
    }
  }

  Future<BackgroundImportResult> _import(File source, String prefix) async {
    if (!source.existsSync()) {
      return const BackgroundImportResult.failed(BackgroundFailure.missingFile);
    }
    final extension = p
        .extension(source.path)
        .toLowerCase()
        .replaceFirst('.', '');
    if (!_extensions.contains(extension)) {
      return const BackgroundImportResult.failed(
        BackgroundFailure.unsupportedFormat,
      );
    }
    final bytes = await source.readAsBytes();
    final format = CoverCache.imageFormatFromHeader(bytes);
    if (format == null) {
      return const BackgroundImportResult.failed(
        BackgroundFailure.unreadableImage,
      );
    }
    final path = await _storeBytes(prefix, bytes, format);
    return BackgroundImportResult.success(path);
  }

  static String _deckPrefix(String deckId) {
    final safeId = deckId.replaceAll(RegExp('[^A-Za-z0-9_-]'), '_');
    return 'deck_$safeId';
  }

  /// Downloads an explicitly entered http(s) URL into `backgrounds/url.<ext>`.
  ///
  /// [onProgress] receives a fraction between 0 and 1, or `null` when the
  /// server does not advertise a content length.
  Future<BackgroundImportResult> downloadFromUrl(
    String rawUrl, {
    void Function(double? progress)? onProgress,
  }) async {
    final uri = Uri.tryParse(rawUrl.trim());
    if (uri == null ||
        !uri.hasAuthority ||
        (uri.scheme != 'http' && uri.scheme != 'https')) {
      return const BackgroundImportResult.failed(BackgroundFailure.invalidUrl);
    }
    final httpClient = client ?? http.Client();
    final ownsClient = client == null;
    try {
      final request = http.Request('GET', uri);
      final response = await httpClient
          .send(request)
          .timeout(const Duration(seconds: 30));
      if (response.statusCode != 200) {
        return const BackgroundImportResult.failed(
          BackgroundFailure.downloadFailed,
        );
      }
      final total = response.contentLength;
      final builder = BytesBuilder(copy: false);
      var received = 0;
      await for (final chunk in response.stream) {
        received += chunk.length;
        if (received > maxDownloadBytes) {
          return const BackgroundImportResult.failed(
            BackgroundFailure.tooLarge,
          );
        }
        builder.add(chunk);
        onProgress?.call(total != null && total > 0 ? received / total : null);
      }
      final bytes = builder.takeBytes();
      final format = CoverCache.imageFormatFromHeader(bytes);
      if (format == null) {
        return const BackgroundImportResult.failed(
          BackgroundFailure.unreadableImage,
        );
      }
      onProgress?.call(1);
      final path = await _storeBytes('url', bytes, format);
      return BackgroundImportResult.success(path);
    } on Object {
      return const BackgroundImportResult.failed(
        BackgroundFailure.downloadFailed,
      );
    } finally {
      if (ownsClient) {
        httpClient.close();
      }
    }
  }

  /// Resolves a show image, preferring the local banner, then cover, then the
  /// AniList banner URL cached by [CoverCache].
  Future<LibraryBackground?> resolveLibrary(Show show) async {
    final banner = show.bannerPath;
    if (_isUsable(banner)) {
      return LibraryBackground(
        path: banner!,
        source: BackgroundLibrarySource.banner,
      );
    }
    final cover = show.coverPath;
    if (_isUsable(cover)) {
      return LibraryBackground(
        path: cover!,
        source: BackgroundLibrarySource.cover,
      );
    }
    final anilist = show.metadata['anilist'];
    final url = anilist is Map ? anilist['banner'] : null;
    if (url is! String || url.trim().isEmpty) {
      return null;
    }
    final cache = CoverCache(coversDirectory, client: client);
    final key = 'banner_${show.anilistId ?? show.id}';
    final path = await cache.cacheStable(key, url.trim());
    if (path == null || !File(path).existsSync()) {
      return null;
    }
    return LibraryBackground(
      path: path,
      source: BackgroundLibrarySource.anilist,
    );
  }

  /// Downloads the banner for an AniList search result into `covers/`.
  ///
  /// The stable key lets repeated selections reuse the cached file. Returns
  /// `null` when the result has no banner or the download fails.
  Future<LibraryBackground?> downloadAniListBanner(AniListMedia media) async {
    final url = media.bannerUrl?.trim();
    if (url == null || url.isEmpty) {
      return null;
    }
    final cache = CoverCache(coversDirectory, client: client);
    final key = 'background_anilist_${media.id}';
    final path = await cache.cacheStable(key, url);
    if (path == null || !File(path).existsSync()) {
      return null;
    }
    return LibraryBackground(
      path: path,
      source: BackgroundLibrarySource.anilist,
    );
  }

  static bool _isUsable(String? path) {
    return path != null && path.isNotEmpty && File(path).existsSync();
  }

  Future<String> _storeBytes(
    String prefix,
    List<int> bytes,
    String format,
  ) async {
    await backgroundsDirectory.create(recursive: true);
    for (final extension in const ['jpg', 'jpeg', 'png', 'webp']) {
      if (extension == format) {
        continue;
      }
      final stale = File(
        p.join(backgroundsDirectory.path, '$prefix.$extension'),
      );
      if (stale.existsSync()) {
        await stale.delete();
      }
    }
    final target = File(p.join(backgroundsDirectory.path, '$prefix.$format'));
    final tmp = File('${target.path}.tmp');
    await tmp.writeAsBytes(bytes, flush: true);
    if (target.existsSync()) {
      await target.delete();
    }
    await tmp.rename(target.path);
    return target.path;
  }
}
