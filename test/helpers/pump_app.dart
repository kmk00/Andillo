import 'dart:ui';

import 'package:andillo/app/app.dart';
import 'package:andillo/app/locale_provider.dart';
import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/settings/settings_repository.dart';
import 'package:andillo/features/onboarding/data/onboarding_repository.dart';
import 'package:andillo/features/settings/data/preferences_repository.dart';
import 'package:andillo/features/settings/domain/app_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Pumps the full app with an in-memory database.
///
/// The caller gets the database so it can inspect settings; the helper registers
/// its disposal with the test framework.
Future<AppDatabase> pumpAndilloApp(
  WidgetTester tester, {
  Locale? initialLocale,
  bool onboardingCompleted = true,
  AppPreferences? preferences,
  Future<void> Function(AppDatabase database)? seedDatabase,
}) async {
  final database = AppDatabase.memory();
  addTearDown(database.close);
  if (onboardingCompleted) {
    await SettingsRepository(database)
        .setBool(OnboardingRepository.completedKey, value: true);
  }
  if (seedDatabase != null) {
    await seedDatabase(database);
  }

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        initialLocaleProvider.overrideWithValue(initialLocale),
        if (preferences != null)
          appPreferencesProvider.overrideWith((ref) async => preferences),
      ],
      child: const AndilloApp(),
    ),
  );
  await tester.pumpAndSettle();
  return database;
}
