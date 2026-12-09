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
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

class _CapturingAiClient extends OpenAiCompatibleClient {
  _CapturingAiClient() : super(http.Client(), MemorySecretStore());

  final requests = <List<AiMessage>>[];

  @override
  Stream<AiChunk> streamChat({
    required AiProfile profile,
    required List<AiMessage> messages,
    AiCancelToken? cancelToken,
    String? keyOverride,
    double? temperature,
    int? maxTokens,
    String? sessionId,
    Duration timeout = const Duration(seconds: 120),
  }) async* {
    requests.add(messages);
    yield const AiChunk(
      delta:
          '{"expression":"友達","sentence":"友達と話す。",'
          '"definitions":["friend"]}',
    );
    yield const AiChunk(done: true);
  }
}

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

  Widget wrap(Widget child, {OpenAiCompatibleClient? aiClient}) {
    return ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        secretStoreProvider.overrideWithValue(secrets),
        aiHttpClientProvider.overrideWithValue(
          MockClient((request) async => http.Response('', 500)),
        ),
        if (aiClient != null) aiClientProvider.overrideWithValue(aiClient),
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

  testWidgets('draft card stays selected for a new word and uses its context', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await saveProfile(tester);
    final client = _CapturingAiClient();

    expect(AiPanel.isWordAction(AiAction.draftCard), isTrue);

    AiAction? lastAction;
    await tester.pumpWidget(
      wrap(
        panel(
          word: const AiWordContext(expression: '映画', matchedForm: '映画'),
          initialAction: AiAction.draftCard,
          autoRun: false,
          onActionChanged: (action) => lastAction = action,
        ),
        aiClient: client,
      ),
    );
    await tester.pumpAndSettle();
    expect(isSelected(tester, 'Draft card'), isTrue);

    await tester.pumpWidget(
      wrap(
        panel(
          word: const AiWordContext(
            expression: '友達',
            matchedForm: '友達',
            reading: 'ともだち',
          ),
          initialAction: AiAction.draftCard,
          autoRun: true,
          onActionChanged: (action) => lastAction = action,
        ),
        aiClient: client,
      ),
    );
    await tester.pumpAndSettle();

    expect(isSelected(tester, 'Draft card'), isTrue);
    expect(isSelected(tester, 'Word'), isFalse);
    expect(lastAction, AiAction.draftCard);
    expect(client.requests, isNotEmpty);
    final payload =
        jsonDecode(client.requests.last.last.content) as Map<String, dynamic>;
    expect(payload['action'], AiAction.draftCard.value);
    final context = payload['context'] as Map<String, dynamic>;
    final selectedWord = context['selectedWord'] as Map<String, dynamic>;
    expect(selectedWord['expression'], '友達');
    expect(selectedWord['reading'], 'ともだち');
  });
}
