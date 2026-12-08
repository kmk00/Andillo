import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/settings/settings_repository.dart';
import 'package:andillo/features/settings/data/preferences_repository.dart';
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
    expect(prefs.mobileServerPort, 8642);

    await repository.setSubtitleFontSize(34);
    await repository.setShowFurigana(false);
    await repository.setDayCutover(6);
    await repository.setMascotEnabled(false);
    await repository.setReducedMotion(true);
    await repository.setHighContrast(true);
    await repository.setUiTextScale(1.2);
    await repository.setAutoPauseOnLookup(false);
    await repository.setMobileServerPort(9001);
    prefs = await repository.load();
    expect(prefs.subtitleFontSize, 34);
    expect(prefs.showFurigana, isFalse);
    expect(prefs.dayCutoverHour, 6);
    expect(prefs.mascotEnabled, isFalse);
    expect(prefs.reducedMotion, isTrue);
    expect(prefs.highContrast, isTrue);
    expect(prefs.uiTextScale, 1.2);
    expect(prefs.autoPauseOnLookup, isFalse);
    expect(prefs.mobileServerPort, 9001);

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

  test('shortcut activators map common keys', () {
    final activator = ShortcutMap.activatorFor('ctrl+z');
    expect(activator.trigger, LogicalKeyboardKey.keyZ);
    expect(activator.control, isTrue);
    expect(ShortcutMap.activatorFor('space').trigger, LogicalKeyboardKey.space);
    expect(ShortcutMap.activatorFor('4').trigger, LogicalKeyboardKey.digit4);
  });
}
