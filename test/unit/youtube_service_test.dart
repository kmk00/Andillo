import 'dart:async';
import 'dart:io';

import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/media/yt_dlp_locator.dart';
import 'package:andillo/core/youtube/youtube_process_runner.dart';
import 'package:andillo/features/library/data/library_repository.dart';
import 'package:andillo/features/library/data/youtube_service.dart';
import 'package:andillo/features/library/domain/youtube_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory root;
  late Directory media;
  late String fixture;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('andillo-youtube-');
    media = Directory(p.join(root.path, 'media'));
    fixture = File('test/fixtures/youtube/search.json').readAsStringSync();
  });

  tearDown(() async {
    if (root.existsSync()) {
      await root.delete(recursive: true);
    }
  });

  test('searches through yt-dlp and filters Japanese results', () async {
    final executable = await _fakeYtDlp(root);
    final runner = _FakeYoutubeRunner((arguments, handle) async {
      handle.stdout(fixture);
      await handle.finish(0);
    });
    final service = YoutubeService(
      mediaDirectory: media,
      runner: runner,
      searchRateLimit: Duration.zero,
    );

    final all = await service.search(
      'japanese',
      japaneseOnly: false,
      executable: executable.path,
    );
    expect(all, hasLength(4));
    expect(runner.calls, hasLength(1));
    expect(
      runner.calls.single,
      containsAllInOrder([
        'ytsearch20:japanese',
        '--dump-single-json',
        '--flat-playlist',
      ]),
    );

    final japanese = await service.search(
      'japanese',
      executable: executable.path,
    );
    expect(japanese, hasLength(3));
    expect(japanese.every((video) => video.isJapanese), isTrue);
  });

  test('missing binary path returns a typed error', () async {
    final service = YoutubeService(
      mediaDirectory: media,
      runner: _FakeYoutubeRunner((arguments, handle) async {
        await handle.finish(0);
      }),
      searchRateLimit: Duration.zero,
    );

    expect(
      () => service.search(
        'japanese',
        executable: p.join(root.path, 'missing-yt-dlp'),
      ),
      throwsA(isA<YtDlpNotFound>()),
    );

    final locator = YtDlpLocator(environment: const {'PATH': ''});
    expect(
      () => locator.resolveExecutable(
        executable: p.join(root.path, 'missing-yt-dlp'),
      ),
      throwsA(isA<YtDlpNotFound>()),
    );
  });

  test('imports media, Japanese captions and metadata', () async {
    final executable = await _fakeYtDlp(root);
    final runner = _FakeYoutubeRunner((arguments, handle) async {
      final output = _outputTemplate(arguments);
      final base = output.replaceAll('%(ext)s', '');
      await File('$base.mp4').writeAsBytes([1, 2, 3, 4]);
      await File('$base.ja.srt')
          .writeAsString('1\n00:00:00,000 --> 00:00:02,000\nおはよう\n\n');
      handle.stderr('[download] 100.0% of 10.0MiB');
      await handle.finish(0);
    });
    final video = YoutubeJsonParser.parseSearch(fixture).first;
    final database = AppDatabase.memory();
    addTearDown(database.close);
    final repository = LibraryRepository(database);
    final service = YoutubeService(
      mediaDirectory: media,
      runner: runner,
      searchRateLimit: Duration.zero,
    );

    final result = await service.importVideo(
      video: video,
      repository: repository,
      executable: executable.path,
    );

    expect(result.createdShow, isTrue);
    expect(result.show.title, video.channel);
    expect(result.show.metadata['source'], 'youtube');
    expect(result.show.metadata['channelId'], video.channelId);
    expect(result.episode.title, video.title);
    expect(result.episode.metadata['source'], 'youtube');
    expect(result.episode.metadata['sourceId'], video.id);
    expect(result.episode.metadata['sourceUrl'], video.url);
    expect(result.episode.metadata['uploadDate'], '2024-03-15');
    expect(result.episode.metadata['captions'], 'youtube');
    expect(File(result.episode.videoPath).existsSync(), isTrue);
    expect(result.captionsImported, isTrue);
    expect(result.subtitle!.language, 'ja');
    expect(result.subtitle!.metadata['origin'], 'youtube');

    final stored = await repository.getEpisode(result.episode.id);
    expect(stored!.metadata['sourceId'], video.id);
    final tracks = await repository.getTracks(result.episode.id);
    expect(tracks, hasLength(1));
    expect(File(tracks.single.path).existsSync(), isTrue);
    expect(
      runner.calls.single,
      containsAllInOrder(['--write-subs', '--sub-langs', 'ja']),
    );
  });

  test(
    'cancelling an import removes partial files and registers nothing',
    () async {
      final executable = await _fakeYtDlp(root);
      YoutubeCancellation? cancellation;
      final runner = _FakeYoutubeRunner((arguments, handle) async {
        final output = _outputTemplate(arguments);
        final base = output.replaceAll('%(ext)s', '');
        await File('$base.mp4.part').writeAsString('partial');
        handle.stderr('[download]  35.2% of 10.0MiB at 1MiB/s');
      });
      final video = YoutubeJsonParser.parseSearch(fixture).first;
      final database = AppDatabase.memory();
      addTearDown(database.close);
      final repository = LibraryRepository(database);
      final service = YoutubeService(
        mediaDirectory: media,
        runner: runner,
        searchRateLimit: Duration.zero,
      );
      cancellation = YoutubeCancellation();

      await expectLater(
        service.importVideo(
          video: video,
          repository: repository,
          executable: executable.path,
          cancellation: cancellation,
          onProgress: (progress) {
            if (progress.fraction != null) {
              cancellation!.cancel();
            }
          },
        ),
        throwsA(isA<YoutubeCancelledException>()),
      );

      expect(await repository.getShows(), isEmpty);
      expect(
        media.existsSync()
            ? media.listSync().whereType<File>()
            : const <File>[],
        isEmpty,
      );
    },
  );

  test('a failed download never registers a partial file', () async {
    final executable = await _fakeYtDlp(root);
    final runner = _FakeYoutubeRunner((arguments, handle) async {
      final output = _outputTemplate(arguments);
      final base = output.replaceAll('%(ext)s', '');
      await File('$base.mp4.part').writeAsString('partial');
      handle.stderr('ERROR: unable to download video data');
      await handle.finish(1);
    });
    final video = YoutubeJsonParser.parseSearch(fixture).first;
    final database = AppDatabase.memory();
    addTearDown(database.close);
    final repository = LibraryRepository(database);
    final service = YoutubeService(
      mediaDirectory: media,
      runner: runner,
      searchRateLimit: Duration.zero,
    );

    await expectLater(
      service.importVideo(
        video: video,
        repository: repository,
        executable: executable.path,
      ),
      throwsA(isA<YoutubeImportException>()),
    );

    expect(await repository.getShows(), isEmpty);
    expect(
      media.existsSync() ? media.listSync().whereType<File>() : const <File>[],
      isEmpty,
    );
  });
}

Future<File> _fakeYtDlp(Directory root) async {
  final script = File(p.join(root.path, 'yt-dlp'));
  await script.writeAsString('#!/bin/sh\nprintf "2026.01.01\\n"\n');
  await Process.run('chmod', ['+x', script.path]);
  return script;
}

String _outputTemplate(List<String> arguments) {
  final index = arguments.indexOf('-o');
  if (index < 0 || index + 1 >= arguments.length) {
    throw StateError('missing -o argument');
  }
  return arguments[index + 1];
}

class _FakeYoutubeRunner implements YoutubeProcessRunner {
  _FakeYoutubeRunner(this._onStart);

  final Future<void> Function(List<String> arguments, _FakeYoutubeHandle handle)
  _onStart;
  final calls = <List<String>>[];

  @override
  Future<YoutubeProcessHandle> start(
    String executable,
    List<String> arguments, {
    String? workingDirectory,
  }) async {
    calls.add(List.unmodifiable(arguments));
    final handle = _FakeYoutubeHandle();
    unawaited(
      Future<void>.delayed(Duration.zero, () async {
        await _onStart(arguments, handle);
      }),
    );
    return handle;
  }
}

class _FakeYoutubeHandle implements YoutubeProcessHandle {
  final _stdout = StreamController<String>();
  final _stderr = StreamController<String>();
  final _exit = Completer<int>();
  var _finished = false;

  @override
  Stream<String> get stdoutLines => _stdout.stream;

  @override
  Stream<String> get stderrLines => _stderr.stream;

  @override
  Future<int> get exitCode => _exit.future;

  @override
  void kill() {
    unawaited(finish(-1));
  }

  void stdout(String line) {
    if (!_stdout.isClosed) {
      _stdout.add(line);
    }
  }

  void stderr(String line) {
    if (!_stderr.isClosed) {
      _stderr.add(line);
    }
  }

  Future<void> finish(int code) async {
    if (_finished) {
      return;
    }
    _finished = true;
    if (!_stdout.isClosed) {
      await _stdout.close();
    }
    if (!_stderr.isClosed) {
      await _stderr.close();
    }
    if (!_exit.isCompleted) {
      _exit.complete(code);
    }
  }
}
