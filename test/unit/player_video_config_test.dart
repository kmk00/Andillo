import 'package:andillo/core/media/player_video_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Linux hardware whitelist excludes AV1 but keeps common codecs', () {
    final codecs = linuxSafeHwdecCodecs.split(',');
    expect(codecs, isNot(contains('av1')));
    expect(codecs, containsAll(['h264', 'hevc', 'vp8', 'vp9']));
  });

  test('player hwdec defaults to auto-safe and accepts an override', () {
    expect(playerHwdecOption(override: ''), 'auto-safe');
    expect(playerHwdecOption(override: 'no'), 'no');
  });
}
