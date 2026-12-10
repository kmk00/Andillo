import 'dart:convert';
import 'dart:io';

import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/theme/app_theme.dart';
import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/dictionary/deinflector.dart';
import 'package:andillo/core/dictionary/dictionary_repository.dart';
import 'package:andillo/core/dictionary/dictionary_service.dart';
import 'package:andillo/core/media/clip_generator.dart';
import 'package:andillo/core/media/ffmpeg_locator.dart';
import 'package:andillo/core/media/ffmpeg_runner.dart';
import 'package:andillo/core/media/media_job_service.dart';
import 'package:andillo/core/media/media_probe.dart';
import 'package:andillo/core/media/media_repository.dart';
import 'package:andillo/core/media/media_store.dart';
import 'package:andillo/core/settings/settings_repository.dart';
import 'package:andillo/features/mining/application/composer_defaults.dart';
import 'package:andillo/features/mining/data/mining_repository.dart';
import 'package:andillo/features/mining/domain/mining_models.dart';
import 'package:andillo/features/mining/presentation/composer_screen.dart';
import 'package:andillo/features/mining/presentation/decks_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import '../helpers/fixtures.dart';

void main() {
  late AppDatabase database;
  late MiningRepository repository;
  late DictionaryService dictionary;

  setUp(() {
    database = AppDatabase.memory();
    repository = MiningRepository(database);
    dictionary = DictionaryService(
      DictionaryRepository(database),
      Deinflector.fromJson(
        jsonDecode(File('assets/dictionary/deinflect.json').readAsStringSync())
            as Map<String, dynamic>,
      ),
    );
  });

  tearDown(() async {
    await database.close();
  });

  Widget wrap(GoRouter router, {MediaJobService? mediaJobs}) {
    return ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        dictionaryServiceProvider.overrideWith((ref) async => dictionary),
        if (mediaJobs != null)
          mediaJobServiceProvider.overrideWithValue(mediaJobs),
      ],
      child: MaterialApp.router(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AndilloTheme.dark(),
        routerConfig: router,
      ),
    );
  }

  void useDesktopSurface(WidgetTester tester) {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets('composer saves a note and its default card', (tester) async {
    useDesktopSurface(tester);
    final deckId = await tester.runAsync(repository.ensureDefaultDeck);
    const draft = MiningDraft(
      expression: '映画',
      reading: 'えいが',
      sentence: '昨日は友達と新しい映画を見ました。',
      definitions: [
        MiningDefinition(
          source: 'Mini Test Dictionary',
          expression: '映画',
          reading: 'えいが',
          definitions: ['movie', 'film'],
        ),
      ],
    );
    final router = GoRouter(
      initialLocation: '/compose',
      routes: [
        GoRoute(
          path: '/compose',
          builder: (context, state) => const ComposerScreen(draft: draft),
        ),
        GoRoute(
          path: '/decks',
          builder: (context, state) => const DecksScreen(),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(wrap(router));
    await tester.pumpAndSettle();

    expect(find.text('New card'), findsOneWidget);
    expect(find.text('Mini Test Dictionary'), findsOneWidget);
    expect(find.textContaining('movie'), findsOneWidget);
    expect(find.textContaining('film'), findsOneWidget);
    expect(find.text('Sentence recognition'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Save card'));
    await tester.pumpAndSettle();

    final notes = await tester.runAsync(() => repository.getNotes());
    expect(notes, hasLength(1));
    expect(notes!.single.expression, '映画');
    expect(notes.single.cardTypes, ['sentence_recognition']);
    expect(notes.single.deckId, deckId);
    expect(find.text('Decks'), findsOneWidget);
  });

  testWidgets('dictionary drafts start with word recognition', (tester) async {
    useDesktopSurface(tester);
    await tester.runAsync(repository.ensureDefaultDeck);
    const draft = MiningDraft(
      expression: '映画',
      reading: 'えいが',
      sentence: '昨日は友達と新しい映画を見ました。',
      origin: MiningOrigin.dictionary,
    );
    final router = GoRouter(
      initialLocation: '/compose',
      routes: [
        GoRoute(
          path: '/compose',
          builder: (context, state) => const ComposerScreen(draft: draft),
        ),
        GoRoute(
          path: '/decks',
          builder: (context, state) => const DecksScreen(),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(wrap(router));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'Save card'));
    await tester.pumpAndSettle();

    final notes = await tester.runAsync(() => repository.getNotes());
    expect(notes, hasLength(1));
    expect(notes!.single.cardTypes, ['word_recognition']);
  });

  testWidgets('player composer remembers the last deck and tags', (
    tester,
  ) async {
    useDesktopSurface(tester);
    final root = (await tester.runAsync(repository.ensureDefaultDeck))!;
    final other = (await tester.runAsync(
      () => repository.createDeck('Other', parentId: root),
    ))!;
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        dictionaryServiceProvider.overrideWith((ref) async => dictionary),
      ],
    );
    addTearDown(container.dispose);
    const draft = MiningDraft(
      expression: '映画',
      reading: 'えいが',
      sentence: '昨日は友達と新しい映画を見ました。',
      sourceTitle: 'episode-01.mkv',
      sourceEpisodeLabel: 'Episode 1',
      origin: MiningOrigin.player,
    );
    final router = GoRouter(
      initialLocation: '/compose',
      routes: [
        GoRoute(
          path: '/compose',
          builder: (context, state) => const ComposerScreen(draft: draft),
        ),
        GoRoute(
          path: '/decks',
          builder: (context, state) => const DecksScreen(),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AndilloTheme.dark(),
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(DropdownButtonFormField<String>).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Anime › Other').last);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).last, 'session::tag');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();

    await tester.tap(find.widgetWithText(FilledButton, 'Save card'));
    await tester.pumpAndSettle();

    final remembered = container.read(composerDefaultsProvider);
    expect(remembered.deckId, other);
    expect(remembered.tags, contains('session::tag'));

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AndilloTheme.dark(),
          home: const ComposerScreen(draft: draft),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Reusing the last deck'), findsOneWidget);
    expect(find.text('session::tag'), findsWidgets);
    expect(find.text('Anime › Other'), findsOneWidget);

    await tester.tap(find.widgetWithText(TextButton, 'Clear'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Reusing the last deck'), findsNothing);
    expect(container.read(composerDefaultsProvider).isEmpty, isTrue);
  });

  testWidgets('bulk move updates decks and Undo restores the source deck', (
    tester,
  ) async {
    useDesktopSurface(tester);
    final root = (await tester.runAsync(repository.ensureDefaultDeck))!;
    final target = (await tester.runAsync(
      () => repository.createDeck('Target', parentId: root),
    ))!;
    for (final expression in ['映画', '猫']) {
      await tester.runAsync(
        () => repository.createNote(
          NoteInput(
            deckId: root,
            draft: MiningDraft(
              expression: expression,
              sentence: '$expression。',
            ),
          ),
        ),
      );
    }
    final router = GoRouter(
      initialLocation: '/decks',
      routes: [
        GoRoute(
          path: '/decks',
          builder: (context, state) => const DecksScreen(),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(wrap(router));
    await tester.pumpAndSettle();
    expect(find.byType(Checkbox), findsNWidgets(2));

    await tester.tap(find.byType(Checkbox).first);
    await tester.pump();
    await tester.tap(find.byType(Checkbox).last);
    await tester.pump();
    expect(find.text('Move to deck…'), findsOneWidget);

    await tester.tap(find.text('Move to deck…'));
    await tester.pumpAndSettle();
    final dialog = find.byType(AlertDialog);
    expect(
      find.descendant(of: dialog, matching: find.text('Current deck')),
      findsOneWidget,
    );
    await tester.tap(
      find.descendant(of: dialog, matching: find.text('Anime › Target')),
    );
    await tester.pumpAndSettle();

    var notes = (await tester.runAsync(() => repository.getNotes()))!;
    expect(notes, hasLength(2));
    expect(notes.every((note) => note.deckId == target), isTrue);
    expect(find.textContaining('Moved 2 notes to'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    notes = (await tester.runAsync(() => repository.getNotes()))!;
    expect(notes.every((note) => note.deckId == root), isTrue);
    expect(find.text('Move undone'), findsOneWidget);
  });

  testWidgets('decks screen lists notes and filters them', (tester) async {
    useDesktopSurface(tester);
    final deckId = (await tester.runAsync(repository.ensureDefaultDeck))!;
    await tester.runAsync(
      () => repository.createNote(
        NoteInput(
          deckId: deckId,
          draft: const MiningDraft(
            expression: '映画',
            reading: 'えいが',
            sentence: '昨日は友達と新しい映画を見ました。',
          ),
          tags: const ['source::frieren'],
        ),
      ),
    );
    final router = GoRouter(
      initialLocation: '/decks',
      routes: [
        GoRoute(
          path: '/decks',
          builder: (context, state) => const DecksScreen(),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(wrap(router));
    await tester.pumpAndSettle();

    expect(find.text('映画'), findsOneWidget);
    expect(find.text('source::frieren'), findsOneWidget);
    expect(find.textContaining('1 new'), findsWidgets);

    await tester.enterText(find.byType(TextField).first, '存在しない');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    expect(find.text('No cards in this deck yet.'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, '映画');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    expect(find.text('映画'), findsNWidgets(2));
  });

  testWidgets('deleting a note removes it from the deck list', (tester) async {
    useDesktopSurface(tester);
    final deckId = (await tester.runAsync(repository.ensureDefaultDeck))!;
    await tester.runAsync(
      () => repository.createNote(
        NoteInput(
          deckId: deckId,
          draft: const MiningDraft(expression: '映画', sentence: '映画を見ました。'),
        ),
      ),
    );
    final router = GoRouter(
      initialLocation: '/decks',
      routes: [
        GoRoute(
          path: '/decks',
          builder: (context, state) => const DecksScreen(),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(wrap(router));
    await tester.pumpAndSettle();
    expect(find.text('映画'), findsOneWidget);

    await tester.tap(find.byTooltip('Delete note'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(find.text('映画'), findsNothing);
    expect(find.text('No cards in this deck yet.'), findsOneWidget);
  });

  testWidgets('composer enqueues audio, image and video for a player draft', (
    tester,
  ) async {
    useDesktopSurface(tester);
    await tester.runAsync(ensureFixtures);
    final root = Directory.systemTemp.createTempSync('andillo-compose-');
    addTearDown(() async {
      if (root.existsSync()) {
        await root.delete(recursive: true);
      }
    });
    final deckId = (await tester.runAsync(repository.ensureDefaultDeck))!;
    final locator = FfmpegLocator();
    final mediaRepository = MediaRepository(database);
    final jobs = MediaJobService(
      database,
      mediaRepository,
      MediaStore(root),
      generator: ClipGenerator(
        runner: FfmpegRunner(locator),
        probe: MediaProbe(locator),
        workDirectory: root,
      ),
      autoStart: false,
    );
    final draft = MiningDraft(
      expression: '映画',
      reading: 'えいが',
      sentence: '昨日は友達と新しい映画を見ました。',
      sourcePath: p.absolute(mediaFixture),
      sourceTimestampMs: 1000,
      sentenceEndMs: 2500,
    );
    final router = GoRouter(
      initialLocation: '/compose',
      routes: [
        GoRoute(
          path: '/compose',
          builder: (context, state) => ComposerScreen(draft: draft),
        ),
        GoRoute(
          path: '/decks',
          builder: (context, state) => const DecksScreen(),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(wrap(router, mediaJobs: jobs));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Save card'));
    await tester.pumpAndSettle();

    final notes = (await tester.runAsync(() => repository.getNotes()))!;
    expect(notes, hasLength(1));
    expect(notes.single.deckId, deckId);
    await tester.runAsync(jobs.processQueue);

    final media = await tester.runAsync(
      () => mediaRepository.mediaForNote(notes.single.id),
    );
    expect(media, contains('sentence_audio'));
    expect(media, contains('image'));
    expect(media, contains('video'));
  });
}
