// Public named constructor parameters keep the documented API ergonomic.
// ignore_for_file: prefer_initializing_formals
import 'dart:io';

import 'package:andillo/core/media/clip_generator.dart';
import 'package:andillo/core/media/clip_spec.dart';
import 'package:andillo/features/quiz/domain/quiz_models.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

abstract interface class QuizClipService {
  Future<String> extract({
    required String quizId,
    required String questionId,
    required String sourcePath,
    required int startMs,
    required int endMs,
    int audioTrack = 0,
    void Function(double progress)? onProgress,
    bool Function()? isCancelled,
  });

  Future<void> deleteClips(String quizId);
}

class FfmpegQuizClipService implements QuizClipService {
  FfmpegQuizClipService(
    this._rootDirectory, {
    required ClipGenerator generator,
    Uuid? uuid,
  }) : _generator = generator,
       _uuid = uuid ?? const Uuid();

  final Directory _rootDirectory;
  final ClipGenerator _generator;
  // Kept for deterministic testing/injection and future temp-name needs.
  // ignore: unused_field
  final Uuid _uuid;

  @override
  Future<String> extract({
    required String quizId,
    required String questionId,
    required String sourcePath,
    required int startMs,
    required int endMs,
    int audioTrack = 0,
    void Function(double progress)? onProgress,
    bool Function()? isCancelled,
  }) async {
    final quizKey = _sanitize(quizId);
    final questionKey = _sanitize(questionId);
    final quizDirectory = Directory(p.join(_rootDirectory.path, quizKey));
    final target = File(p.join(quizDirectory.path, '$questionKey.mp4'));
    File? produced;
    var touchedTarget = false;
    try {
      if (sourcePath.trim().isEmpty || !File(sourcePath).existsSync()) {
        throw QuizException(
          QuizErrorCode.clipFailed,
          'Source video not found: $sourcePath',
        );
      }
      if (isCancelled?.call() ?? false) {
        throw const QuizException(
          QuizErrorCode.clipFailed,
          'Clip extraction cancelled',
        );
      }
      await quizDirectory.create(recursive: true);
      touchedTarget = true;
      if (target.existsSync()) {
        await target.delete();
      }
      final result = await _generator.generateVideo(
        ClipSpec(
          sourcePath: sourcePath,
          startMs: startMs,
          endMs: endMs,
          audioTrack: audioTrack,
          paddingMs: 0,
          videoHeight: 480,
          crf: 30,
        ),
        onProgress: onProgress,
        isCancelled: isCancelled,
      );
      final output = result.file;
      produced = output;
      if (isCancelled?.call() ?? false) {
        throw const QuizException(
          QuizErrorCode.clipFailed,
          'Clip extraction cancelled',
        );
      }
      if (!output.existsSync() || await output.length() == 0) {
        throw const QuizException(
          QuizErrorCode.clipFailed,
          'Clip output is missing or empty',
        );
      }
      try {
        await output.rename(target.path);
        produced = null;
      } on FileSystemException {
        await output.copy(target.path);
        try {
          await output.delete();
        } on FileSystemException {
          // Temp cleanup is best effort; the target was written successfully.
        }
        produced = null;
      }
      if (!target.existsSync() || await target.length() == 0) {
        throw const QuizException(
          QuizErrorCode.clipFailed,
          'Clip output is missing or empty',
        );
      }
      return target.path;
    } on QuizException {
      await _cleanup(
        produced: produced,
        target: target,
        touchedTarget: touchedTarget,
      );
      rethrow;
    } on Object catch (error) {
      await _cleanup(
        produced: produced,
        target: target,
        touchedTarget: touchedTarget,
      );
      throw QuizException(QuizErrorCode.clipFailed, '$error');
    }
  }

  @override
  Future<void> deleteClips(String quizId) async {
    final directory = Directory(p.join(_rootDirectory.path, _sanitize(quizId)));
    try {
      if (directory.existsSync()) {
        await directory.delete(recursive: true);
      }
    } on FileSystemException {
      // Cleanup is best effort; never block deleting the quiz itself.
    }
  }

  static String _sanitize(String value) {
    final cleaned = value.trim().replaceAll(RegExp('[^A-Za-z0-9_-]'), '_');
    return cleaned.isEmpty ? '_' : cleaned;
  }

  static Future<void> _cleanup({
    required File? produced,
    required File target,
    required bool touchedTarget,
  }) async {
    try {
      if (produced != null &&
          produced.path != target.path &&
          produced.existsSync()) {
        await produced.delete();
      }
    } on FileSystemException {
      // Ignore temp cleanup failures.
    }
    try {
      if (touchedTarget && target.existsSync()) {
        await target.delete();
      }
    } on FileSystemException {
      // Ignore partial output cleanup failures.
    }
  }
}
