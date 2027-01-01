import 'dart:io';

import 'package:andillo/core/media/clip_generator.dart';
import 'package:andillo/core/media/clip_spec.dart';
import 'package:andillo/core/media/ffmpeg_locator.dart';
import 'package:andillo/core/media/ffmpeg_runner.dart';
import 'package:andillo/core/media/media_models.dart';
import 'package:andillo/core/media/media_probe.dart';
import 'package:andillo/features/quiz/data/quiz_clip_service.dart';
import 'package:andillo/features/quiz/domain/quiz_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

class _FakeClipGenerator extends ClipGenerator {
  _FakeClipGenerator(this.outputDirectory)
    : super(
        runner: FfmpegRunner(_locator()),
        probe: MediaProbe(_locator()),
        workDirectory: outputDirectory,
      );

  static FfmpegLocator _locator() {
    return FfmpegLocator(
      environment: const {'PATH': ''},
      resolvedExecutable: '/nonexistent/andillo',
    );
  }

  final Directory outputDirectory;
  bool fail = false;
  int calls = 0;
  ClipSpec? lastSpec;

  @override
  Future<MediaGenerationResult> generateVideo(
    ClipSpec spec, {
    void Function(double progress)? onProgress,
    bool Function()? isCancelled,
  }) async {
    calls++;
    lastSpec = spec;
    onProgress?.call(0.4);
    if (fail) {
      throw StateError('ffmpeg exploded');
    }
    await outputDirectory.create(recursive: true);
    final file = File(p.join(outputDirectory.path, 'temp-$calls.mp4'));
    await file.writeAsBytes(const [1, 2, 3, 4]);
    return MediaGenerationResult(
      file: file,
      kind: MediaKind.video,
      info: MediaInfo(path: file.path, durationMs: 5000, streams: const []),
    );
  }
}

void main() {
  late Directory temp;
  late Directory root;
  late Directory work;
  late File source;
  late _FakeClipGenerator generator;
  late FfmpegQuizClipService service;

  setUp(() async {
    temp = await Directory.systemTemp.createTemp('andillo-quiz-clip-test-');
    root = Directory(p.join(temp.path, 'quizzes'));
    work = Directory(p.join(temp.path, 'work'));
    source = File(p.join(temp.path, 'episode.mp4'));
    await source.writeAsBytes(const [9, 9, 9]);
    generator = _FakeClipGenerator(work);
    service = FfmpegQuizClipService(root, generator: generator);
  });

  tearDown(() async {
    if (temp.existsSync()) {
      await temp.delete(recursive: true);
    }
  });

  test('extracts a clip into root/quizId/questionId.mp4', () async {
    final progress = <double>[];
    final path = await service.extract(
      quizId: 'quiz-1',
      questionId: 'q-1',
      sourcePath: source.path,
      startMs: 1000,
      endMs: 3000,
      audioTrack: 1,
      onProgress: progress.add,
    );

    expect(path, p.join(root.path, 'quiz-1', 'q-1.mp4'));
    final file = File(path);
    expect(file.existsSync(), isTrue);
    expect(await file.readAsBytes(), [1, 2, 3, 4]);
    expect(progress, [0.4]);
    expect(work.listSync(), isEmpty);
    final spec = generator.lastSpec!;
    expect(spec.sourcePath, source.path);
    expect(spec.startMs, 1000);
    expect(spec.endMs, 3000);
    expect(spec.audioTrack, 1);
    expect(spec.paddingMs, 0);
    expect(spec.videoHeight, 480);
    expect(spec.crf, 30);
    expect(spec.fade, isTrue);
  });

  test('sanitizes ids so clips stay inside the root directory', () async {
    final path = await service.extract(
      quizId: '../evil/quiz',
      questionId: r'..\q:1',
      sourcePath: source.path,
      startMs: 0,
      endMs: 1000,
    );
    expect(p.isWithin(root.path, path), isTrue);
    expect(File(path).existsSync(), isTrue);
    expect(p.basename(path), isNot(contains(':')));
    expect(p.basename(path), endsWith('.mp4'));
  });

  test('deleteClips removes the quiz directory recursively', () async {
    final path = await service.extract(
      quizId: 'quiz-1',
      questionId: 'q-1',
      sourcePath: source.path,
      startMs: 0,
      endMs: 1000,
    );
    final quizDirectory = Directory(p.dirname(path));
    expect(quizDirectory.existsSync(), isTrue);
    await service.deleteClips('quiz-1');
    expect(quizDirectory.existsSync(), isFalse);
    // Deleting a missing directory is a no-op.
    await service.deleteClips('quiz-1');
  });

  test('wraps generator failures as clipFailed and cleans up', () async {
    generator.fail = true;
    await expectLater(
      service.extract(
        quizId: 'quiz-1',
        questionId: 'q-1',
        sourcePath: source.path,
        startMs: 0,
        endMs: 1000,
      ),
      throwsA(
        isA<QuizException>().having(
          (error) => error.code,
          'code',
          QuizErrorCode.clipFailed,
        ),
      ),
    );
    expect(File(p.join(root.path, 'quiz-1', 'q-1.mp4')).existsSync(), isFalse);
  });

  test('cleans up produced temp and target files when cancelled', () async {
    var cancelled = false;
    await expectLater(
      service.extract(
        quizId: 'quiz-1',
        questionId: 'q-1',
        sourcePath: source.path,
        startMs: 0,
        endMs: 1000,
        onProgress: (_) => cancelled = true,
        isCancelled: () => cancelled,
      ),
      throwsA(
        isA<QuizException>().having(
          (error) => error.code,
          'code',
          QuizErrorCode.clipFailed,
        ),
      ),
    );
    expect(File(p.join(root.path, 'quiz-1', 'q-1.mp4')).existsSync(), isFalse);
    expect(
      work.existsSync() ? work.listSync() : const <FileSystemEntity>[],
      isEmpty,
    );
  });

  test('missing source files fail without calling the generator', () async {
    await expectLater(
      service.extract(
        quizId: 'quiz-1',
        questionId: 'q-1',
        sourcePath: p.join(temp.path, 'missing.mp4'),
        startMs: 0,
        endMs: 1000,
      ),
      throwsA(
        isA<QuizException>().having(
          (error) => error.code,
          'code',
          QuizErrorCode.clipFailed,
        ),
      ),
    );
    expect(generator.calls, 0);
  });
}
