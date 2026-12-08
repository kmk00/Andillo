import 'dart:ui';

import 'package:andillo/app/app.dart';
import 'package:andillo/app/locale_provider.dart';
import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/settings/settings_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

Future<AppDatabase> _pumpApp(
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

void main() {
  testWidgets('home shows the two entry points', (tester) async {
    await _pumpApp(tester);

    expect(find.text('Immerse'), findsOneWidget);
    expect(find.text('Study'), findsOneWidget);
  });

  testWidgets('language toggle switches to Polish', (tester) async {
    await _pumpApp(tester);

    await tester.tap(find.text('PL'));
    await tester.pumpAndSettle();

    expect(find.text('Oglądaj'), findsOneWidget);
    expect(find.text('Nauka'), findsOneWidget);
  });

  testWidgets('stored locale is applied on startup', (tester) async {
    await _pumpApp(tester, initialLocale: const Locale('pl'));

    expect(find.text('Oglądaj'), findsOneWidget);
    expect(find.text('Nauka'), findsOneWidget);
  });

  testWidgets('immerse opens the library route', (tester) async {
    await _pumpApp(tester);

    await tester.tap(find.text('Immerse'));
    await tester.pumpAndSettle();

    expect(find.text('Library'), findsOneWidget);
  });
}
