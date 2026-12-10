import 'package:andillo/core/subtitles/subtitle_loader.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('loads UTF-8 subtitles', () async {
    final document = await SubtitleLoader.load(
      'test/fixtures/subtitles/spike.srt',
    );
    expect(document.lines, isNotEmpty);
    expect(document.lines.first.text, 'おはよう');
  });

  test('loads Shift-JIS subtitles', () async {
    final document = await SubtitleLoader.load(
      'test/fixtures/generated/shift_jis.srt',
    );
    expect(document.lines, hasLength(2));
    expect(document.lines.first.text, 'こんにちは、世界。');
    expect(document.lines.last.text, 'これはシフトJISのテストです。');
  });
}
