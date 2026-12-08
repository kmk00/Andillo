import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:media_kit/media_kit.dart';

import '../test/helpers/fixtures.dart';

/// Real media_kit/libmpv smoke test.
///
/// Run on a machine with a display/audio stack (X11 is the tested path):
///
///   flutter test integration_test/player_smoke_test.dart -d linux
///
/// It is intentionally not part of `flutter test`; CI runs it only on the
/// documented desktop/self-hosted gate because libmpv needs a display.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(ensureFixtures);

  testWidgets('media_kit opens, seeks, reports audio and embedded subtitles', (
    tester,
  ) async {
    final media = Platform.environment['ANDILLO_INTEGRATION_MEDIA'];
    final video = media == null || media.isEmpty ? mediaFixture : media;
    expect(File(video).existsSync(), isTrue);
    expect(File(embeddedSubtitleFixture).existsSync(), isTrue);

    await tester.runAsync(() async {
      MediaKit.ensureInitialized();
      final player = Player();
      try {
        await player.open(Media(video));
        final duration = await _waitFor(
          () => player.state.duration,
          (value) => value > Duration.zero,
        );
        expect(duration, greaterThan(const Duration(seconds: 1)));
        expect(player.state.tracks.audio, isNotEmpty);

        await player.seek(const Duration(seconds: 2));
        await player.play();
        final position = await _waitFor(
          () => player.state.position,
          (value) => value >= const Duration(milliseconds: 1500),
        );
        expect(
          position,
          greaterThanOrEqualTo(const Duration(milliseconds: 1500)),
        );
        await player.pause();

        await player.open(Media(embeddedSubtitleFixture));
        await _waitFor(
          () => player.state.duration,
          (value) => value > Duration.zero,
        );
        expect(player.state.tracks.subtitle, isNotEmpty);
      } finally {
        await player.dispose();
      }
    });
  });
}

Future<T> _waitFor<T>(T Function() read, bool Function(T value) ready) async {
  final deadline = DateTime.now().add(const Duration(seconds: 15));
  while (!ready(read())) {
    if (DateTime.now().isAfter(deadline)) {
      throw TimeoutException('Timed out waiting for player state');
    }
    await Future<void>.delayed(const Duration(milliseconds: 100));
  }
  return read();
}
