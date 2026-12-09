import 'dart:io';

import 'package:andillo/features/settings/data/preferences_repository.dart';
import 'package:andillo/features/settings/domain/app_preferences.dart';
import 'package:andillo/features/settings/domain/background_playlist_item.dart';
import 'package:andillo/shared/background/banner_backdrop.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  test('nextPlaylistIndex wraps and handles empty or single lists', () {
    expect(nextPlaylistIndex(0, 0), 0);
    expect(nextPlaylistIndex(4, 1), 0);
    expect(nextPlaylistIndex(0, 3), 1);
    expect(nextPlaylistIndex(2, 3), 0);
  });

  test('rotates through usable playlist items at the configured interval', () {
    final temp = Directory.systemTemp.createTempSync('andillo-playlist-');
    addTearDown(() => temp.deleteSync(recursive: true));
    final first = File(p.join(temp.path, 'first.png'))..writeAsBytesSync([1]);
    final second = File(p.join(temp.path, 'second.png'))..writeAsBytesSync([2]);

    final prefs = AppPreferences(
      backgroundPlaylist: [
        BackgroundPlaylistItem(id: 'first', path: first.path, label: 'First'),
        BackgroundPlaylistItem(
          id: 'missing',
          path: p.join(temp.path, 'missing.png'),
          label: 'Missing',
        ),
        BackgroundPlaylistItem(
          id: 'second',
          path: second.path,
          label: 'Second',
        ),
      ],
      backgroundPlaylistEnabled: true,
      backgroundRotationSeconds: 10,
    );
    final container = ProviderContainer(
      overrides: [appPreferencesProvider.overrideWith((ref) async => prefs)],
    );
    addTearDown(container.dispose);

    fakeAsync((async) {
      final sub = container.listen(
        backgroundPlaylistRotationProvider,
        (previous, next) {},
      );
      async.flushMicrotasks();
      expect(sub.read(), 0);

      async.elapse(const Duration(seconds: 10));
      expect(sub.read(), 1);

      async.elapse(const Duration(seconds: 10));
      expect(sub.read(), 0);
    });
  });

  test('reduced motion stops playlist rotation', () {
    final temp = Directory.systemTemp.createTempSync('andillo-playlist-');
    addTearDown(() => temp.deleteSync(recursive: true));
    final first = File(p.join(temp.path, 'first.png'))..writeAsBytesSync([1]);
    final second = File(p.join(temp.path, 'second.png'))..writeAsBytesSync([2]);
    final prefs = AppPreferences(
      reducedMotion: true,
      backgroundPlaylist: [
        BackgroundPlaylistItem(id: 'first', path: first.path, label: 'First'),
        BackgroundPlaylistItem(
          id: 'second',
          path: second.path,
          label: 'Second',
        ),
      ],
      backgroundPlaylistEnabled: true,
      backgroundRotationSeconds: 10,
    );
    final container = ProviderContainer(
      overrides: [appPreferencesProvider.overrideWith((ref) async => prefs)],
    );
    addTearDown(container.dispose);

    fakeAsync((async) {
      final sub = container.listen(
        backgroundPlaylistRotationProvider,
        (previous, next) {},
      );
      async
        ..flushMicrotasks()
        ..elapse(const Duration(minutes: 1));
      expect(sub.read(), 0);
    });
  });
}
