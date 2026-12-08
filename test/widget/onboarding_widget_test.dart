import 'dart:ui';

import 'package:andillo/core/settings/settings_repository.dart';
import 'package:andillo/features/onboarding/data/onboarding_repository.dart';
import 'package:andillo/features/settings/data/preferences_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/pump_app.dart';

void main() {
  testWidgets('fresh install opens onboarding and can switch language', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpAndilloApp(tester, onboardingCompleted: false);

    expect(find.text('Set up Andillo'), findsOneWidget);
    expect(find.text('Welcome to Andillo'), findsOneWidget);
    expect(find.text('Mine a card'), findsOneWidget);

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('Choose your language'), findsOneWidget);
    await tester.tap(find.text('Polski'));
    await tester.pumpAndSettle();

    expect(find.text('Wybierz język'), findsOneWidget);
  });

  testWidgets('onboarding steps can be skipped and finished', (tester) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final database = await pumpAndilloApp(tester, onboardingCompleted: false);

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Skip this step'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Skip this step'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Skip this step'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Skip this step'));
    await tester.pumpAndSettle();

    expect(find.text("You're ready"), findsOneWidget);
    await tester.tap(find.text('Start learning'));
    await tester.pumpAndSettle();

    expect(find.text('Immerse'), findsOneWidget);
    final settings = SettingsRepository(database);
    final onboarding = OnboardingRepository(settings);
    expect((await onboarding.load()).completed, isTrue);
    final preferences = await PreferencesRepository(settings).load();
    expect(preferences.dailyGoal, 50);
  });

  testWidgets(
    'skip setup returns home and setup can be reopened from settings',
    (tester) async {
      tester.view.physicalSize = const Size(1400, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await pumpAndilloApp(tester, onboardingCompleted: false);

      await tester.tap(find.text('Skip setup'));
      await tester.pumpAndSettle();
      expect(find.text('Immerse'), findsOneWidget);

      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      expect(find.text('Setup guide'), findsOneWidget);

      await tester.tap(find.text('Setup guide'));
      await tester.pumpAndSettle();
      expect(find.text('Welcome to Andillo'), findsOneWidget);
    },
  );
}
