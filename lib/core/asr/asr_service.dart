import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:andillo/core/asr/asr_models.dart';
import 'package:andillo/core/asr/whisper_cli_locator.dart';
import 'package:andillo/core/media/ffmpeg_locator.dart';
import 'package:andillo/core/subtitles/subtitle_loader.dart';
import 'package:path/path.dart' as p;

typedef AsrProgressCallback = void Function(AsrProgress progress);

/// Runs local speech recognition with a Whisper-compatible CLI.
///
/// The service never pretends to have a working model: if either the CLI or the
/// model is missing it throws [AsrUnavailableException] so the UI can show an
/// explicit "not installed" state.
class AsrService {
  AsrService({
    FfmpegLocator? ffmpeg,
    WhisperCliLocator? locator,
    this.timeout = const Duration(minutes: 30),
  }) : _ffmpeg = ffmpeg ?? FfmpegLocator(),
       _locator = locator ?? WhisperCliLocator();

  final FfmpegLocator _ffmpeg;
  final WhisperCliLocator _locator;
  final Duration timeout;

  Future<AsrAvailability> check({String? executable, String? modelPath}) {
    return _locator.detect(executable: executable, modelPath: modelPath);
  }

  Future<AsrResult> generate({
    required File media,
    required File output,
    String language = 'ja',
    int audioTrack = 0,
    String? executable,
    String? modelPath,
    AsrCancellation? cancellation,
    AsrProgressCallback? onProgress,
  }) async {
    onProgress?.call(
      const AsrProgress(AsrStage.checking, 'Checking Whisper installation…'),
    );
    final availability = await check(
      executable: executable,
      modelPath: modelPath,
    );
    if (!availability.available) {
      throw AsrUnavailableException(availability.label);
    }
    if (!media.existsSync()) {
      throw AsrException('Media file not found: ${media.path}');
    }
    final ffmpeg = await _ffmpeg.resolveFfmpeg();
    if (ffmpeg == null) {
      throw const AsrUnavailableException(
        'ffmpeg is required to extract audio for speech recognition',
      );
    }

    final temp = await Directory.systemTemp.createTemp('andillo-asr-');
    try {
      final wav = File(p.join(temp.path, 'audio.wav'));
      onProgress?.call(
        const AsrProgress(AsrStage.extractingAudio, 'Extracting 16 kHz audio…'),
      );
      await _extractAudio(
        ffmpeg,
        media.path,
        wav.path,
        audioTrack: audioTrack,
        cancellation: cancellation,
      );
      if (cancellation?.isCancelled == true) {
        throw const AsrCancelledException();
      }
      onProgress?.call(
        AsrProgress(
          AsrStage.transcribing,
          'Transcribing with ${p.basename(availability.executable!)}…',
        ),
      );
      final srt = await _transcribe(
        executable: availability.executable!,
        modelPath: availability.modelPath!,
        wav: wav,
        language: language,
        temp: temp,
        cancellation: cancellation,
        onProgress: onProgress,
      );
      if (cancellation?.isCancelled == true) {
        throw const AsrCancelledException();
      }
      final document = await SubtitleLoader.load(srt.path);
      if (document.lines.isEmpty) {
        throw const AsrException(
          'Speech recognition produced no subtitle lines. Check the model '
          'and audio track.',
        );
      }
      onProgress?.call(
        const AsrProgress(AsrStage.registering, 'Saving subtitle track…'),
      );
      await output.parent.create(recursive: true);
      await srt.copy(output.path);
      onProgress?.call(
        AsrProgress(AsrStage.done, 'Generated ${document.lines.length} lines'),
      );
      return AsrResult(file: output, segments: document.lines.length);
    } finally {
      if (temp.existsSync()) {
        await temp.delete(recursive: true);
      }
    }
  }

  Future<void> _extractAudio(
    String ffmpeg,
    String input,
    String output, {
    int audioTrack = 0,
    AsrCancellation? cancellation,
  }) async {
    final process = await Process.start(ffmpeg, [
      '-y',
      '-i',
      input,
      '-map',
      '0:a:$audioTrack?',
      '-vn',
      '-ac',
      '1',
      '-ar',
      '16000',
      '-c:a',
      'pcm_s16le',
      output,
    ]);
    cancellation?.bind(process);
    final stderrBuffer = StringBuffer();
    final stderrDone = process.stderr
        .transform(utf8.decoder)
        .listen(stderrBuffer.write)
        .asFuture<void>();
    final exitCode = await process.exitCode.timeout(
      const Duration(minutes: 10),
      onTimeout: () {
        process.kill();
        return -1;
      },
    );
    await stderrDone;
    cancellation?.unbind();
    if (cancellation?.isCancelled == true) {
      throw const AsrCancelledException();
    }
    if (exitCode != 0) {
      throw AsrException(
        'ffmpeg could not extract audio (exit $exitCode): '
        '${_tail(stderrBuffer.toString())}',
      );
    }
  }

  Future<File> _transcribe({
    required String executable,
    required String modelPath,
    required File wav,
    required String language,
    required Directory temp,
    AsrCancellation? cancellation,
    AsrProgressCallback? onProgress,
  }) async {
    final name = p.basenameWithoutExtension(executable).toLowerCase();
    final isOpenAi = name == 'whisper';
    final outputBase = p.join(temp.path, 'transcript');
    final args = isOpenAi
        ? [
            '--model',
            modelPath,
            '--language',
            language,
            '--output_format',
            'srt',
            '--output_dir',
            temp.path,
            wav.path,
          ]
        : [
            '-m',
            modelPath,
            '-f',
            wav.path,
            '-l',
            language,
            '-osrt',
            '-of',
            outputBase,
            '-pp',
          ];
    final process = await Process.start(executable, args);
    cancellation?.bind(process);
    final stderrBuffer = StringBuffer();
    final stdoutDone = process.stdout
        .transform(utf8.decoder)
        .transform(const LineSplitter())
        .listen((line) {
          if (line.trim().isEmpty) {
            return;
          }
          onProgress?.call(AsrProgress(AsrStage.transcribing, line.trim()));
        })
        .asFuture<void>();
    final stderrDone = process.stderr
        .transform(utf8.decoder)
        .listen(stderrBuffer.write)
        .asFuture<void>();
    final exitCode = await process.exitCode.timeout(
      timeout,
      onTimeout: () {
        process.kill();
        return -1;
      },
    );
    await Future.wait([stdoutDone, stderrDone]);
    cancellation?.unbind();
    if (cancellation?.isCancelled == true) {
      throw const AsrCancelledException();
    }
    if (exitCode != 0) {
      throw AsrException(
        'Whisper failed (exit $exitCode): ${_tail(stderrBuffer.toString())}',
      );
    }
    final candidates = isOpenAi
        ? [
            File(
              p.join(temp.path, '${p.basenameWithoutExtension(wav.path)}.srt'),
            ),
          ]
        : [File('$outputBase.srt'), File(p.join(temp.path, 'transcript.srt'))];
    for (final candidate in candidates) {
      if (candidate.existsSync()) {
        return candidate;
      }
    }
    throw const AsrException(
      'Whisper finished but did not write an SRT file. This build may use '
      'different CLI flags; configure a whisper.cpp or OpenAI-compatible '
      'Whisper CLI.',
    );
  }

  static String _tail(String value, {int max = 1200}) {
    final clean = value.trim();
    return clean.length <= max ? clean : clean.substring(clean.length - max);
  }
}
