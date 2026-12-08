import 'dart:io';

import 'package:andillo/core/asr/asr_models.dart';
import 'package:andillo/core/asr/asr_service.dart';
import 'package:andillo/core/asr/whisper_cli_locator.dart';
import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/features/library/data/asr_subtitle_service.dart';
import 'package:andillo/features/library/data/library_repository.dart';
import 'package:andillo/features/library/domain/library_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import '../helpers/fixtures.dart';

void main() {
  setUpAll(ensureFixtures);

  test('reports a clear not-installed state', () async {
    final locator = WhisperCliLocator(environment: {'PATH': ''});
    final availability = await locator.detect();
    expect(availability.available, isFalse);
    expect(availability.reason, contains('Whisper CLI not found'));
  });

  test('requires a model file', () async {
    final root = await Directory.systemTemp.createTemp('andillo-asr-test-');
    addTearDown(() async {
      if (root.existsSync()) {
        await root.delete(recursive: true);
      }
    });
    final executable = await _fakeWhisper(root);
    final locator = WhisperCliLocator(environment: {'PATH': ''});
    final availability = await locator.detect(executable: executable.path);
    expect(availability.available, isFalse);
    expect(availability.reason, contains('no model'));
  });

  test('extracts audio and runs a Whisper-compatible CLI', () async {
    final root = await Directory.systemTemp.createTemp('andillo-asr-test-');
    addTearDown(() async {
      if (root.existsSync()) {
        await root.delete(recursive: true);
      }
    });
    final executable = await _fakeWhisper(root);
    final model = File(p.join(root.path, 'model.bin'))
      ..writeAsBytesSync([1, 2, 3]);
    final output = File(p.join(root.path, 'generated.srt'));
    final progress = <AsrStage>[];

    final result = await AsrService().generate(
      media: File(mediaFixture),
      output: output,
      executable: executable.path,
      modelPath: model.path,
      onProgress: (value) => progress.add(value.stage),
    );

    expect(result.file.existsSync(), isTrue);
    expect(result.segments, 1);
    expect(output.readAsStringSync(), contains('生成された字幕'));
    expect(progress, contains(AsrStage.extractingAudio));
    expect(progress, contains(AsrStage.transcribing));
    expect(progress.last, AsrStage.done);
  });

  test('registers a generated track with ASR metadata', () async {
    final root = await Directory.systemTemp.createTemp('andillo-asr-track-');
    final database = AppDatabase.memory();
    addTearDown(() async {
      await database.close();
      if (root.existsSync()) {
        await root.delete(recursive: true);
      }
    });
    final executable = await _fakeWhisper(root);
    final model = File(p.join(root.path, 'model.bin'))
      ..writeAsBytesSync([1, 2, 3]);
    final library = LibraryRepository(database);
    final now = DateTime.now();
    final show = Show(
      id: 'show-1',
      title: 'Test',
      createdAt: now,
      updatedAt: now,
    );
    await library.upsertShow(show);
    final episode = Episode(
      id: 'episode-1',
      showId: show.id,
      number: 1,
      videoPath: mediaFixture,
      addedAt: now,
      updatedAt: now,
    );
    await library.upsertEpisode(episode);

    final service = AsrSubtitleService(
      library,
      AsrService(),
      outputRoot: Directory(p.join(root.path, 'generated')),
    );
    final track = await service.generateForEpisode(
      episodeId: episode.id,
      executable: executable.path,
      modelPath: model.path,
    );

    expect(track.isGenerated, isTrue);
    expect(track.metadata['origin'], 'asr');
    expect(track.metadata['provider'], 'whisper.cpp');
    expect(track.metadata['language'], 'ja');
    expect(track.metadata['segments'], 1);
    expect(track.isPrimary, isTrue);
    expect(File(track.path).existsSync(), isTrue);

    final tracks = await library.getTracks(episode.id);
    expect(tracks, hasLength(1));
    final lines = await library.getLines(track.id);
    expect(lines.single.text, contains('生成された字幕'));

    final regenerated = await service.generateForEpisode(
      episodeId: episode.id,
      executable: executable.path,
      modelPath: model.path,
    );
    expect(regenerated.id, isNot(track.id));
    final after = await library.getTracks(episode.id);
    expect(after, hasLength(1));
    expect(File(track.path).existsSync(), isFalse);
  });
}

Future<File> _fakeWhisper(Directory root) async {
  final script = File(p.join(root.path, 'whisper-cli'));
  await script.writeAsString(r'''
#!/bin/sh
base=""
while [ "$#" -gt 0 ]; do
  case "$1" in
    -of) base="$2"; shift 2 ;;
    *) shift ;;
  esac
done
if [ -z "$base" ]; then
  echo "missing -of" >&2
  exit 2
fi
printf '1\n00:00:00,000 --> 00:00:02,000\n生成された字幕\n\n' > "$base.srt"
''');
  await Process.run('chmod', ['+x', script.path]);
  return script;
}
