import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:andillo/core/media/ffmpeg_locator.dart';

class FfmpegCancelled implements Exception {
  const FfmpegCancelled();
}

class FfmpegFailure implements Exception {
  const FfmpegFailure({
    required this.exitCode,
    required this.stderr,
    this.stdout = '',
  });

  final int exitCode;
  final String stderr;
  final String stdout;

  @override
  String toString() {
    final tail = stderr.trim().split('\n').reversed.take(4).toList().reversed;
    return 'ffmpeg failed ($exitCode): ${tail.join(' | ')}';
  }
}

class FfmpegResult {
  const FfmpegResult({
    required this.exitCode,
    required this.stdout,
    required this.stderr,
  });

  final int exitCode;
  final String stdout;
  final String stderr;
}

class FfmpegRunner {
  FfmpegRunner(this.locator);

  final FfmpegLocator locator;

  Future<FfmpegResult> run(
    List<String> arguments, {
    Duration timeout = const Duration(minutes: 5),
    void Function(Duration outTime)? onProgress,
    bool Function()? isCancelled,
  }) async {
    final executable = await locator.resolveFfmpeg();
    if (executable == null) {
      throw const FfmpegNotFound('ffmpeg');
    }
    final process = await Process.start(executable, [
      '-hide_banner',
      '-nostdin',
      ...arguments,
    ]);
    final stdout = StringBuffer();
    final stderr = StringBuffer();
    final subscriptions = <StreamSubscription<String>>[];
    var cancelled = false;
    var timedOut = false;

    subscriptions
      ..add(
        process.stdout.transform(utf8.decoder).listen((chunk) {
          stdout.write(chunk);
          for (final line in chunk.split('\n')) {
            final value = _progressValue(line);
            if (value != null) {
              onProgress?.call(Duration(microseconds: value));
            }
          }
        }),
      )
      ..add(process.stderr.transform(utf8.decoder).listen(stderr.write));

    final cancelTimer = Timer.periodic(const Duration(milliseconds: 120), (_) {
      if (isCancelled?.call() ?? false) {
        cancelled = true;
        process.kill();
      }
    });
    final timeoutTimer = Timer(timeout, () {
      timedOut = true;
      process.kill(ProcessSignal.sigkill);
    });

    final exitCode = await process.exitCode;
    cancelTimer.cancel();
    timeoutTimer.cancel();
    for (final subscription in subscriptions) {
      await subscription.cancel();
    }

    if (cancelled) {
      throw const FfmpegCancelled();
    }
    if (timedOut) {
      throw FfmpegFailure(
        exitCode: exitCode,
        stderr: 'ffmpeg timed out after ${timeout.inSeconds}s\n$stderr',
        stdout: stdout.toString(),
      );
    }
    if (exitCode != 0) {
      throw FfmpegFailure(
        exitCode: exitCode,
        stderr: stderr.toString(),
        stdout: stdout.toString(),
      );
    }
    return FfmpegResult(
      exitCode: exitCode,
      stdout: stdout.toString(),
      stderr: stderr.toString(),
    );
  }

  static int? _progressValue(String line) {
    final trimmed = line.trim();
    for (final key in const ['out_time_us', 'out_time_ms']) {
      if (trimmed.startsWith('$key=')) {
        return int.tryParse(trimmed.substring(key.length + 1));
      }
    }
    if (trimmed.startsWith('out_time=')) {
      final parts = trimmed.substring('out_time='.length).split(':');
      if (parts.length == 3) {
        final hours = int.tryParse(parts[0]) ?? 0;
        final minutes = int.tryParse(parts[1]) ?? 0;
        final seconds = double.tryParse(parts[2]) ?? 0;
        return ((hours * 3600 + minutes * 60 + seconds) * 1000000).round();
      }
    }
    return null;
  }
}
