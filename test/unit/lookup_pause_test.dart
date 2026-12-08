import 'package:andillo/core/playback/lookup_pause.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('pauses when enabled, playing and the popup opened', () {
    expect(
      shouldAutoPauseForLookup(
        autoPauseEnabled: true,
        playing: true,
        popupOpened: true,
      ),
      isTrue,
    );
  });

  test('does not pause when the preference is disabled', () {
    expect(
      shouldAutoPauseForLookup(
        autoPauseEnabled: false,
        playing: true,
        popupOpened: true,
      ),
      isFalse,
    );
  });

  test('does not pause when playback is already paused', () {
    expect(
      shouldAutoPauseForLookup(
        autoPauseEnabled: true,
        playing: false,
        popupOpened: true,
      ),
      isFalse,
    );
  });

  test('does not pause when the popup did not actually open', () {
    expect(
      shouldAutoPauseForLookup(
        autoPauseEnabled: true,
        playing: true,
        popupOpened: false,
      ),
      isFalse,
    );
  });
}
