import 'dart:io';

import 'package:andillo/core/media/clip_spec.dart';
import 'package:andillo/core/media/ffmpeg_runner.dart';
import 'package:andillo/core/media/media_models.dart';
import 'package:andillo/core/media/media_probe.dart';
import 'package:path/path.dart' as p;

class MediaGenerationResult {
  const MediaGenerationResult({
    required this.file,
    required this.kind,
    required this.info,
  });

  final File file;
  final MediaKind kind;
  final MediaInfo info;
}

class ClipGenerator {
  ClipGenerator({
    required this.runner,
    required this.probe,
    this.workDirectory,
  });

  final FfmpegRunner runner;
  final MediaProbe probe;
  final Directory? workDirectory;

  Future<MediaGenerationResult> generateAudio(
    ClipSpec spec, {
    void Function(double progress)? onProgress,
    bool Function()? isCancelled,
  }) async {
    final source = await probe.probe(spec.sourcePath);
    final range = spec.resolve(source);
    final file = await _tempFile('audio', 'm4a');
    final fadeFilter = spec.fade
        ? 'afade=t=in:st=0:d=0.03,'
              'afade=t=out:st=${range.seconds - 0.03}:d=0.03'
        : null;
    await runner.run(
      [
        '-y',
        '-progress',
        'pipe:1',
        '-nostats',
        '-ss',
        range.startLabel,
        '-i',
        spec.sourcePath,
        '-t',
        range.durationLabel,
        '-map',
        '0:a:${spec.audioTrack}?',
        '-vn',
        if (fadeFilter != null) ...['-af', fadeFilter],
        '-c:a',
        'aac',
        '-b:a',
        '96k',
        '-ac',
        '2',
        file.path,
      ],
      onProgress: _progress(range, onProgress),
      isCancelled: isCancelled,
    );
    return await _result(file, MediaKind.audio);
  }

  Future<MediaGenerationResult> generateImage(
    ClipSpec spec, {
    bool Function()? isCancelled,
  }) async {
    final source = await probe.probe(spec.sourcePath);
    final range = spec.resolve(source);
    final file = await _tempFile('image', 'webp');
    await runner.run(
      [
        '-y',
        '-ss',
        ClipRange.label(range.screenshot),
        '-i',
        spec.sourcePath,
        '-frames:v',
        '1',
        '-an',
        '-vf',
        "scale='min(1280,iw)':-2",
        '-c:v',
        'libwebp',
        '-quality',
        '85',
        file.path,
      ],
      timeout: const Duration(minutes: 2),
      isCancelled: isCancelled,
    );
    return await _result(file, MediaKind.image);
  }

  Future<MediaGenerationResult> generateVideo(
    ClipSpec spec, {
    void Function(double progress)? onProgress,
    bool Function()? isCancelled,
  }) async {
    final source = await probe.probe(spec.sourcePath);
    final range = spec.resolve(source);
    final file = await _tempFile('video', 'mp4');
    await runner.run(
      [
        '-y',
        '-progress',
        'pipe:1',
        '-nostats',
        '-ss',
        range.startLabel,
        '-i',
        spec.sourcePath,
        '-t',
        range.durationLabel,
        '-map',
        '0:v:0',
        '-map',
        '0:a:${spec.audioTrack}?',
        '-vf',
        "scale=-2:'min(${spec.videoHeight},ih)'",
        '-c:v',
        'libx264',
        '-preset',
        'veryfast',
        '-crf',
        '${spec.crf}',
        '-pix_fmt',
        'yuv420p',
        '-c:a',
        'aac',
        '-b:a',
        '96k',
        '-ac',
        '2',
        '-movflags',
        '+faststart',
        '-avoid_negative_ts',
        'make_zero',
        file.path,
      ],
      onProgress: _progress(range, onProgress),
      isCancelled: isCancelled,
    );
    return await _result(file, MediaKind.video);
  }

  void Function(Duration)? _progress(
    ClipRange range,
    void Function(double progress)? onProgress,
  ) {
    if (onProgress == null) {
      return null;
    }
    final total = range.duration.inMicroseconds;
    return (outTime) {
      if (total <= 0) {
        onProgress(0);
        return;
      }
      onProgress((outTime.inMicroseconds / total).clamp(0, 1));
    };
  }

  Future<File> _tempFile(String prefix, String extension) async {
    final directory =
        workDirectory ??
        await Directory.systemTemp.createTemp('andillo-media-');
    await directory.create(recursive: true);
    return File(
      p.join(
        directory.path,
        '$prefix-${DateTime.now().microsecondsSinceEpoch}.$extension',
      ),
    );
  }

  Future<MediaGenerationResult> _result(File file, MediaKind kind) async {
    if (!file.existsSync() || await file.length() == 0) {
      throw FfmpegFailure(
        exitCode: -1,
        stderr: 'Output file is missing or empty: ${file.path}',
      );
    }
    final info = await probe.probe(file.path);
    return MediaGenerationResult(file: file, kind: kind, info: info);
  }
}
