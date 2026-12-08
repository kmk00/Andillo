import 'dart:io';
import 'dart:math';

import 'package:andillo/core/media/ffmpeg_locator.dart';
import 'package:andillo/core/media/ffmpeg_runner.dart';
import 'package:andillo/core/media/media_probe.dart';
import 'package:andillo/core/settings/settings_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

final Provider<EpisodeThumbnailService> episodeThumbnailServiceProvider =
    Provider<EpisodeThumbnailService>((ref) {
      final databasePath = ref.watch(databaseFilePathProvider);
      if (databasePath == null) {
        throw StateError('Episode thumbnails require a file-backed database');
      }
      final locator = FfmpegLocator();
      return EpisodeThumbnailService(
        Directory(p.join(p.dirname(databasePath), 'thumbnails')),
        runner: FfmpegRunner(locator),
        probe: MediaProbe(locator),
      );
    });

class EpisodeThumbnailService {
  EpisodeThumbnailService(
    this.directory, {
    required this.runner,
    required this.probe,
    Random? random,
  }) : _random = random ?? Random();

  final Directory directory;
  final FfmpegRunner runner;
  final MediaProbe probe;
  final Random _random;

  Future<String?> generate({
    required String episodeId,
    required String videoPath,
    Duration? duration,
  }) async {
    final source = File(videoPath);
    if (!source.existsSync()) {
      return null;
    }
    var total = duration ?? Duration.zero;
    if (total <= Duration.zero) {
      try {
        final info = await probe.probe(videoPath);
        total = Duration(milliseconds: info.durationMs);
      } on Object {
        return null;
      }
    }
    if (total <= Duration.zero) {
      return null;
    }
    await directory.create(recursive: true);
    final safeId = episodeId.replaceAll(RegExp('[^a-zA-Z0-9_-]'), '_');
    final target = File(p.join(directory.path, '$safeId.webp'));
    final tmp = File('${target.path}.tmp.webp');
    if (tmp.existsSync()) {
      await tmp.delete();
    }
    final startMs =
        (total.inMilliseconds * (0.12 + _random.nextDouble() * 0.76))
            .round()
            .clamp(
              0,
              (total.inMilliseconds - 1).clamp(0, total.inMilliseconds),
            );
    final seconds = (startMs / 1000).toStringAsFixed(3);
    try {
      await runner.run([
        '-y',
        '-ss',
        seconds,
        '-i',
        videoPath,
        '-frames:v',
        '1',
        '-vf',
        "scale='min(480,iw)':-2",
        '-c:v',
        'libwebp',
        '-quality',
        '82',
        tmp.path,
      ], timeout: const Duration(minutes: 2));
      if (!tmp.existsSync() || await tmp.length() == 0) {
        return null;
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

  Future<void> delete(String path) async {
    final file = File(path);
    if (file.existsSync()) {
      await file.delete();
    }
  }
}
