import 'dart:convert';

import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/theme/app_theme.dart';
import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/settings/secret_store.dart';
import 'package:andillo/core/settings/settings_repository.dart';
import 'package:andillo/features/ai/data/ai_client.dart';
import 'package:andillo/features/ai/data/ai_profile_repository.dart';
import 'package:andillo/features/ai/domain/ai_models.dart';
import 'package:andillo/features/ai/presentation/ai_panel.dart';
import 'package:andillo/features/ai/presentation/ai_settings_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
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

  Widget wrap(Widget child, {http.Client? httpClient}) {
    return ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        secretStoreProvider.overrideWithValue(secrets),
        if (httpClient != null)
          aiHttpClientProvider.overrideWithValue(httpClient),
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

  testWidgets('word action without a selected word shows the Shift hint', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final repository = AiProfileRepository(
      database,
      secrets,
      SettingsRepository(database),
    );
    await tester.runAsync(
      () => repository.save(
        name: 'Local test',
        provider: AiProvider.ollama,
        baseUrl: 'http://localhost:11434/v1',
        model: 'demo-model',
      ),
    );

    await tester.pumpWidget(
      wrap(
        Scaffold(
          body: SizedBox(
            width: 400,
            height: 800,
            child: AiPanel(
              locale: 'en',
              currentLine: const AiLine(text: '映画を見た。'),
              previousLines: const [],
              onClose: () {},
              onConfigure: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Word'));
    await tester.pumpAndSettle();

    expect(find.textContaining('hold Shift'), findsOneWidget);
    expect(find.textContaining('Tip: Shift + right-click'), findsOneWidget);
    expect(find.text('Retry'), findsNothing);
    expect(find.text('Configure AI'), findsNothing);
    expect(find.byType(TextField), findsNothing);
  });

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
    final save = find.widgetWithText(FilledButton, 'Save');
    await tester.ensureVisible(save);
    await tester.pumpAndSettle();
    await tester.tap(save);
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

  testWidgets('fetching models before save creates exactly one profile', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final httpClient = MockClient((request) async {
      expect(request.url.path, '/v1/models');
      return http.Response(
        jsonEncode({
          'data': [
            {'id': 'picked-model'},
            {'id': 'other-model'},
          ],
        }),
        200,
        headers: {'content-type': 'application/json'},
      );
    });

    await tester.pumpWidget(
      wrap(const AiSettingsScreen(), httpClient: httpClient),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add profile').last);
    await tester.pumpAndSettle();

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'Fetched profile');
    await tester.enterText(fields.at(1), 'http://localhost:11434/v1');

    final fetch = find.byIcon(Icons.cloud_download_outlined).last;
    await tester.ensureVisible(fetch);
    await tester.pumpAndSettle();
    await tester.tap(fetch);
    await tester.pumpAndSettle();

    // Fetching models must not persist a draft profile.
    var rows = await tester.runAsync(
      () => database.select(database.aiProfiles).get(),
    );
    expect(rows, isEmpty);

    await tester.tap(find.text('picked-model'));
    await tester.pumpAndSettle();

    final save = find.widgetWithText(FilledButton, 'Save');
    await tester.ensureVisible(save);
    await tester.pumpAndSettle();
    await tester.tap(save);
    await tester.pumpAndSettle();

    rows = await tester.runAsync(
      () => database.select(database.aiProfiles).get(),
    );
    expect(rows, hasLength(1));
    expect(rows!.single.name, 'Fetched profile');
    expect(rows.single.model, 'picked-model');

    final repository = AiProfileRepository(
      database,
      secrets,
      SettingsRepository(database),
    );
    final active = await tester.runAsync(repository.activeProfile);
    expect(active?.id, rows.single.id);
  });
}
