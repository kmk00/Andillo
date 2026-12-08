import 'package:andillo/core/subtitles/models.dart';
import 'package:andillo/core/subtitles/subtitle_timeline.dart';
import 'package:flutter_test/flutter_test.dart';

SubtitleLine _line(int index, int startMs, int endMs, String text) {
  return SubtitleLine(
    index: index,
    startMs: startMs,
    endMs: endMs,
    text: text,
    rawText: text,
  );
}

void main() {
  final timeline = SubtitleTimeline([
    _line(0, 200, 2000, 'one'),
    _line(1, 2200, 4000, 'two'),
    _line(2, 4200, 6000, 'three'),
    _line(3, 6200, 8000, 'four'),
  ]);

  test('finds the active line', () {
    expect(timeline.activeAt(100), isNull);
    expect(timeline.activeAt(200)?.text, 'one');
    expect(timeline.activeAt(2100), isNull);
    expect(timeline.activeAt(2300)?.text, 'two');
    expect(timeline.activeAt(7999)?.text, 'four');
    expect(timeline.activeAt(8000), isNull);
  });

  test('returns the next lines around the active cue', () {
    expect(timeline.upcomingAt(2300).map((line) => line.text), [
      'three',
      'four',
    ]);
    expect(timeline.upcomingAt(100, count: 2).map((line) => line.text), [
      'one',
      'two',
    ]);
    expect(timeline.upcomingAt(9000), isEmpty);
  });
}
