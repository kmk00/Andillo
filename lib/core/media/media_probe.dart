import 'dart:convert';
import 'dart:io';

import 'package:andillo/core/media/ffmpeg_locator.dart';
import 'package:path/path.dart' as p;

class MediaProbeFailure implements Exception {
  const MediaProbeFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

class MediaStreamInfo {
  const MediaStreamInfo({
    required this.index,
    required this.type,
    this.codec,
    this.width,
    this.height,
    this.channels,
    this.language,
    this.title,
    this.isDefault = false,
    this.isForced = false,
  });

  final int index;
  final String type;
  final String? codec;
  final int? width;
  final int? height;
  final int? channels;
  final String? language;
  final String? title;
  final bool isDefault;
  final bool isForced;

  bool get isAudio => type == 'audio';
  bool get isVideo => type == 'video';
  bool get isSubtitle => type == 'subtitle';

  /// Text subtitle codecs that can be converted to ASS and rendered by our
  /// overlay. Bitmap formats (PGS/DVD) are deliberately excluded.
  static const textSubtitleCodecs = {
    'ass',
    'ssa',
    'subrip',
    'srt',
    'mov_text',
    'webvtt',
    'text',
  };

  bool get isTextSubtitle => isSubtitle && textSubtitleCodecs.contains(codec);
}

class MediaInfo {
  const MediaInfo({
    required this.path,
    required this.durationMs,
    required this.streams,
    this.sizeBytes,
  });

  final String path;
  final int durationMs;
  final List<MediaStreamInfo> streams;
  final int? sizeBytes;

  List<MediaStreamInfo> get audioStreams =>
      streams.where((stream) => stream.isAudio).toList(growable: false);

  List<MediaStreamInfo> get videoStreams =>
      streams.where((stream) => stream.isVideo).toList(growable: false);

  List<MediaStreamInfo> get subtitleStreams =>
      streams.where((stream) => stream.isSubtitle).toList(growable: false);
}

class MediaProbe {
  MediaProbe(this._locator, {this.timeout = const Duration(seconds: 30)});

  final FfmpegLocator _locator;
  final Duration timeout;

  Future<MediaInfo> probe(String path) async {
    final ffprobe = await _locator.resolveFfprobe();
    if (ffprobe == null) {
      throw const MediaProbeFailure('ffprobe executable not found');
    }
    if (!File(path).existsSync()) {
      throw MediaProbeFailure('Media file not found: $path');
    }
    const showEntries =
        'format=duration,size:'
        'stream=index,codec_type,codec_name,width,height,channels:'
        'stream_tags=language,title:'
        'stream_disposition=default,forced';
    final result = await Process.run(ffprobe, [
      '-v',
      'error',
      '-show_entries',
      showEntries,
      '-of',
      'json',
      path,
    ]).timeout(timeout);
    if (result.exitCode != 0) {
      throw MediaProbeFailure(
        'ffprobe failed (${result.exitCode}): ${result.stderr}',
      );
    }
    final decoded = jsonDecode(result.stdout as String);
    if (decoded is! Map) {
      throw const MediaProbeFailure('Unexpected ffprobe output');
    }
    final format = decoded['format'] is Map
        ? Map<String, dynamic>.from(decoded['format'] as Map)
        : const <String, dynamic>{};
    final durationSeconds = double.tryParse('${format['duration']}') ?? 0;
    final streams = <MediaStreamInfo>[];
    final rawStreams = decoded['streams'];
    if (rawStreams is List) {
      for (final raw in rawStreams) {
        if (raw is! Map) {
          continue;
        }
        final stream = Map<String, dynamic>.from(raw);
        final tags = stream['tags'] is Map
            ? Map<String, dynamic>.from(stream['tags'] as Map)
            : const <String, dynamic>{};
        final disposition = stream['disposition'] is Map
            ? Map<String, dynamic>.from(stream['disposition'] as Map)
            : const <String, dynamic>{};
        streams.add(
          MediaStreamInfo(
            index: stream['index'] is int ? stream['index'] as int : 0,
            type: '${stream['codec_type'] ?? ''}',
            codec: stream['codec_name'] as String?,
            width: stream['width'] is int ? stream['width'] as int : null,
            height: stream['height'] is int ? stream['height'] as int : null,
            channels: stream['channels'] is int
                ? stream['channels'] as int
                : null,
            language: tags['language'] as String?,
            title: tags['title'] as String?,
            isDefault: disposition['default'] == 1,
            isForced: disposition['forced'] == 1,
          ),
        );
      }
    }
    final size = int.tryParse('${format['size']}');
    return MediaInfo(
      path: p.normalize(path),
      durationMs: (durationSeconds * 1000).round(),
      streams: streams,
      sizeBytes: size,
    );
  }
}
