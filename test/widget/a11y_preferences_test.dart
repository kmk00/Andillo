import 'package:andillo/app/app.dart';
import 'package:andillo/app/theme/theme_extensions.dart';
import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/settings/settings_repository.dart';
import 'package:andillo/features/onboarding/data/onboarding_repository.dart';
import 'package:andillo/features/settings/data/preferences_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<AppDatabase> _pumpApp(WidgetTester tester) async {
  final database = AppDatabase.memory();
  addTearDown(database.close);
  await SettingsRepository(database)
      .setBool(OnboardingRepository.completedKey, value: true);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [appDatabaseProvider.overrideWithValue(database)],
      child: const AndilloApp(),
    ),
  );
  await tester.pumpAndSettle();
  return database;
}

void main() {
  testWidgets('stored accessibility preferences reach theme and MediaQuery', (
    tester,
  ) async {
    final database = AppDatabase.memory();
    addTearDown(database.close);
    final settings = SettingsRepository(database);
    await settings.setBool(OnboardingRepository.completedKey, value: true);
    final preferences = PreferencesRepository(settings);
    await preferences.setReducedMotion(true);
    await preferences.setHighContrast(true);
    await preferences.setUiTextScale(1.5);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(database)],
        child: const AndilloApp(),
      ),
    );
    await tester.pumpAndSettle();

    final context = tester.element(find.text('Immerse'));
    final media = MediaQuery.of(context);
    expect(media.highContrast, isTrue);
    expect(media.disableAnimations, isTrue);
    expect(media.textScaler.scale(10), closeTo(15, 0.01));
    final colors = Theme.of(context).extension<AndilloColors>()!;
    expect(colors.text, AndilloColors.highContrast.text);
    expect(colors.border, AndilloColors.highContrast.border);
  });

  testWidgets('settings switches propagate and persist', (tester) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final database = await _pumpApp(tester);
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    expect(find.text('High contrast'), findsOneWidget);
    await tester.tap(find.text('High contrast'));
    await tester.pumpAndSettle();

    var context = tester.element(find.text('High contrast'));
    expect(MediaQuery.of(context).highContrast, isTrue);
    expect(
      Theme.of(context).extension<AndilloColors>()!.text,
      AndilloColors.highContrast.text,
    );

    await tester.tap(find.text('Reduce motion'));
    await tester.pumpAndSettle();

    context = tester.element(find.text('Reduce motion'));
    expect(MediaQuery.of(context).disableAnimations, isTrue);
    final settings = SettingsRepository(database);
    expect(await settings.getBool('ui.highContrast'), isTrue);
    expect(await settings.getBool('ui.reducedMotion'), isTrue);
  });
}
