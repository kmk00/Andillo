import 'dart:io';

import 'package:andillo/core/media/ffmpeg_locator.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  test('locator finds ffmpeg bundled next to the executable', () async {
    final root = Directory.systemTemp.createTempSync('andillo-ffmpeg-');
    addTearDown(() {
      if (root.existsSync()) {
        root.deleteSync(recursive: true);
      }
    });
    final bin = Directory(p.join(root.path, 'bin'))..createSync();
    final ffmpeg = File(p.join(bin.path, 'ffmpeg'))
      ..writeAsStringSync('#!/bin/sh\nprintf "ffmpeg version 7.0\\n"\n');
    final ffprobe = File(p.join(bin.path, 'ffprobe'))
      ..writeAsStringSync('#!/bin/sh\nexit 0\n');
    await Process.run('chmod', ['+x', ffmpeg.path, ffprobe.path]);
    final locator = FfmpegLocator(
      environment: const {'PATH': ''},
      resolvedExecutable: p.join(root.path, 'andillo'),
    );
    expect(await locator.resolveFfmpeg(), ffmpeg.path);
    expect(await locator.resolveFfprobe(), ffprobe.path);
  });
}
