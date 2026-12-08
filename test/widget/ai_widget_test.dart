import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/theme/app_theme.dart';
import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/settings/secret_store.dart';
import 'package:andillo/core/settings/settings_repository.dart';
import 'package:andillo/features/ai/presentation/ai_settings_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late AppDatabase database;
  late MemorySecretStore secrets;

  setUp(() {
    database = AppDatabase.memory();
    secrets = MemorySecretStore();
  });

  tearDown(() async {
    await database.close();
  });

  Widget wrap(Widget child) {
    return ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        secretStoreProvider.overrideWithValue(secrets),
      ],
      child: MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AndilloTheme.dark(),
        home: child,
      ),
    );
  }

  testWidgets('AI settings adds a profile', (tester) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(wrap(const AiSettingsScreen()));
    await tester.pumpAndSettle();

    expect(find.text('No AI profiles configured.'), findsOneWidget);
    await tester.tap(find.text('Add profile').last);
    await tester.pumpAndSettle();

    final fields = find.byType(TextField);
    expect(fields, findsWidgets);
    await tester.enterText(fields.at(0), 'Local test');
    await tester.enterText(fields.at(2), 'demo-model');
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();

    expect(find.text('Local test'), findsOneWidget);
    expect(find.textContaining('demo-model'), findsWidgets);
    final rows = await tester.runAsync(
      () => database.select(database.aiProfiles).get(),
    );
    expect(rows, hasLength(1));
    expect(rows!.single.name, 'Local test');
    expect(rows.single.model, 'demo-model');
  });
}
