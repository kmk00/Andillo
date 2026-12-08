import 'dart:io';

import 'package:andillo/core/media/clip_generator.dart';
import 'package:andillo/core/media/clip_spec.dart';
import 'package:andillo/core/media/embedded_subtitle_extractor.dart';
import 'package:andillo/core/media/ffmpeg_locator.dart';
import 'package:andillo/core/media/ffmpeg_runner.dart';
import 'package:andillo/core/media/media_probe.dart';
import 'package:andillo/core/subtitles/subtitle_loader.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import '../helpers/fixtures.dart';

void main() {
  setUpAll(ensureFixtures);

  late FfmpegLocator locator;
  late MediaProbe probe;
  setUp(() {
    locator = FfmpegLocator();
    probe = MediaProbe(locator);
  });

  test('locator validates ffmpeg version', () async {
    final version = await locator.validate();
    expect(version.version, isNotEmpty);
    expect(version.isSupported, isTrue);
  });

  test('probe reads the generated fixture', () async {
    final info = await probe.probe(mediaFixture);
    expect(info.durationMs, greaterThan(4000));
    expect(info.videoStreams, isNotEmpty);
    expect(info.audioStreams, isNotEmpty);
    expect(info.audioStreams.first.channels, greaterThanOrEqualTo(1));
  });

  test('probe discovers embedded text subtitle streams', () async {
    final info = await probe.probe(embeddedSubtitleFixture);
    expect(info.subtitleStreams, isNotEmpty);
    final track = info.subtitleStreams.first;
    expect(track.isTextSubtitle, isTrue);
    expect(track.language, 'jpn');
    expect(track.title, 'Japanese');
  });

  test('extracts embedded subtitles into a parseable ASS file', () async {
    final info = await probe.probe(embeddedSubtitleFixture);
    final track = info.subtitleStreams.first;
    final work = await Directory.systemTemp.createTemp('andillo-subs-');
    addTearDown(() async {
      if (work.existsSync()) {
        await work.delete(recursive: true);
      }
    });
    final file = await EmbeddedSubtitleExtractor(locator)
        .extractTrack(embeddedSubtitleFixture, track, workDirectory: work);
    final document = await SubtitleLoader.load(file.path);
    expect(document.lines, isNotEmpty);
    expect(document.lines.first.text, contains('おはよう'));
  });

  test('clip spec pads, clamps and enforces minimum length', () async {
    final range = const ClipSpec(
      sourcePath: mediaFixture,
      startMs: 100,
      endMs: 300,
    ).resolve(const MediaInfo(path: 'x', durationMs: 5000, streams: []));
    expect(range.start.inMilliseconds, 0);
    expect(range.end.inMilliseconds, greaterThanOrEqualTo(400));
    expect(range.screenshot.inMilliseconds, greaterThanOrEqualTo(0));
  });

  test('generates audio, image and video clips from fixture', () async {
    final work = await Directory.systemTemp.createTemp('andillo-clips-');
    addTearDown(() async {
      if (work.existsSync()) {
        await work.delete(recursive: true);
      }
    });
    final generator = ClipGenerator(
      runner: FfmpegRunner(locator),
      probe: probe,
      workDirectory: work,
    );
    const spec = ClipSpec(sourcePath: mediaFixture, startMs: 1000, endMs: 2500);

    final audio = await generator.generateAudio(spec);
    final audioInfo = await probe.probe(audio.file.path);
    expect(audio.kind.name, 'audio');
    expect(audioInfo.audioStreams.first.codec, 'aac');
    expect(audioInfo.durationMs, greaterThan(1000));

    final image = await generator.generateImage(spec);
    final imageInfo = await probe.probe(image.file.path);
    expect(image.kind.name, 'image');
    expect(imageInfo.videoStreams.first.codec, 'webp');
    expect(imageInfo.videoStreams.first.width, lessThanOrEqualTo(1280));

    final video = await generator.generateVideo(spec);
    final videoInfo = await probe.probe(video.file.path);
    expect(video.kind.name, 'video');
    expect(videoInfo.videoStreams.first.codec, 'h264');
    expect(videoInfo.videoStreams.first.height, lessThanOrEqualTo(540));
    expect(videoInfo.audioStreams, isNotEmpty);

    expect(p.basename(audio.file.path), isNotEmpty);
  });
}
