import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/theme/app_theme.dart';
import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/settings/secret_store.dart';
import 'package:andillo/core/settings/settings_repository.dart';
import 'package:andillo/features/ai/data/ai_profile_repository.dart';
import 'package:andillo/features/ai/domain/ai_models.dart';
import 'package:andillo/features/ai/presentation/ai_panel.dart';
import 'package:andillo/features/library/data/library_repository.dart';
import 'package:andillo/features/library/domain/library_models.dart';
import 'package:andillo/features/library/presentation/library_screen.dart';
import 'package:andillo/features/library/presentation/show_detail_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/pump_app.dart';

Widget _wrap(AppDatabase database, Widget child, {SecretStore? secretStore}) {
  return ProviderScope(
    overrides: [
      appDatabaseProvider.overrideWithValue(database),
      if (secretStore != null)
        secretStoreProvider.overrideWithValue(secretStore),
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

Future<void> _seedShow(AppDatabase database) async {
  final now = DateTime.now();
  final repository = LibraryRepository(database);
  final show = Show(
    id: 'show-1',
    title: 'Frieren',
    seasonYear: 2023,
    createdAt: now,
    updatedAt: now,
  );
  await repository.upsertShow(show);
  await repository.upsertEpisode(
    Episode(
      id: 'episode-1',
      showId: show.id,
      number: 1,
      title: 'The Journey Begins',
      videoPath: '/tmp/andillo-does-not-exist.mkv',
      addedAt: now,
      updatedAt: now,
    ),
  );
}

void _expectTooltip(WidgetTester tester, String tooltip) {
  expect(find.byTooltip(tooltip), findsOneWidget);
  expect(tester.getSemantics(find.byTooltip(tooltip)).tooltip, tooltip);
}

void main() {
  testWidgets('library tile exposes a semantic label', (tester) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final handle = tester.ensureSemantics();
    final database = AppDatabase.memory();
    addTearDown(database.close);
    await tester.runAsync(() => _seedShow(database));

    await tester.pumpWidget(_wrap(database, const LibraryScreen()));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel(RegExp('Frieren')), findsWidgets);
    handle.dispose();
  });

  testWidgets('show detail icon-only buttons expose tooltip semantics', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(600, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final handle = tester.ensureSemantics();
    final database = AppDatabase.memory();
    addTearDown(database.close);
    await tester.runAsync(() => _seedShow(database));

    await tester.pumpWidget(
      _wrap(database, const ShowDetailScreen(showId: 'show-1')),
    );
    await tester.pumpAndSettle();
    _expectTooltip(tester, 'Delete show');
    _expectTooltip(tester, 'Edit show');
    _expectTooltip(tester, 'Generate all thumbnails');
    _expectTooltip(tester, 'Add episode');
    handle.dispose();
  });

  testWidgets('AI panel icon-only controls expose tooltip semantics', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final handle = tester.ensureSemantics();
    final database = AppDatabase.memory();
    addTearDown(database.close);
    final secrets = MemorySecretStore();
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
      _wrap(
        database,
        secretStore: secrets,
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

    _expectTooltip(tester, 'Close');
    _expectTooltip(tester, 'AI settings');
    handle.dispose();
  });

  testWidgets('settings app bar exposes a labelled home control', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final handle = tester.ensureSemantics();

    await pumpAndilloApp(tester);
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    _expectTooltip(tester, 'Home');
    handle.dispose();
  });
}
