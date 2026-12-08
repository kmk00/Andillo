import 'dart:ui';

import 'package:andillo/app/app.dart';
import 'package:andillo/app/locale_provider.dart';
import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/settings/settings_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Pumps the full app with an in-memory database.
///
/// The caller gets the database so it can inspect settings; the helper registers
/// its disposal with the test framework.
Future<AppDatabase> pumpAndilloApp(
  WidgetTester tester, {
  Locale? initialLocale,
}) async {
  final database = AppDatabase.memory();
  addTearDown(database.close);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        initialLocaleProvider.overrideWithValue(initialLocale),
      ],
      child: const AndilloApp(),
    ),
  );
  await tester.pumpAndSettle();
  return database;
}
