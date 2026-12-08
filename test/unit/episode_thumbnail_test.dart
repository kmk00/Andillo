import 'dart:io';

import 'package:andillo/core/media/ffmpeg_locator.dart';
import 'package:andillo/core/media/ffmpeg_runner.dart';
import 'package:andillo/core/media/media_probe.dart';
import 'package:andillo/features/library/data/episode_thumbnail_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import '../helpers/fixtures.dart';

void main() {
  setUpAll(ensureFixtures);

  test('generates a random WebP frame for an episode', () async {
    final directory = Directory.systemTemp.createTempSync('andillo-thumb-');
    addTearDown(() {
      if (directory.existsSync()) {
        directory.deleteSync(recursive: true);
      }
    });
    final locator = FfmpegLocator();
    final service = EpisodeThumbnailService(
      directory,
      runner: FfmpegRunner(locator),
      probe: MediaProbe(locator),
    );

    final path = await service.generate(
      episodeId: 'ep-1',
      videoPath: p.absolute(mediaMkvFixture),
      duration: const Duration(seconds: 5),
    );

    expect(path, isNotNull);
    final file = File(path!);
    expect(file.existsSync(), isTrue);
    expect(await file.length(), greaterThan(0));
    expect(p.extension(path), '.webp');
    final info = await MediaProbe(locator).probe(path);
    expect(info.videoStreams.first.codec, 'webp');
    expect(info.videoStreams.first.width, lessThanOrEqualTo(480));
  });
}
