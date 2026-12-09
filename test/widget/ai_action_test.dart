import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/theme/app_theme.dart';
import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/settings/secret_store.dart';
import 'package:andillo/core/settings/settings_repository.dart';
import 'package:andillo/features/ai/data/ai_client.dart';
import 'package:andillo/features/ai/data/ai_profile_repository.dart';
import 'package:andillo/features/ai/domain/ai_models.dart';
import 'package:andillo/features/ai/presentation/ai_panel.dart';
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

  Widget wrap(Widget child) {
    return ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        secretStoreProvider.overrideWithValue(secrets),
        aiHttpClientProvider.overrideWithValue(
          MockClient((request) async => http.Response('', 500)),
        ),
      ],
      child: MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AndilloTheme.dark(),
        home: Scaffold(body: SizedBox(width: 420, height: 900, child: child)),
      ),
    );
  }

  Future<void> saveProfile(WidgetTester tester) async {
    await tester.runAsync(
      () => AiProfileRepository(database, secrets, SettingsRepository(database))
          .save(
            name: 'Local test',
            provider: AiProvider.ollama,
            baseUrl: 'http://localhost:11434/v1',
            model: 'demo-model',
          ),
    );
  }

  bool isSelected(WidgetTester tester, String label) {
    final chip = tester.widget<FilterChip>(
      find.widgetWithText(FilterChip, label),
    );
    return chip.selected;
  }

  AiPanel panel({
    required AiWordContext? word,
    required AiAction initialAction,
    required bool autoRun,
    ValueChanged<AiAction>? onActionChanged,
  }) {
    return AiPanel(
      locale: 'en',
      currentLine: const AiLine(text: '昨日は映画を見ました。'),
      previousLines: const [],
      selectedWord: word,
      initialAction: initialAction,
      autoRun: autoRun,
      onClose: () {},
      onConfigure: () {},
      onActionChanged: onActionChanged,
    );
  }

  testWidgets('a new word keeps Examples instead of resetting to Word', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await saveProfile(tester);

    AiAction? lastAction;
    await tester.pumpWidget(
      wrap(
        panel(
          word: const AiWordContext(expression: '映画', matchedForm: '映画'),
          initialAction: AiAction.examples,
          autoRun: false,
          onActionChanged: (action) => lastAction = action,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(isSelected(tester, 'Examples'), isTrue);

    await tester.pumpWidget(
      wrap(
        panel(
          word: const AiWordContext(expression: '友達', matchedForm: '友達'),
          initialAction: AiAction.explainLine,
          autoRun: true,
          onActionChanged: (action) => lastAction = action,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(isSelected(tester, 'Examples'), isTrue);
    expect(isSelected(tester, 'Word'), isFalse);
    expect(lastAction, AiAction.examples);
  });

  testWidgets('a word arriving from a line action falls back to Word', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await saveProfile(tester);

    AiAction? lastAction;
    await tester.pumpWidget(
      wrap(
        panel(
          word: null,
          initialAction: AiAction.translate,
          autoRun: false,
          onActionChanged: (action) => lastAction = action,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(isSelected(tester, 'Translate'), isTrue);

    await tester.pumpWidget(
      wrap(
        panel(
          word: const AiWordContext(expression: '映画', matchedForm: '映画'),
          initialAction: AiAction.translate,
          autoRun: true,
          onActionChanged: (action) => lastAction = action,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(isSelected(tester, 'Word'), isTrue);
    expect(isSelected(tester, 'Translate'), isFalse);
    expect(lastAction, AiAction.explainWord);
  });
}
