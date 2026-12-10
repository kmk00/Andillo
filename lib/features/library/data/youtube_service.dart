import 'dart:async';
import 'dart:io';

import 'package:andillo/core/app_paths.dart';
import 'package:andillo/core/media/yt_dlp_locator.dart';
import 'package:andillo/core/settings/settings_repository.dart';
import 'package:andillo/core/subtitles/models.dart';
import 'package:andillo/core/youtube/youtube_process_runner.dart';
import 'package:andillo/features/library/data/anilist_client.dart';
import 'package:andillo/features/library/data/library_repository.dart';
import 'package:andillo/features/library/domain/library_models.dart';
import 'package:andillo/features/library/domain/youtube_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

final Provider<YoutubeService> youtubeServiceProvider =
    Provider<YoutubeService>((ref) {
      final databasePath = ref.watch(databaseFilePathProvider);
      if (databasePath == null) {
        throw StateError('YouTube import requires a file-backed database');
      }
      final paths = AppPaths(Directory(p.dirname(databasePath)));
      return YoutubeService(
        mediaDirectory: paths.mediaDirectory,
        coverCache: CoverCache(paths.coversDirectory),
      );
    });

class YoutubeException implements Exception {
  const YoutubeException(this.message);

  final String message;

  @override
  String toString() => message;
}

class YoutubeImportException extends YoutubeException {
  const YoutubeImportException(super.message);
}

class YoutubeCancelledException extends YoutubeException {
  const YoutubeCancelledException() : super('YouTube import was cancelled');
}

class YoutubeProcessException extends YoutubeException {
  const YoutubeProcessException(super.message);
}

class YoutubeCancellation {
  bool _cancelled = false;
  YoutubeProcessHandle? _process;

  bool get isCancelled => _cancelled;

  void cancel() {
    _cancelled = true;
    _process?.kill();
  }

  void bind(YoutubeProcessHandle process) {
    _process = process;
    if (_cancelled) {
      process.kill();
    }
  }

  void unbind() {
    _process = null;
  }
}

enum YoutubeImportStage {
  preparing,
  downloading,
  processing,
  registering,
  done,
}

class YoutubeImportProgress {
  const YoutubeImportProgress(this.stage, this.message, {this.fraction});

  final YoutubeImportStage stage;
  final String message;
  final double? fraction;
}

class YoutubeImportResult {
  const YoutubeImportResult({
    required this.show,
    required this.episode,
    required this.createdShow,
    this.subtitle,
  });

  final Show show;
  final Episode episode;
  final bool createdShow;
  final SubtitleTrack? subtitle;

  bool get captionsImported => subtitle != null;
}

/// Searches YouTube through yt-dlp and imports a selected video into the
/// app-managed media directory.
class YoutubeService {
  YoutubeService({
    required this.mediaDirectory,
    YtDlpLocator? locator,
    YoutubeProcessRunner? runner,
    this.coverCache,
    Uuid? uuid,
    DateTime Function()? clock,
    this.searchRateLimit = const Duration(milliseconds: 1200),
  }) : _locator = locator ?? YtDlpLocator(),
       _runner = runner ?? const IoYoutubeProcessRunner(),
       _uuid = uuid ?? const Uuid(),
       _clock = clock ?? DateTime.now;

  static const defaultSearchLimit = 20;
  static const _mediaExtensions = {
    '.mp4',
    '.mkv',
    '.webm',
    '.m4a',
    '.mp3',
    '.opus',
    '.ogg',
    '.aac',
    '.mov',
  };
  static const _subtitleExtensions = {'.srt', '.vtt', '.ass', '.ssa'};

  final Directory mediaDirectory;
  final Duration searchRateLimit;
  final CoverCache? coverCache;
  final YtDlpLocator _locator;
  final YoutubeProcessRunner _runner;
  final Uuid _uuid;
  final DateTime Function() _clock;

  DateTime? _lastSearch;

  Future<YtDlpAvailability> detect({String? executable}) {
    return _locator.detect(executable: executable);
  }

  Future<List<YoutubeVideo>> search(
    String query, {
    int limit = defaultSearchLimit,
    bool japaneseOnly = true,
    String? executable,
    YoutubeCancellation? cancellation,
  }) async {
    final clean = query.trim();
    if (clean.isEmpty) {
      return const [];
    }
    _throwIfCancelled(cancellation);
    final path = await _locator.resolveExecutable(executable: executable);
    await _respectSearchRateLimit();
    _throwIfCancelled(cancellation);
    final output = await _capture(
      path,
      [
        'ytsearch$limit:$clean',
        '--dump-single-json',
        '--flat-playlist',
        '--no-warnings',
      ],
      cancellation: cancellation,
      operation: 'YouTube search',
    );
    if (output.trim().isEmpty) {
      return const [];
    }
    final videos = YoutubeJsonParser.parseSearch(output);
    if (!japaneseOnly) {
      return videos;
    }
    return videos.where((video) => video.isJapanese).toList(growable: false);
  }

  Future<YoutubeVideo> resolveUrl(
    String input, {
    String? executable,
    YoutubeCancellation? cancellation,
  }) async {
    final url = _normalizeUrl(input);
    _throwIfCancelled(cancellation);
    final path = await _locator.resolveExecutable(executable: executable);
    final output = await _capture(
      path,
      [url, '--dump-single-json', '--no-playlist', '--no-warnings'],
      cancellation: cancellation,
      operation: 'YouTube URL lookup',
    );
    return YoutubeJsonParser.parseVideo(output);
  }

  Future<YoutubeImportResult> importVideo({
    required YoutubeVideo video,
    required LibraryRepository repository,
    bool audioOnly = false,
    bool preferExistingSubtitles = true,
    String? executable,
    YoutubeCancellation? cancellation,
    void Function(YoutubeImportProgress progress)? onProgress,
  }) async {
    _throwIfCancelled(cancellation);
    onProgress?.call(
      const YoutubeImportProgress(
        YoutubeImportStage.preparing,
        'Preparing yt-dlp…',
      ),
    );
    final path = await _locator.resolveExecutable(executable: executable);
    await mediaDirectory.create(recursive: true);
    final safeId = video.id.replaceAll(RegExp('[^A-Za-z0-9_-]'), '_');
    final base =
        'youtube_${safeId.isEmpty ? 'video' : safeId}_'
        '${_clock().millisecondsSinceEpoch}';
    final template = p.join(mediaDirectory.path, '$base.%(ext)s');
    final arguments = _downloadArguments(
      video.url,
      template,
      audioOnly: audioOnly,
      preferExistingSubtitles: preferExistingSubtitles,
    );

    final stdout = StringBuffer();
    final stderr = StringBuffer();
    late final YoutubeProcessHandle handle;
    try {
      handle = await _runner.start(path, arguments);
    } on ProcessException catch (error) {
      throw YoutubeImportException('Could not start yt-dlp: ${error.message}');
    }
    cancellation?.bind(handle);
    final stdoutDone = handle.stdoutLines
        .listen(stdout.writeln)
        .asFuture<void>();
    final stderrDone = handle.stderrLines.listen((line) {
      stderr.writeln(line);
      final fraction = _parseProgress(line);
      if (fraction != null) {
        onProgress?.call(
          YoutubeImportProgress(
            YoutubeImportStage.downloading,
            line.trim(),
            fraction: fraction,
          ),
        );
      }
    }).asFuture<void>();

    var exitCode = -1;
    try {
      exitCode = await handle.exitCode.timeout(
        const Duration(hours: 2),
        onTimeout: () {
          handle.kill();
          return -1;
        },
      );
    } finally {
      cancellation?.unbind();
      await Future.wait([stdoutDone, stderrDone]);
    }

    if (cancellation?.isCancelled ?? false) {
      await _cleanup(base);
      throw const YoutubeCancelledException();
    }
    if (exitCode != 0) {
      await _cleanup(base);
      throw YoutubeImportException(
        'yt-dlp failed (exit $exitCode): ${_tail(stderr.toString())}',
      );
    }

    onProgress?.call(
      const YoutubeImportProgress(
        YoutubeImportStage.processing,
        'Checking downloaded files…',
      ),
    );
    final media = await _findDownloadedMedia(base);
    if (media == null) {
      await _cleanup(base);
      throw const YoutubeImportException(
        'yt-dlp finished but no playable media file was produced.',
      );
    }
    final subtitle = preferExistingSubtitles
        ? await _findSubtitleFile(base)
        : null;
    final thumbnailPath = await _cacheThumbnail(video);
    if (cancellation?.isCancelled ?? false) {
      await _cleanup(base);
      throw const YoutubeCancelledException();
    }

    onProgress?.call(
      const YoutubeImportProgress(
        YoutubeImportStage.registering,
        'Adding the video to the library…',
      ),
    );
    final result = await _register(
      repository: repository,
      video: video,
      media: media,
      subtitle: subtitle,
      thumbnailPath: thumbnailPath,
    );
    onProgress?.call(
      const YoutubeImportProgress(YoutubeImportStage.done, 'Import complete'),
    );
    return result;
  }

  List<String> _downloadArguments(
    String url,
    String template, {
    required bool audioOnly,
    required bool preferExistingSubtitles,
  }) {
    return [
      '--no-playlist',
      '--newline',
      '--no-warnings',
      '--progress',
      '-o',
      template,
      if (audioOnly) ...[
        '-f',
        'bestaudio/best',
        '-x',
        '--audio-format',
        'm4a',
      ] else ...[
        '-f',
        'bv*[ext=mp4]+ba[ext=m4a]/b[ext=mp4]/b',
        '--merge-output-format',
        'mp4',
      ],
      if (preferExistingSubtitles) ...[
        '--write-subs',
        '--sub-langs',
        'ja',
        '--sub-format',
        'srt/best',
      ],
      url,
    ];
  }

  Future<YoutubeImportResult> _register({
    required LibraryRepository repository,
    required YoutubeVideo video,
    required File media,
    required File? subtitle,
    required String? thumbnailPath,
  }) async {
    final now = DateTime.now();
    final channel = video.channel?.trim();
    final channelId = video.channelId?.trim();
    final shows = await repository.getShows();
    Show? show;
    for (final candidate in shows) {
      if (candidate.metadata['source'] != 'youtube') {
        continue;
      }
      final sameChannelId =
          channelId != null &&
          channelId.isNotEmpty &&
          candidate.metadata['channelId'] == channelId;
      final sameChannel =
          channel != null &&
          channel.isNotEmpty &&
          candidate.metadata['channel'] == channel;
      final fallbackVirtual =
          (channel == null || channel.isEmpty) && candidate.title == 'YouTube';
      if (sameChannelId || sameChannel || fallbackVirtual) {
        show = candidate;
        break;
      }
    }

    var createdShow = false;
    if (show == null) {
      show = Show(
        id: _uuid.v4(),
        title: video.channelOrFallback,
        description: 'Videos imported from YouTube.',
        format: 'YouTube',
        coverPath: thumbnailPath,
        metadata: {
          'source': 'youtube',
          'channel': channel,
          'channelUrl': video.channelUrl,
          'channelId': channelId,
          'coverUrl': video.thumbnailUrl,
          'createdFrom': video.url,
        },
        createdAt: now,
        updatedAt: now,
      );
      await repository.upsertShow(show);
      createdShow = true;
    } else if (thumbnailPath != null &&
        (show.coverPath == null || !File(show.coverPath!).existsSync())) {
      show = show.copyWith(coverPath: thumbnailPath, updatedAt: now);
      await repository.upsertShow(show);
    }

    final existingEpisodes = await repository.getEpisodes(show.id);
    var maxNumber = 0.0;
    for (final episode in existingEpisodes) {
      final number = episode.number;
      if (number != null && number > maxNumber) {
        maxNumber = number;
      }
    }
    final number = existingEpisodes.isEmpty
        ? 1.0
        : (maxNumber > 0 ? maxNumber + 1 : existingEpisodes.length + 1.0);
    final episode = Episode(
      id: _uuid.v4(),
      showId: show.id,
      number: number,
      title: video.title,
      videoPath: media.path,
      thumbnailPath: thumbnailPath,
      duration: video.duration,
      addedAt: now,
      updatedAt: now,
      metadata: video.toMetadata(
        importedAt: now.toIso8601String(),
        thumbnailPath: thumbnailPath,
        captionsImported: subtitle != null,
      ),
    );
    await repository.upsertEpisode(episode);

    SubtitleTrack? track;
    if (subtitle != null) {
      final extension = p.extension(subtitle.path).toLowerCase();
      track = SubtitleTrack(
        id: _uuid.v4(),
        episodeId: episode.id,
        format: switch (extension) {
          '.srt' => SubtitleFormat.srt,
          '.vtt' => SubtitleFormat.vtt,
          _ => SubtitleFormat.ass,
        },
        path: subtitle.path,
        isPrimary: true,
        createdAt: now,
        metadata: {
          'origin': 'youtube',
          'sourceUrl': video.url,
          'captions': 'youtube',
        },
      );
      await repository.upsertTrack(track);
    }
    return YoutubeImportResult(
      show: show,
      episode: episode,
      createdShow: createdShow,
      subtitle: track,
    );
  }

  Future<String?> _cacheThumbnail(YoutubeVideo video) async {
    final cache = coverCache;
    final url = video.thumbnailUrl;
    if (cache == null || url == null || url.trim().isEmpty) {
      return null;
    }
    try {
      return await cache.cacheUrl('yt_${video.id}', url);
    } on Object {
      return null;
    }
  }

  Future<File?> _findDownloadedMedia(String base) async {
    final candidates = <(File, int)>[];
    try {
      await for (final entity in mediaDirectory.list(followLinks: false)) {
        if (entity is! File) {
          continue;
        }
        final name = p.basename(entity.path);
        if (!name.startsWith('$base.')) {
          continue;
        }
        if (!_mediaExtensions.contains(p.extension(name).toLowerCase())) {
          continue;
        }
        final size = await entity.length();
        if (size > 0) {
          candidates.add((entity, size));
        }
      }
    } on FileSystemException {
      return null;
    }
    if (candidates.isEmpty) {
      return null;
    }
    candidates.sort((a, b) => b.$2.compareTo(a.$2));
    return candidates.first.$1;
  }

  Future<File?> _findSubtitleFile(String base) async {
    final candidates = <(File, int)>[];
    try {
      await for (final entity in mediaDirectory.list(followLinks: false)) {
        if (entity is! File) {
          continue;
        }
        final name = p.basename(entity.path);
        if (!name.startsWith('$base.')) {
          continue;
        }
        if (!_subtitleExtensions.contains(p.extension(name).toLowerCase())) {
          continue;
        }
        final size = await entity.length();
        if (size > 0) {
          final score = name.contains('.ja.') ? 1 : 0;
          candidates.add((entity, score));
        }
      }
    } on FileSystemException {
      return null;
    }
    if (candidates.isEmpty) {
      return null;
    }
    candidates.sort((a, b) => b.$2.compareTo(a.$2));
    return candidates.first.$1;
  }

  Future<void> _cleanup(String base) async {
    try {
      await for (final entity in mediaDirectory.list(followLinks: false)) {
        if (entity is! File) {
          continue;
        }
        if (p.basename(entity.path).startsWith('$base.')) {
          await entity.delete();
        }
      }
    } on FileSystemException {
      // Best effort: a locked partial file must never become an episode.
    }
  }

  Future<String> _capture(
    String executable,
    List<String> arguments, {
    required String operation,
    YoutubeCancellation? cancellation,
  }) async {
    late final YoutubeProcessHandle handle;
    try {
      handle = await _runner.start(executable, arguments);
    } on ProcessException catch (error) {
      throw YoutubeProcessException('Could not start yt-dlp: ${error.message}');
    }
    cancellation?.bind(handle);
    final stdout = StringBuffer();
    final stderr = StringBuffer();
    final stdoutDone = handle.stdoutLines
        .listen(stdout.writeln)
        .asFuture<void>();
    final stderrDone = handle.stderrLines
        .listen(stderr.writeln)
        .asFuture<void>();
    var exitCode = -1;
    try {
      exitCode = await handle.exitCode.timeout(
        const Duration(minutes: 2),
        onTimeout: () {
          handle.kill();
          return -1;
        },
      );
    } finally {
      cancellation?.unbind();
      await Future.wait([stdoutDone, stderrDone]);
    }
    if (cancellation?.isCancelled ?? false) {
      throw const YoutubeCancelledException();
    }
    if (exitCode != 0) {
      throw YoutubeProcessException(
        '$operation failed (exit $exitCode): ${_tail(stderr.toString())}',
      );
    }
    return stdout.toString();
  }

  Future<void> _respectSearchRateLimit() async {
    final last = _lastSearch;
    if (last != null && searchRateLimit > Duration.zero) {
      final elapsed = _clock().difference(last);
      if (elapsed < searchRateLimit) {
        await Future<void>.delayed(searchRateLimit - elapsed);
      }
    }
    _lastSearch = _clock();
  }

  String _normalizeUrl(String input) {
    final clean = input.trim();
    if (clean.isEmpty) {
      throw const YoutubeException('Enter a YouTube URL.');
    }
    if (RegExp(r'^[A-Za-z0-9_-]{11}$').hasMatch(clean)) {
      return 'https://www.youtube.com/watch?v=$clean';
    }
    final uri = Uri.tryParse(clean);
    if (uri == null ||
        (uri.scheme != 'http' && uri.scheme != 'https') ||
        uri.host.isEmpty) {
      throw const YoutubeException('Enter a valid YouTube URL (https://…).');
    }
    return clean;
  }

  static double? _parseProgress(String line) {
    final match = RegExp(r'\[download\]\s+(\d+(?:\.\d+)?)%').firstMatch(line);
    if (match == null) {
      return null;
    }
    final value = double.tryParse(match.group(1)!);
    if (value == null) {
      return null;
    }
    return (value / 100).clamp(0, 1);
  }

  static String _tail(String value, {int max = 1200}) {
    final clean = value.trim();
    return clean.length <= max ? clean : clean.substring(clean.length - max);
  }

  static void _throwIfCancelled(YoutubeCancellation? cancellation) {
    if (cancellation?.isCancelled ?? false) {
      throw const YoutubeCancelledException();
    }
  }
}
