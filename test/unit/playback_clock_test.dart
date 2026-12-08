import 'package:andillo/core/playback/playback_clock.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('interpolates position while playing', () {
    var now = DateTime(2026, 12, 8, 12);
    final clock = PlaybackClock(now: () => now)
      ..onPosition(const Duration(seconds: 10))
      ..setPlaying(true);

    now = now.add(const Duration(milliseconds: 500));
    expect(clock.position, const Duration(milliseconds: 10500));

    now = now.add(const Duration(seconds: 1));
    expect(clock.position, const Duration(milliseconds: 11500));
  });

  test('resyncs on position updates, seeks and rate changes', () {
    var now = DateTime(2026, 12, 8, 12);
    final clock = PlaybackClock(now: () => now)
      ..setPlaying(true)
      ..onPosition(const Duration(seconds: 10));
    now = now.add(const Duration(seconds: 1));
    expect(clock.position, const Duration(seconds: 11));

    clock.onSeek(const Duration(seconds: 30));
    expect(clock.position, const Duration(seconds: 30));

    clock.setRate(2);
    now = now.add(const Duration(seconds: 1));
    expect(clock.position, const Duration(seconds: 32));

    clock.setPlaying(false);
    now = now.add(const Duration(seconds: 5));
    expect(clock.position, const Duration(seconds: 32));
  });
}
