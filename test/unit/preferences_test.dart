import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/settings/settings_repository.dart';
import 'package:andillo/features/settings/data/preferences_repository.dart';
import 'package:andillo/features/settings/domain/app_preferences.dart';
import 'package:andillo/features/settings/domain/background_playlist_item.dart';
import 'package:andillo/features/settings/domain/shortcuts.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('preferences round-trip and shortcuts validate conflicts', () async {
    final database = AppDatabase.memory();
    addTearDown(database.close);
    final repository = PreferencesRepository(SettingsRepository(database));

    var prefs = await repository.load();
    expect(prefs.subtitleFontSize, 30);
    expect(prefs.showFurigana, isTrue);
    expect(prefs.dayCutoverHour, 4);
    expect(prefs.mascotEnabled, isTrue);
    expect(prefs.reducedMotion, isFalse);
    expect(prefs.highContrast, isFalse);
    expect(prefs.uiTextScale, 1);
    expect(prefs.autoPauseOnLookup, isTrue);
    expect(prefs.dailyGoal, 50);
    expect(prefs.enforceDailyGoal, isFalse);
    expect(prefs.mobileServerPort, 8642);
    expect(prefs.backgroundMode, BackgroundSourceMode.mirror);
    expect(prefs.backgroundPath, isNull);
    expect(prefs.backgroundUrl, isNull);
    expect(prefs.backgroundLibraryShowId, isNull);
    expect(prefs.backgroundScale, 1);
    expect(prefs.backgroundOffsetX, 0);
    expect(prefs.backgroundOffsetY, 0);
    expect(prefs.backgroundDim, 0.70);
    expect(prefs.backgroundBlur, 3.8);
    expect(prefs.backgroundMirror, isFalse);
    expect(prefs.backgroundPlaylist, isEmpty);
    expect(prefs.backgroundPlaylistEnabled, isFalse);
    expect(prefs.backgroundRotationSeconds, 30);

    await repository.setSubtitleFontSize(34);
    await repository.setShowFurigana(false);
    await repository.setDayCutover(6);
    await repository.setMascotEnabled(false);
    await repository.setReducedMotion(true);
    await repository.setHighContrast(true);
    await repository.setUiTextScale(1.2);
    await repository.setAutoPauseOnLookup(false);
    await repository.setDailyGoal(120);
    await repository.setEnforceDailyGoal(true);
    await repository.setMobileServerPort(9001);
    await repository.setCustomBackground('/tmp/custom.png');
    await repository.setBackgroundScale(1.8);
    await repository.setBackgroundOffsetX(-0.4);
    await repository.setBackgroundOffsetY(0.3);
    await repository.setBackgroundDim(0.25);
    await repository.setBackgroundBlur(12.5);
    await repository.setBackgroundMirror(true);
    await repository.setBackgroundPlaylist(const [
      BackgroundPlaylistItem(id: 'one', path: '/tmp/one.png', label: 'One'),
      BackgroundPlaylistItem(
        id: 'two',
        path: '/tmp/two.jpg',
        label: 'Two',
        source: BackgroundPlaylistSource.anilist,
        originalUrl: 'https://example.invalid/two.jpg',
        showId: '42',
      ),
    ]);
    await repository.setBackgroundPlaylistEnabled(true);
    await repository.setBackgroundRotationSeconds(120);
    prefs = await repository.load();
    expect(prefs.subtitleFontSize, 34);
    expect(prefs.showFurigana, isFalse);
    expect(prefs.dayCutoverHour, 6);
    expect(prefs.mascotEnabled, isFalse);
    expect(prefs.reducedMotion, isTrue);
    expect(prefs.highContrast, isTrue);
    expect(prefs.uiTextScale, 1.2);
    expect(prefs.autoPauseOnLookup, isFalse);
    expect(prefs.dailyGoal, 120);
    expect(prefs.enforceDailyGoal, isTrue);
    expect(prefs.mobileServerPort, 9001);
    expect(prefs.backgroundMode, BackgroundSourceMode.custom);
    expect(prefs.backgroundPath, '/tmp/custom.png');
    expect(prefs.backgroundScale, 1.8);
    expect(prefs.backgroundOffsetX, -0.4);
    expect(prefs.backgroundOffsetY, 0.3);
    expect(prefs.backgroundDim, 0.25);
    expect(prefs.backgroundBlur, 12.5);
    expect(prefs.backgroundMirror, isTrue);
    expect(prefs.backgroundPlaylistEnabled, isTrue);
    expect(prefs.backgroundRotationSeconds, 120);
    expect(prefs.backgroundPlaylist, hasLength(2));
    expect(prefs.backgroundPlaylist.first.id, 'one');
    expect(prefs.backgroundPlaylist.first.label, 'One');
    expect(
      prefs.backgroundPlaylist.first.source,
      BackgroundPlaylistSource.custom,
    );
    expect(
      prefs.backgroundPlaylist.last.source,
      BackgroundPlaylistSource.anilist,
    );
    expect(
      prefs.backgroundPlaylist.last.originalUrl,
      'https://example.invalid/two.jpg',
    );
    expect(prefs.backgroundPlaylist.last.showId, '42');

    await repository.setDownloadedBackground('/tmp/url.jpg', 'https://x/y.jpg');
    prefs = await repository.load();
    expect(prefs.backgroundMode, BackgroundSourceMode.url);
    expect(prefs.backgroundPath, '/tmp/url.jpg');
    expect(prefs.backgroundUrl, 'https://x/y.jpg');

    await repository.setLibraryBackground('show-1', '/tmp/library.webp');
    prefs = await repository.load();
    expect(prefs.backgroundMode, BackgroundSourceMode.library);
    expect(prefs.backgroundLibraryShowId, 'show-1');
    expect(prefs.backgroundPath, '/tmp/library.webp');

    await repository.resetBackground();
    prefs = await repository.load();
    expect(prefs.backgroundMode, BackgroundSourceMode.mirror);
    expect(prefs.backgroundPath, isNull);
    expect(prefs.backgroundUrl, isNull);
    expect(prefs.backgroundLibraryShowId, isNull);
    expect(prefs.backgroundScale, 1);
    expect(prefs.backgroundDim, 0.70);
    expect(prefs.backgroundBlur, 3.8);
    expect(prefs.backgroundMirror, isFalse);
    expect(prefs.backgroundPlaylist, isEmpty);
    expect(prefs.backgroundPlaylistEnabled, isFalse);
    expect(prefs.backgroundRotationSeconds, 30);

    var map = await repository.loadShortcuts();
    expect(map.binding(ShortcutAction.reveal), 'space');
    expect(map.conflict('3'), ShortcutAction.good);
    expect(map.conflict('3', ignore: ShortcutAction.good), isNull);
    map = map.withBinding(ShortcutAction.reveal, 'x');
    await repository.saveShortcuts(map);
    expect(
      (await repository.loadShortcuts()).binding(ShortcutAction.reveal),
      'x',
    );
    await repository.resetShortcuts();
    expect(
      (await repository.loadShortcuts()).binding(ShortcutAction.reveal),
      'space',
    );
  });

  test(
    'background rotation clamps and malformed playlist JSON is ignored',
    () async {
      final database = AppDatabase.memory();
      addTearDown(database.close);
      final settings = SettingsRepository(database);
      final repository = PreferencesRepository(settings);

      await repository.setBackgroundRotationSeconds(1);
      expect((await repository.load()).backgroundRotationSeconds, 10);
      await repository.setBackgroundRotationSeconds(99999);
      expect((await repository.load()).backgroundRotationSeconds, 1800);

      await settings.setString('background.playlist', 'not json');
      expect((await repository.load()).backgroundPlaylist, isEmpty);

      await settings.setString(
        'background.playlist',
        '[{"id":"ok","path":"/tmp/a.png"},{"id":7,"path":"/tmp/b.png"},{}]',
      );
      final parsed = (await repository.load()).backgroundPlaylist;
      expect(parsed, hasLength(1));
      expect(parsed.single.id, 'ok');
      expect(parsed.single.label, 'a.png');
    },
  );

  test('daily goal supports no goal and clamps custom values', () async {
    final database = AppDatabase.memory();
    addTearDown(database.close);
    final repository = PreferencesRepository(SettingsRepository(database));

    await repository.setDailyGoal(0);
    final prefs = await repository.load();
    expect(prefs.dailyGoal, 0);
    expect(prefs.enforceDailyGoal, isFalse);

    await repository.setDailyGoal(-20);
    expect((await repository.load()).dailyGoal, 0);
    await repository.setDailyGoal(999999);
    expect(
      (await repository.load()).dailyGoal,
      PreferencesRepository.maxDailyGoal,
    );
  });

  test('shortcut activators map common keys', () {
    final activator = ShortcutMap.activatorFor('ctrl+z');
    expect(activator.trigger, LogicalKeyboardKey.keyZ);
    expect(activator.control, isTrue);
    expect(ShortcutMap.activatorFor('space').trigger, LogicalKeyboardKey.space);
    expect(ShortcutMap.activatorFor('4').trigger, LogicalKeyboardKey.digit4);
  });
}
