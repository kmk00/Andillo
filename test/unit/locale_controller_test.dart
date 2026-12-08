import 'dart:ui';

import 'package:andillo/app/locale_provider.dart';
import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/settings/settings_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('persists and clears the locale setting', () async {
    final database = AppDatabase.memory();
    addTearDown(database.close);

    final container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(database)],
    );
    addTearDown(container.dispose);

    expect(container.read(localeProvider), isNull);

    await container.read(localeProvider.notifier).setLocale(const Locale('pl'));

    expect(container.read(localeProvider), const Locale('pl'));
    expect(
      await SettingsRepository(database).getString(localeSettingKey),
      'pl',
    );

    await container.read(localeProvider.notifier).setLocale(null);

    expect(container.read(localeProvider), isNull);
    expect(
      await SettingsRepository(database).getString(localeSettingKey),
      isNull,
    );
  });
}
