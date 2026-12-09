import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/theme/app_theme.dart';
import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/settings/settings_repository.dart';
import 'package:andillo/features/word_notes/data/word_note_repository.dart';
import 'package:andillo/features/word_notes/domain/word_note_models.dart';
import 'package:andillo/features/word_notes/presentation/word_note_editor_dialog.dart';
import 'package:andillo/features/word_notes/presentation/word_notes_section.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late AppDatabase database;

  setUp(() {
    database = AppDatabase.memory();
  });

  tearDown(() async {
    await database.close();
  });

  Widget wrap(Widget child) {
    return ProviderScope(
      overrides: [appDatabaseProvider.overrideWithValue(database)],
      child: MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AndilloTheme.dark(),
        home: Scaffold(
          body: Center(child: SizedBox(width: 520, child: child)),
        ),
      ),
    );
  }

  testWidgets('adds, edits and deletes a word note', (tester) async {
    tester.view.physicalSize = const Size(1200, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      wrap(
        const WordNotesSection(
          expression: '映画',
          reading: 'えいが',
          dictionarySource: 'Mini Test Dictionary',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('No notes for this word yet.'), findsOneWidget);

    await tester.tap(find.widgetWithText(TextButton, 'Add note'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'Mnemonic');
    await tester.enterText(
      find.byType(TextField).at(1),
      'A **moving** picture = movie.',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Save note'));
    await tester.pumpAndSettle();

    expect(find.text('Mnemonic'), findsOneWidget);
    expect(find.text('Manual'), findsOneWidget);
    var rows = await database.select(database.wordNotes).get();
    expect(rows, hasLength(1));
    expect(rows.single.expression, '映画');
    expect(rows.single.body, contains('moving'));

    await tester.tap(find.byTooltip('Edit note'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(1), 'Edited body.');
    await tester.tap(find.widgetWithText(FilledButton, 'Save note'));
    await tester.pumpAndSettle();

    rows = await database.select(database.wordNotes).get();
    expect(rows.single.body, 'Edited body.');

    await tester.tap(find.byTooltip('Delete note'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete note'));
    await tester.pumpAndSettle();

    rows = await database.select(database.wordNotes).get();
    expect(rows, isEmpty);
    expect(find.text('No notes for this word yet.'), findsOneWidget);
  });

  testWidgets('saves AI origin metadata from the editor', (tester) async {
    tester.view.physicalSize = const Size(1200, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(database)],
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AndilloTheme.dark(),
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => showDialog<String>(
                  context: context,
                  builder: (_) => const WordNoteEditorDialog(
                    expression: '走る',
                    initialTitle: 'Examples · 走る',
                    initialBody: 'Run quickly.',
                    origin: WordNoteOrigin.ai,
                    aiAction: 'examples',
                    aiProfileId: 'profile-1',
                    aiContext: '走っている。',
                  ),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'Save note'));
    await tester.pumpAndSettle();

    final rows = await database.select(database.wordNotes).get();
    expect(rows, hasLength(1));
    expect(rows.single.origin, 'ai');
    expect(rows.single.aiAction, 'examples');
    expect(rows.single.aiProfileId, 'profile-1');
    expect(rows.single.aiContext, '走っている。');
    expect(rows.single.title, 'Examples · 走る');
  });

  testWidgets('shows an AI badge for AI-created notes', (tester) async {
    await WordNoteRepository(database).create(
      const WordNoteInput(
        expression: '走る',
        body: 'Run quickly.',
        origin: WordNoteOrigin.ai,
        aiAction: 'examples',
      ),
    );

    await tester.pumpWidget(wrap(const WordNotesSection(expression: '走る')));
    await tester.pumpAndSettle();

    expect(find.text('AI'), findsOneWidget);
    expect(find.textContaining('examples'), findsOneWidget);
  });
}
