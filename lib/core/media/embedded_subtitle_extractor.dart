import 'dart:io';

import 'package:andillo/core/media/ffmpeg_locator.dart';
import 'package:andillo/core/media/ffmpeg_runner.dart';
import 'package:andillo/core/media/media_probe.dart';
import 'package:path/path.dart' as p;

class EmbeddedSubtitleFailure implements Exception {
  const EmbeddedSubtitleFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Extracts an embedded text subtitle stream into a temporary ASS file so the
/// player can render it through its own overlay (and dictionary hover).
class EmbeddedSubtitleExtractor {
  EmbeddedSubtitleExtractor(
    this._locator, {
    FfmpegRunner? runner,
    this.timeout = const Duration(seconds: 90),
  }) : _runner = runner ?? FfmpegRunner(_locator);

  final FfmpegLocator _locator;
  final FfmpegRunner _runner;
  final Duration timeout;

  Future<File> extractTrack(
    String videoPath,
    MediaStreamInfo track, {
    Directory? workDirectory,
  }) {
    if (!track.isTextSubtitle) {
      throw EmbeddedSubtitleFailure(
        'Subtitle stream ${track.index} (${track.codec ?? 'unknown'}) is '
        'bitmap-based or unsupported by the overlay.',
      );
    }
    return extract(
      videoPath: videoPath,
      streamIndex: track.index,
      workDirectory: workDirectory,
    );
  }

  Future<File> extract({
    required String videoPath,
    required int streamIndex,
    Directory? workDirectory,
  }) async {
    final ffmpeg = await _locator.resolveFfmpeg();
    if (ffmpeg == null) {
      throw const EmbeddedSubtitleFailure('ffmpeg executable not found');
    }
    final directory =
        workDirectory ??
        await Directory.systemTemp.createTemp('andillo-embedded-subs-');
    await directory.create(recursive: true);
    final output = File(
      p.join(directory.path, 'embedded-subtitle-$streamIndex.ass'),
    );
    try {
      await _runner.run([
        '-v',
        'error',
        '-y',
        '-i',
        videoPath,
        '-map',
        '0:$streamIndex',
        '-c:s',
        'ass',
        '-f',
        'ass',
        output.path,
      ], timeout: timeout);
      if (!output.existsSync() || output.lengthSync() == 0) {
        throw const EmbeddedSubtitleFailure(
          'Extraction produced an empty subtitle file.',
        );
      }
      return output;
    } on FfmpegCancelled {
      throw const EmbeddedSubtitleFailure('Subtitle extraction was cancelled.');
    } on FfmpegFailure catch (error) {
      throw EmbeddedSubtitleFailure('ffmpeg failed: $error');
    }
  }
}
