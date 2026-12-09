import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/theme/app_theme.dart';
import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/settings/settings_repository.dart';
import 'package:andillo/features/settings/data/preferences_repository.dart';
import 'package:andillo/features/settings/domain/app_preferences.dart';
import 'package:andillo/features/settings/presentation/settings_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late AppDatabase database;
  late PreferencesRepository repository;

  setUp(() {
    database = AppDatabase.memory();
    repository = PreferencesRepository(SettingsRepository(database));
  });

  tearDown(() => database.close());

  Widget wrap() {
    return ProviderScope(
      overrides: [appDatabaseProvider.overrideWithValue(database)],
      child: MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AndilloTheme.dark(),
        home: const SettingsScreen(),
      ),
    );
  }

  void useDesktop(WidgetTester tester) {
    tester.view.physicalSize = const Size(1400, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Future<AppPreferences> loadPrefs(WidgetTester tester) async {
    return (await tester.runAsync(repository.load))!;
  }

  testWidgets('appearance exposes the background editor and saves the source', (
    tester,
  ) async {
    useDesktop(tester);
    await tester.pumpWidget(wrap());
    await tester.pumpAndSettle();

    expect(find.text('App background'), findsOneWidget);
    expect(find.text('Banner collage'), findsWidgets);
    expect(find.byKey(SettingsScreen.backgroundPreviewKey), findsOneWidget);
    expect(find.byKey(SettingsScreen.backgroundSourceKey), findsOneWidget);

    await tester.tap(find.text('Image URL'));
    await tester.pumpAndSettle();
    expect((await loadPrefs(tester)).backgroundMode, BackgroundSourceMode.url);
    expect(find.byKey(SettingsScreen.backgroundUrlFieldKey), findsOneWidget);
    expect(find.byKey(SettingsScreen.backgroundDownloadKey), findsOneWidget);

    await tester.tap(find.text('From library'));
    await tester.pumpAndSettle();
    expect(
      (await loadPrefs(tester)).backgroundMode,
      BackgroundSourceMode.library,
    );
    expect(find.text('Your library is empty.'), findsOneWidget);

    await tester.tap(find.text('Local image'));
    await tester.pumpAndSettle();
    expect(
      (await loadPrefs(tester)).backgroundMode,
      BackgroundSourceMode.custom,
    );
    expect(find.byKey(SettingsScreen.backgroundChooseFileKey), findsOneWidget);
  });

  testWidgets('sliders persist and reset restores the defaults', (
    tester,
  ) async {
    useDesktop(tester);
    await tester.pumpWidget(wrap());
    await tester.pumpAndSettle();

    tester
        .widget<Slider>(find.byKey(SettingsScreen.backgroundZoomKey))
        .onChanged!(1.8);
    tester
        .widget<Slider>(find.byKey(SettingsScreen.backgroundOffsetXKey))
        .onChanged!(-0.4);
    tester
        .widget<Slider>(find.byKey(SettingsScreen.backgroundOffsetYKey))
        .onChanged!(0.3);
    tester
        .widget<Slider>(find.byKey(SettingsScreen.backgroundDimKey))
        .onChanged!(0.25);
    tester
        .widget<Slider>(find.byKey(SettingsScreen.backgroundBlurKey))
        .onChanged!(12.5);
    await tester.pumpAndSettle();

    var prefs = await loadPrefs(tester);
    expect(prefs.backgroundScale, 1.8);
    expect(prefs.backgroundOffsetX, -0.4);
    expect(prefs.backgroundOffsetY, 0.3);
    expect(prefs.backgroundDim, 0.25);
    expect(prefs.backgroundBlur, 12.5);

    await tester.tap(find.byKey(SettingsScreen.backgroundResetKey));
    await tester.pumpAndSettle();

    prefs = await loadPrefs(tester);
    expect(prefs.backgroundMode, BackgroundSourceMode.mirror);
    expect(prefs.backgroundScale, 1);
    expect(prefs.backgroundOffsetX, 0);
    expect(prefs.backgroundOffsetY, 0);
    expect(prefs.backgroundDim, 0.70);
    expect(prefs.backgroundBlur, 3.8);
  });
}
