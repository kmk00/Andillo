import 'package:andillo/core/playback/line_loop.dart';
import 'package:andillo/core/subtitles/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const line = SubtitleLine(
    index: 4,
    startMs: 1000,
    endMs: 2500,
    text: 'テスト',
    rawText: 'テスト',
  );

  test('builds a loop from the active subtitle line', () {
    final loop = LineLoop.fromLine(line, positionMs: 1500);

    expect(loop.startMs, 1000);
    expect(loop.endMs, 2500);
    expect(loop.durationMs, 1500);
    expect(loop.lineIndex, 4);
    expect(loop.contains(1000), isTrue);
    expect(loop.contains(2499), isTrue);
    expect(loop.contains(2500), isFalse);
  });

  test('removes the subtitle offset from the line window', () {
    final loop = LineLoop.fromLine(line, positionMs: 1500, offsetMs: 200);

    expect(loop.startMs, 800);
    expect(loop.endMs, 2300);
    expect(loop.lineIndex, 4);
  });

  test('clamps a negative loop start to zero', () {
    final loop = LineLoop.fromLine(line, positionMs: 1500, offsetMs: 1200);

    expect(loop.startMs, 0);
    expect(loop.endMs, 1300);
  });

  test('falls back to a short window at the current position', () {
    final loop = LineLoop.fromLine(null, positionMs: 7000);

    expect(loop.startMs, 7000);
    expect(loop.endMs, 7000 + LineLoop.fallbackWindowMs);
    expect(loop.lineIndex, isNull);
    expect(loop.contains(7000), isTrue);
    expect(loop.isFinishedAt(7000 + LineLoop.fallbackWindowMs), isTrue);
  });

  test('uses the current position when the line is out of range', () {
    final loop = LineLoop.fromLine(line, positionMs: 9000, offsetMs: 3000);

    expect(loop.startMs, 9000);
    expect(loop.endMs, 13000);
    expect(loop.lineIndex, isNull);
  });

  test('supports a custom fallback window', () {
    final loop = LineLoop.fromLine(
      null,
      positionMs: 500,
      fallbackWindowMs: 2750,
    );

    expect(loop.startMs, 500);
    expect(loop.endMs, 3250);
  });

  test('reports when playback has reached the loop end', () {
    final loop = LineLoop.fromLine(line, positionMs: 1000);

    expect(loop.isFinishedAt(2499), isFalse);
    expect(loop.isFinishedAt(2500), isTrue);
    expect(loop.isFinishedAt(3000), isTrue);
  });
}
