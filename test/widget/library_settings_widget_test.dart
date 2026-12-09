import 'dart:io';

import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/theme/app_theme.dart';
import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/media/media_repository.dart';
import 'package:andillo/core/media/media_store.dart';
import 'package:andillo/core/settings/settings_repository.dart';
import 'package:andillo/features/library/data/library_repository.dart';
import 'package:andillo/features/library/domain/library_models.dart';
import 'package:andillo/features/library/presentation/library_screen.dart';
import 'package:andillo/features/library/presentation/show_detail_screen.dart';
import 'package:andillo/features/settings/presentation/settings_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late AppDatabase database;
  late Directory mediaRoot;

  setUp(() {
    database = AppDatabase.memory();
    mediaRoot = Directory.systemTemp.createTempSync('andillo-ui-media-');
  });

  tearDown(() async {
    await database.close();
    if (mediaRoot.existsSync()) {
      mediaRoot.deleteSync(recursive: true);
    }
  });

  Widget wrap(Widget child) {
    return ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        mediaStoreProvider.overrideWithValue(MediaStore(mediaRoot)),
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

  Widget wrapRouter(GoRouter router) {
    return ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        mediaStoreProvider.overrideWithValue(MediaStore(mediaRoot)),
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

  void useDesktop(WidgetTester tester) {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Future<String> seedShow() async {
    final repository = LibraryRepository(database);
    final now = DateTime.now();
    final show = Show(
      id: 'show-1',
      title: 'Frieren',
      seasonYear: 2023,
      genres: const ['Fantasy'],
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
    return show.id;
  }

  testWidgets('library grid shows imported shows', (tester) async {
    useDesktop(tester);
    await tester.runAsync(seedShow);
    await tester.pumpWidget(wrap(const LibraryScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Frieren'), findsOneWidget);
    expect(find.textContaining('0/1'), findsOneWidget);
  });

  testWidgets('library tile text is inset from the card border', (
    tester,
  ) async {
    useDesktop(tester);
    await tester.runAsync(seedShow);
    await tester.pumpWidget(wrap(const LibraryScreen()));
    await tester.pumpAndSettle();

    final padding = tester.widget<Padding>(
      find.byKey(LibraryScreen.tileTextKey),
    );
    final insets = padding.padding as EdgeInsets;
    expect(insets.left, greaterThanOrEqualTo(8));
    expect(insets.right, greaterThanOrEqualTo(8));
    expect(insets.bottom, greaterThanOrEqualTo(8));

    final title = tester.widget<Text>(find.text('Frieren'));
    expect(title.maxLines, 2);
    expect(title.overflow, TextOverflow.ellipsis);
  });

  testWidgets('deleting a show refreshes the library on return', (
    tester,
  ) async {
    useDesktop(tester);
    await tester.runAsync(seedShow);
    final router = GoRouter(
      initialLocation: '/library',
      routes: [
        GoRoute(
          path: '/library',
          builder: (context, state) => const LibraryScreen(),
        ),
        GoRoute(
          path: '/library/:showId',
          builder: (context, state) =>
              ShowDetailScreen(showId: state.pathParameters['showId']!),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(wrapRouter(router));
    await tester.pumpAndSettle();
    expect(find.text('Frieren'), findsOneWidget);

    await tester.tap(find.text('Frieren'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Delete show'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Your library is empty'), findsOneWidget);
    expect(find.text('Frieren'), findsNothing);
  });

  testWidgets('show detail lists episodes and missing state', (tester) async {
    useDesktop(tester);
    final showId = (await tester.runAsync(seedShow))!;
    await tester.pumpWidget(wrap(ShowDetailScreen(showId: showId)));
    await tester.pumpAndSettle();

    expect(find.text('The Journey Begins'), findsOneWidget);
    expect(find.text('Missing video'), findsWidgets);
    expect(find.text('No subs'), findsOneWidget);
  });

  testWidgets('settings sections render and data tools open', (tester) async {
    useDesktop(tester);
    await tester.pumpWidget(wrap(const SettingsScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Appearance'), findsWidgets);
    expect(find.text('Data'), findsWidgets);

    await tester.tap(find.text('Data').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('Media usage'), findsOneWidget);
    expect(find.text('Collect media garbage'), findsOneWidget);
    expect(find.text('Check database integrity'), findsOneWidget);
    expect(find.text('Export diagnostic bundle'), findsOneWidget);
    expect(find.text('Create backup'), findsOneWidget);

    await tester.tap(find.text('Check database integrity'));
    await tester.pumpAndSettle();
    expect(find.text('Database integrity check passed'), findsOneWidget);
  });

  testWidgets('settings exposes the optional ASR configuration', (
    tester,
  ) async {
    useDesktop(tester);
    await tester.pumpWidget(wrap(const SettingsScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Subtitles').last);
    await tester.pumpAndSettle();
    expect(find.text('Local speech recognition'), findsOneWidget);
    expect(find.text('Whisper executable'), findsOneWidget);
    expect(find.text('Whisper model file'), findsOneWidget);
    expect(find.text('Check installation'), findsOneWidget);
  });
}
