import 'dart:io';

import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/theme/app_theme.dart';
import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/media/media_repository.dart';
import 'package:andillo/core/media/media_store.dart';
import 'package:andillo/core/settings/settings_repository.dart';
import 'package:andillo/features/dictionary/presentation/dictionary_screen.dart';
import 'package:andillo/features/library/data/library_repository.dart';
import 'package:andillo/features/library/domain/library_models.dart';
import 'package:andillo/features/library/presentation/library_screen.dart';
import 'package:andillo/features/library/presentation/show_detail_screen.dart';
import 'package:andillo/features/mining/data/mining_repository.dart';
import 'package:andillo/features/mining/domain/mining_models.dart';
import 'package:andillo/features/mining/presentation/decks_screen.dart';
import 'package:andillo/features/onboarding/presentation/onboarding_screen.dart';
import 'package:andillo/features/review/presentation/review_screen.dart';
import 'package:andillo/features/settings/domain/app_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/pump_app.dart';

/// Layout probes at the window sizes and text scales from issue #16.
///
/// These tests assert that no RenderFlex overflow is reported. They are not
/// pixel goldens so they stay stable across fonts/rendering backends; the
/// screenshot artefacts live under `.docs/agent-screenshots/a11y/`.
const _sizes = [
  Size(600, 800),
  Size(800, 600),
  Size(1280, 720),
  Size(1600, 900),
];
const _scales = [1.0, 1.5];

void _useSurface(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Widget _wrapScreen(
  AppDatabase database,
  Widget child, {
  double scale = 1,
  MediaStore? mediaStore,
}) {
  return ProviderScope(
    overrides: [
      appDatabaseProvider.overrideWithValue(database),
      if (mediaStore != null) mediaStoreProvider.overrideWithValue(mediaStore),
    ],
    child: MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: AndilloTheme.dark(),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(scale)),
        child: child!,
      ),
      home: child,
    ),
  );
}

Future<AppDatabase> _seed(AppDatabase database) async {
  final now = DateTime.now();
  final library = LibraryRepository(database);
  final show = Show(
    id: 'show-1',
    title: 'A very long anime title that might wrap unexpectedly',
    seasonYear: 2023,
    genres: const ['Fantasy', 'Adventure', 'Drama'],
    createdAt: now,
    updatedAt: now,
  );
  await library.upsertShow(show);
  await library.upsertEpisode(
    Episode(
      id: 'episode-1',
      showId: show.id,
      number: 1,
      title: 'A rather long episode title for layout testing',
      videoPath: '/tmp/andillo-does-not-exist.mkv',
      addedAt: now,
      updatedAt: now,
    ),
  );
  final mining = MiningRepository(database);
  final deckId = await mining.ensureDefaultDeck();
  await mining.createNote(
    NoteInput(
      deckId: deckId,
      draft: const MiningDraft(
        expression: '映画',
        reading: 'えいが',
        sentence: '昨日は友達と新しい映画を見ました。',
      ),
      tags: const ['source::frieren', 'grammar'],
    ),
  );
  return database;
}

void main() {
  for (final size in _sizes) {
    for (final scale in _scales) {
      final label = '${size.width.toInt()}x${size.height.toInt()} @$scale';

      testWidgets('home and settings have no overflow at $label', (
        tester,
      ) async {
        _useSurface(tester, size);
        await pumpAndilloApp(
          tester,
          preferences: AppPreferences(uiTextScale: scale),
        );
        expect(tester.takeException(), isNull);

        final settingsLink = find.text('Settings');
        await tester.ensureVisible(settingsLink);
        await tester.pumpAndSettle();
        await tester.tap(settingsLink);
        await tester.pumpAndSettle();
        expect(find.text('Appearance'), findsWidgets);
        expect(tester.takeException(), isNull);
      });

      testWidgets('library screen has no overflow at $label', (tester) async {
        _useSurface(tester, size);
        final database = AppDatabase.memory();
        addTearDown(database.close);
        await tester.runAsync(() => _seed(database));
        await tester.pumpWidget(
          _wrapScreen(database, const LibraryScreen(), scale: scale),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });

      testWidgets('show detail has no overflow at $label', (tester) async {
        _useSurface(tester, size);
        final database = AppDatabase.memory();
        addTearDown(database.close);
        await tester.runAsync(() => _seed(database));
        await tester.pumpWidget(
          _wrapScreen(
            database,
            const ShowDetailScreen(showId: 'show-1'),
            scale: scale,
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });

      testWidgets('decks screen has no overflow at $label', (tester) async {
        _useSurface(tester, size);
        final database = AppDatabase.memory();
        addTearDown(database.close);
        await tester.runAsync(() => _seed(database));
        await tester.pumpWidget(
          _wrapScreen(database, const DecksScreen(), scale: scale),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });

      testWidgets('review screen has no overflow at $label', (tester) async {
        _useSurface(tester, size);
        final database = AppDatabase.memory();
        addTearDown(database.close);
        final mediaRoot = Directory.systemTemp.createTempSync(
          'andillo-a11y-media-',
        );
        addTearDown(() {
          if (mediaRoot.existsSync()) {
            mediaRoot.deleteSync(recursive: true);
          }
        });
        await tester.runAsync(() => _seed(database));
        await tester.pumpWidget(
          _wrapScreen(
            database,
            const ReviewScreen(scope: 'all'),
            scale: scale,
            mediaStore: MediaStore(mediaRoot),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });

      testWidgets('dictionary screen has no overflow at $label', (
        tester,
      ) async {
        _useSurface(tester, size);
        final database = AppDatabase.memory();
        addTearDown(database.close);
        await tester.pumpWidget(
          _wrapScreen(database, const DictionaryScreen(), scale: scale),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });

      testWidgets('onboarding has no overflow at $label', (tester) async {
        _useSurface(tester, size);
        final database = AppDatabase.memory();
        addTearDown(database.close);
        await tester.pumpWidget(
          _wrapScreen(database, const OnboardingScreen(), scale: scale),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  }
}
