import 'package:andillo/core/subtitles/models.dart';
import 'package:andillo/core/subtitles/subtitle_navigation.dart';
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
  final navigation = SubtitleNavigation(timeline);

  test('previous restarts the current cue after the restart window', () {
    expect(navigation.previousStartMs(3500), 2200);
  });

  test('previous goes to the preceding cue near the cue start', () {
    expect(navigation.previousStartMs(2300), 200);
  });

  test('previous stays on the first cue at its start', () {
    expect(navigation.previousStartMs(200), 200);
    expect(navigation.previousStartMs(0), 200);
  });

  test('previous in a gap picks the cue before the gap', () {
    expect(navigation.previousStartMs(2100), 200);
  });

  test('next moves to the following cue', () {
    expect(navigation.nextStartMs(2300), 4200);
    expect(navigation.nextStartMs(100), 200);
    expect(navigation.nextStartMs(2100), 2200);
  });

  test('next is null at the last cue', () {
    expect(navigation.nextStartMs(6300), isNull);
    expect(navigation.nextStartMs(9000), isNull);
  });

  test('empty timeline has no targets', () {
    final empty = SubtitleNavigation(SubtitleTimeline(const []));
    expect(empty.previousStartMs(0), isNull);
    expect(empty.nextStartMs(0), isNull);
  });
}
