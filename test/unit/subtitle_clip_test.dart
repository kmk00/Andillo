import 'package:andillo/core/subtitles/models.dart';
import 'package:andillo/core/subtitles/subtitle_clip.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const line = SubtitleLine(
    index: 0,
    startMs: 1000,
    endMs: 3000,
    text: 'テスト',
    rawText: 'テスト',
  );

  test('keeps raw timing when the offset is zero', () {
    final range = subtitleClipRange(line, offsetMs: 0);
    expect(range.startMs, 1000);
    expect(range.endMs, 3000);
  });

  test('moves the clip earlier for a positive subtitle offset', () {
    final range = subtitleClipRange(line, offsetMs: 400);
    expect(range.startMs, 600);
    expect(range.endMs, 2600);
  });

  test('moves the clip later for a negative subtitle offset', () {
    final range = subtitleClipRange(line, offsetMs: -400);
    expect(range.startMs, 1400);
    expect(range.endMs, 3400);
  });

  test('clamps the start at zero', () {
    final range = subtitleClipRange(line, offsetMs: 1500);
    expect(range.startMs, 0);
    expect(range.endMs, 1500);
    expect(range.isValid, isTrue);
  });

  test('a line entirely before the video start becomes invalid', () {
    final range = subtitleClipRange(line, offsetMs: 5000);
    expect(range.startMs, 0);
    expect(range.endMs, 0);
    expect(range.isValid, isFalse);
  });
}
