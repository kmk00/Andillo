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

  test(
    'locator finds Windows .exe binaries bundled in bin next to the app',
    () async {
      final root = Directory.systemTemp.createTempSync('andillo-ffmpeg-win-');
      addTearDown(() {
        if (root.existsSync()) {
          root.deleteSync(recursive: true);
        }
      });
      final bin = Directory(p.join(root.path, 'bin'))..createSync();
      final ffmpeg = File(p.join(bin.path, 'ffmpeg.exe'))
        ..writeAsStringSync('stub');
      final ffprobe = File(p.join(bin.path, 'ffprobe.exe'))
        ..writeAsStringSync('stub');
      final locator = FfmpegLocator(
        environment: const {'Path': ''},
        resolvedExecutable: p.join(root.path, 'andillo.exe'),
        isWindows: true,
      );
      expect(await locator.resolveFfmpeg(), ffmpeg.path);
      expect(await locator.resolveFfprobe(), ffprobe.path);
    },
  );

  test(
    'locator searches semicolon-separated Windows PATH entries for .exe',
    () async {
      final root = Directory.systemTemp.createTempSync('andillo-ffmpeg-path-');
      addTearDown(() {
        if (root.existsSync()) {
          root.deleteSync(recursive: true);
        }
      });
      final tools = Directory(p.join(root.path, 'tools'))..createSync();
      final ffmpeg = File(p.join(tools.path, 'ffmpeg.exe'))
        ..writeAsStringSync('stub');
      final ffprobe = File(p.join(tools.path, 'ffprobe.exe'))
        ..writeAsStringSync('stub');
      final locator = FfmpegLocator(
        environment: {'Path': '${p.join(root.path, 'missing')};${tools.path}'},
        resolvedExecutable: p.join(root.path, 'andillo.exe'),
        isWindows: true,
      );
      expect(await locator.resolveFfmpeg(), ffmpeg.path);
      expect(await locator.resolveFfprobe(), ffprobe.path);
    },
  );
}
