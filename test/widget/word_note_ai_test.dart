import 'dart:convert';

import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/theme/app_theme.dart';
import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/settings/secret_store.dart';
import 'package:andillo/core/settings/settings_repository.dart';
import 'package:andillo/features/ai/data/ai_client.dart';
import 'package:andillo/features/ai/data/ai_profile_repository.dart';
import 'package:andillo/features/ai/domain/ai_models.dart';
import 'package:andillo/features/word_notes/presentation/word_note_ai_dialog.dart';
import 'package:andillo/features/word_notes/presentation/word_note_editor_dialog.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';

class _FakeNoteAiClient extends OpenAiCompatibleClient {
  _FakeNoteAiClient(this.answer) : super(http.Client(), MemorySecretStore());

  final String answer;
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
    yield AiChunk(delta: answer);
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

  Widget wrap(
    Widget child, {
    OpenAiCompatibleClient? aiClient,
    bool showDialogHost = true,
    Locale locale = const Locale('en'),
  }) {
    return ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        secretStoreProvider.overrideWithValue(secrets),
        if (aiClient != null) aiClientProvider.overrideWithValue(aiClient),
      ],
      child: MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AndilloTheme.dark(),
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 520,
              child: showDialogHost
                  ? Builder(
                      builder: (context) => TextButton(
                        onPressed: () => showDialog<void>(
                          context: context,
                          builder: (_) => child,
                        ),
                        child: const Text('open'),
                      ),
                    )
                  : child,
            ),
          ),
        ),
      ),
    );
  }

  void useDesktopSurface(WidgetTester tester) {
    tester.view.physicalSize = const Size(1400, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Future<void> saveProfile() {
    return AiProfileRepository(
      database,
      secrets,
      SettingsRepository(database),
    ).save(
      name: 'Local test',
      provider: AiProvider.ollama,
      baseUrl: 'http://localhost:11434/v1',
      model: 'demo-model',
    );
  }

  testWidgets('AI note generator shows a clear no-profile state', (
    tester,
  ) async {
    useDesktopSurface(tester);
    await tester.pumpWidget(
      wrap(const WordNoteEditorDialog(expression: '映画', reading: 'えいが')),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(TextButton, 'Generate AI note'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'No AI profile is configured. Add one in AI settings to generate notes.',
      ),
      findsOneWidget,
    );
    expect(find.text('Open AI settings'), findsOneWidget);
    expect(find.byType(WordNoteAiDialog), findsOneWidget);
  });

  testWidgets(
    'generates an Examples note with a custom prompt and inserts it',
    (tester) async {
      useDesktopSurface(tester);
      await tester.runAsync(saveProfile);
      final client = _FakeNoteAiClient('## Examples\n\n- 映画を見る。');
      await tester.pumpWidget(
        wrap(
          const WordNoteEditorDialog(expression: '映画', reading: 'えいが'),
          aiClient: client,
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(TextButton, 'Generate AI note'));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(FilterChip, 'Examples'));
      await tester.pump();

      final prompt = find.descendant(
        of: find.byType(WordNoteAiDialog),
        matching: find.byType(TextField),
      );
      await tester.enterText(prompt, 'Use a memory hook.');
      await tester.tap(find.widgetWithText(FilledButton, 'Generate'));
      await tester.pumpAndSettle();

      expect(find.text('Insert into note'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Insert into note'));
      await tester.pumpAndSettle();

      expect(find.byType(WordNoteAiDialog), findsNothing);
      final body = tester.widget<TextField>(find.byType(TextField).at(1));
      expect(body.controller!.text, contains('## Examples'));
      expect(body.controller!.text, contains('映画を見る。'));

      expect(client.requests, hasLength(1));
      final payload = jsonDecode(
        client.requests.single.last.content,
      ) as Map<String, dynamic>;
      expect(payload['action'], AiAction.examples.value);
      final context = payload['context'] as Map<String, dynamic>;
      expect(context['userQuestion'], 'Use a memory hook.');
      final selectedWord = context['selectedWord'] as Map<String, dynamic>;
      expect(selectedWord['expression'], '映画');
      expect(selectedWord['reading'], 'えいが');
    },
  );

  testWidgets('Przykłady sends examples action with a no-form-analysis guard', (
    tester,
  ) async {
    useDesktopSurface(tester);
    await tester.runAsync(saveProfile);
    final client = _FakeNoteAiClient('## Przykłady\n\n- まだ決めてなかった。');
    await tester.pumpWidget(
      wrap(
        const WordNoteEditorDialog(expression: '決める', reading: 'きめる'),
        aiClient: client,
        locale: const Locale('pl'),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(TextButton, 'Wygeneruj notatkę AI'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilterChip, 'Przykłady'));
    await tester.pump();

    final prompt = find.descendant(
      of: find.byType(WordNoteAiDialog),
      matching: find.byType(TextField),
    );
    await tester.enterText(prompt, 'Dodaj wskazówkę.');
    await tester.tap(find.widgetWithText(FilledButton, 'Generuj'));
    await tester.pumpAndSettle();

    expect(client.requests, hasLength(1));
    final messages = client.requests.single;
    final payload = jsonDecode(messages.last.content) as Map<String, dynamic>;
    expect(payload['action'], AiAction.examples.value);
    final context = payload['context'] as Map<String, dynamic>;
    expect(context['userQuestion'], 'Dodaj wskazówkę.');
    final customInstruction = context['customInstruction'] as String;
    expect(customInstruction, contains('The user explicitly chose Examples'));
    expect(customInstruction, contains('Return usage examples only'));
    expect(customInstruction, contains('do not explain the form'));
    expect(messages.first.content, contains('Return usage examples only'));
    expect(payload['instruction'], contains('Do NOT explain'));
  });

  testWidgets('Markdown shortcuts wrap the selection and toggle headings', (
    tester,
  ) async {
    useDesktopSurface(tester);
    await tester.pumpWidget(wrap(const WordNoteEditorDialog(expression: '映画')));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    final bodyFinder = find.byType(TextField).at(1);
    await tester.enterText(bodyFinder, 'hello');
    await tester.pump();
    final controller = tester.widget<TextField>(bodyFinder).controller!
      ..selection = const TextSelection(baseOffset: 0, extentOffset: 5);
    await tester.pump();

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyB);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pump();
    expect(controller.text, '**hello**');
    expect(
      controller.selection,
      const TextSelection(baseOffset: 2, extentOffset: 7),
    );

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyI);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pump();
    expect(controller.text, '***hello***');

    await tester.enterText(bodyFinder, 'title');
    controller.selection = const TextSelection.collapsed(offset: 5);
    await tester.pump();
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.digit1);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pump();
    expect(controller.text, '# title');

    await tester.enterText(bodyFinder, 'item');
    controller.selection = const TextSelection.collapsed(offset: 4);
    await tester.pump();
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyU);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pump();
    expect(controller.text, '- item');
  });

  testWidgets('Markdown shortcut with an empty cursor inserts markers', (
    tester,
  ) async {
    useDesktopSurface(tester);
    await tester.pumpWidget(wrap(const WordNoteEditorDialog(expression: '映画')));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    final bodyFinder = find.byType(TextField).at(1);
    await tester.enterText(bodyFinder, '');
    await tester.pump();
    final controller = tester.widget<TextField>(bodyFinder).controller!
      ..selection = const TextSelection.collapsed(offset: 0);
    await tester.pump();

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyE);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pump();

    expect(controller.text, '``');
    expect(controller.selection, const TextSelection.collapsed(offset: 1));
  });
}
