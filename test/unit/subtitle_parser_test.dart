import 'dart:io';

import 'package:andillo/core/subtitles/models.dart';
import 'package:andillo/core/subtitles/parsers/ass_parser.dart';
import 'package:andillo/core/subtitles/parsers/srt_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late String ass;
  late String srt;
  late String vtt;

  setUpAll(() async {
    ass = await File('test/fixtures/subtitles/spike.ass').readAsString();
    srt = await File('test/fixtures/subtitles/spike.srt').readAsString();
    vtt = await File('test/fixtures/subtitles/spike.vtt').readAsString();
  });

  test('ASS parser parses timings and cleans override tags', () {
    final document = AssParser.parse(ass);

    expect(document.format, SubtitleFormat.ass);
    expect(document.lines, hasLength(5));
    expect(document.lines.first.startMs, 200);
    expect(document.lines.first.endMs, 2000);
    expect(document.lines.first.text, 'おはよう\n世界');
    expect(document.lines.first.rawText, contains(r'{\i1}'));
    expect(document.lines.first.isSign, isFalse);
  });

  test('ASS parser detects sign styles and position tags', () {
    final document = AssParser.parse(ass);
    final signs = document.lines.where((line) => line.isSign).toList();

    expect(signs, hasLength(1));
    expect(signs.single.text, '看板');
    expect(signs.single.style, 'Signs');
  });

  test('SRT parser parses timings and strips HTML tags', () {
    final document = SrtParser.parse(srt);

    expect(document.format, SubtitleFormat.srt);
    expect(document.lines, hasLength(4));
    expect(document.lines.first.text, 'おはよう');
    expect(document.lines.first.startMs, 200);
    expect(document.lines[2].text, '字幕の同期を確認する。');
  });

  test('VTT parser accepts cue settings', () {
    final document = SrtParser.parse(vtt, format: SubtitleFormat.vtt);

    expect(document.format, SubtitleFormat.vtt);
    expect(document.lines, hasLength(2));
    expect(document.lines.first.text, 'おはよう');
  });
}
