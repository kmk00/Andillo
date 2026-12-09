import 'dart:convert';
import 'dart:io';

import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/theme/app_theme.dart';
import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/settings/settings_repository.dart';
import 'package:andillo/features/library/data/anilist_client.dart';
import 'package:andillo/features/settings/data/background_store.dart';
import 'package:andillo/features/settings/data/preferences_repository.dart';
import 'package:andillo/features/settings/domain/app_preferences.dart';
import 'package:andillo/features/settings/domain/background_playlist_item.dart';
import 'package:andillo/features/settings/presentation/settings_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

void main() {
  late AppDatabase database;
  late PreferencesRepository repository;

  setUp(() {
    database = AppDatabase.memory();
    repository = PreferencesRepository(SettingsRepository(database));
  });

  tearDown(() => database.close());

  Widget wrap({List<Override> overrides = const []}) {
    return ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        ...overrides,
      ],
      child: MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AndilloTheme.dark(),
        home: const SettingsScreen(),
      ),
    );
  }

  void useDesktop(WidgetTester tester) {
    tester.view.physicalSize = const Size(1400, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Future<AppPreferences> loadPrefs(WidgetTester tester) async {
    return (await tester.runAsync(repository.load))!;
  }

  testWidgets('appearance exposes the background editor and saves the source', (
    tester,
  ) async {
    useDesktop(tester);
    await tester.pumpWidget(wrap());
    await tester.pumpAndSettle();

    expect(find.text('App background'), findsOneWidget);
    expect(find.text('Banner collage'), findsWidgets);
    expect(find.byKey(SettingsScreen.backgroundPreviewKey), findsOneWidget);
    expect(find.byKey(SettingsScreen.backgroundSourceKey), findsOneWidget);

    await tester.tap(find.text('Image URL'));
    await tester.pumpAndSettle();
    expect((await loadPrefs(tester)).backgroundMode, BackgroundSourceMode.url);
    expect(find.byKey(SettingsScreen.backgroundUrlFieldKey), findsOneWidget);
    expect(find.byKey(SettingsScreen.backgroundDownloadKey), findsOneWidget);

    await tester.tap(find.text('From library'));
    await tester.pumpAndSettle();
    expect(
      (await loadPrefs(tester)).backgroundMode,
      BackgroundSourceMode.library,
    );
    expect(find.text('Your library is empty.'), findsOneWidget);

    await tester.tap(find.text('Local image'));
    await tester.pumpAndSettle();
    expect(
      (await loadPrefs(tester)).backgroundMode,
      BackgroundSourceMode.custom,
    );
    expect(find.byKey(SettingsScreen.backgroundChooseFileKey), findsOneWidget);
  });

  testWidgets('mirror toggle persists for single-image backgrounds', (
    tester,
  ) async {
    useDesktop(tester);
    await tester.pumpWidget(wrap());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Local image'));
    await tester.pumpAndSettle();

    final mirror = find.byKey(SettingsScreen.backgroundMirrorKey);
    await tester.ensureVisible(mirror);
    await tester.pumpAndSettle();
    expect(tester.widget<SwitchListTile>(mirror).value, isFalse);
    await tester.tap(mirror);
    await tester.pumpAndSettle();

    expect((await loadPrefs(tester)).backgroundMirror, isTrue);
  });

  testWidgets('playlist adds and removes the current background and rotates', (
    tester,
  ) async {
    useDesktop(tester);
    final temp = Directory.systemTemp.createTempSync('andillo-editor-');
    addTearDown(() => temp.deleteSync(recursive: true));
    final image = File(p.join(temp.path, 'wallpaper.png'))
      ..writeAsBytesSync(base64Decode(_pngBase64));
    await tester.runAsync(() => repository.setCustomBackground(image.path));

    await tester.pumpWidget(wrap());
    await tester.pumpAndSettle();

    final add = find.byKey(SettingsScreen.backgroundPlaylistAddKey);
    await tester.ensureVisible(add);
    await tester.pumpAndSettle();
    await tester.tap(add);
    await tester.pumpAndSettle();

    var prefs = await loadPrefs(tester);
    expect(prefs.backgroundPlaylist, hasLength(1));
    expect(prefs.backgroundPlaylist.single.path, image.path);
    expect(prefs.backgroundPlaylist.single.label, 'wallpaper.png');
    expect(
      prefs.backgroundPlaylist.single.source,
      BackgroundPlaylistSource.custom,
    );

    final remove = find.byKey(
      SettingsScreen.backgroundPlaylistRemoveKey(
        prefs.backgroundPlaylist.single.id,
      ),
    );
    await tester.ensureVisible(remove);
    await tester.pumpAndSettle();
    await tester.tap(remove);
    await tester.pumpAndSettle();
    expect((await loadPrefs(tester)).backgroundPlaylist, isEmpty);

    await tester.tap(add);
    await tester.pumpAndSettle();
    final rotate = find.byKey(SettingsScreen.backgroundPlaylistRotateKey);
    await tester.ensureVisible(rotate);
    await tester.pumpAndSettle();
    await tester.tap(rotate);
    await tester.pumpAndSettle();

    final interval = find.byKey(SettingsScreen.backgroundRotationIntervalKey);
    await tester.ensureVisible(interval);
    tester.widget<Slider>(interval).onChanged!(120);
    await tester.pumpAndSettle();

    prefs = await loadPrefs(tester);
    expect(prefs.backgroundPlaylistEnabled, isTrue);
    expect(prefs.backgroundRotationSeconds, 120);
    expect(find.text('Change every 2 min'), findsOneWidget);
  });

  testWidgets('AniList search sets a background and adds it to the playlist', (
    tester,
  ) async {
    useDesktop(tester);
    final temp = Directory.systemTemp.createTempSync('andillo-anilist-');
    addTearDown(() => temp.deleteSync(recursive: true));
    final searchClient = MockClient(
      (request) async => http.Response(
        File('test/fixtures/anilist/search.json').readAsStringSync(),
        200,
        headers: {'content-type': 'application/json'},
      ),
    );
    final imageClient = MockClient(
      (request) async => http.Response.bytes(
        base64Decode(_pngBase64),
        200,
        headers: {'content-type': 'image/png'},
      ),
    );
    final store = BackgroundStore(
      backgroundsDirectory: Directory(p.join(temp.path, 'backgrounds')),
      coversDirectory: Directory(p.join(temp.path, 'covers')),
      client: imageClient,
    );
    await tester.pumpWidget(
      wrap(
        overrides: [
          anilistClientProvider.overrideWithValue(
            AniListClient(searchClient, rateLimit: Duration.zero),
          ),
          backgroundStoreProvider.overrideWithValue(store),
        ],
      ),
    );
    await tester.pumpAndSettle();

    final query = find.byKey(SettingsScreen.backgroundAniListQueryKey);
    await tester.ensureVisible(query);
    await tester.pumpAndSettle();
    await tester.enterText(query, 'frieren');
    await tester.tap(find.byKey(SettingsScreen.backgroundAniListSearchKey));
    await tester.pumpAndSettle();

    expect(find.text("Frieren: Beyond Journey's End"), findsOneWidget);
    expect(find.text('2023 · TV · 28 ep'), findsOneWidget);

    final add = find.byKey(SettingsScreen.backgroundAniListAddKey(52991));
    await tester.ensureVisible(add);
    await tester.runAsync(() async {
      tester.widget<OutlinedButton>(add).onPressed!.call();
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    var prefs = await loadPrefs(tester);
    expect(prefs.backgroundPlaylist, hasLength(1));
    expect(
      prefs.backgroundPlaylist.single.source,
      BackgroundPlaylistSource.anilist,
    );
    expect(
      prefs.backgroundPlaylist.single.label,
      "Frieren: Beyond Journey's End",
    );
    expect(File(prefs.backgroundPlaylist.single.path).existsSync(), isTrue);

    final set = find.byKey(SettingsScreen.backgroundAniListSetKey(52991));
    await tester.ensureVisible(set);
    await tester.runAsync(() async {
      tester.widget<FilledButton>(set).onPressed!.call();
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    prefs = await loadPrefs(tester);
    expect(prefs.backgroundMode, BackgroundSourceMode.url);
    expect(prefs.backgroundPath, endsWith('background_anilist_52991.png'));
    expect(prefs.backgroundUrl, 'https://example.invalid/frieren-banner.jpg');
  });

  testWidgets('sliders persist and reset restores the defaults', (
    tester,
  ) async {
    useDesktop(tester);
    await tester.pumpWidget(wrap());
    await tester.pumpAndSettle();

    tester
        .widget<Slider>(find.byKey(SettingsScreen.backgroundZoomKey))
        .onChanged!(1.8);
    tester
        .widget<Slider>(find.byKey(SettingsScreen.backgroundOffsetXKey))
        .onChanged!(-0.4);
    tester
        .widget<Slider>(find.byKey(SettingsScreen.backgroundOffsetYKey))
        .onChanged!(0.3);
    tester
        .widget<Slider>(find.byKey(SettingsScreen.backgroundDimKey))
        .onChanged!(0.25);
    tester
        .widget<Slider>(find.byKey(SettingsScreen.backgroundBlurKey))
        .onChanged!(12.5);
    await tester.pumpAndSettle();

    var prefs = await loadPrefs(tester);
    expect(prefs.backgroundScale, 1.8);
    expect(prefs.backgroundOffsetX, -0.4);
    expect(prefs.backgroundOffsetY, 0.3);
    expect(prefs.backgroundDim, 0.25);
    expect(prefs.backgroundBlur, 12.5);

    await tester.tap(find.byKey(SettingsScreen.backgroundResetKey));
    await tester.pumpAndSettle();

    prefs = await loadPrefs(tester);
    expect(prefs.backgroundMode, BackgroundSourceMode.mirror);
    expect(prefs.backgroundScale, 1);
    expect(prefs.backgroundOffsetX, 0);
    expect(prefs.backgroundOffsetY, 0);
    expect(prefs.backgroundDim, 0.70);
    expect(prefs.backgroundBlur, 3.8);
  });
}

const _pngBase64 =
    'iVBORw0KGgoAAAANSUhEUgAAAAIAAAACAQMAAABIeJ9nAAAAIGNIUk0AAHomAACAhAAA'
    '+gAAAIDoAAB1MAAA6mAAADqYAAAXcJy6UTwAAAADUExURS+eYtgVm+cAAAAHdElNRQfq'
    'DAkGGjkoVj6uAAAAJXRFWHRkYXRlOmNyZWF0ZQAyMDI2LTEyLTA5VDA2OjI2OjU3KzAw'
    'OjAwyhUpqgAAACV0RVh0ZGF0ZTptb2RpZnkAMjAyNi0xMi0wOVQwNjoyNjo1NyswMDow'
    'MLtIkRYAAAAodEVYdGRhdGU6dGltZXN0YW1wADIwMjYtMTItMDlUMDY6MjY6NTcrMDA6'
    'MDDsXbDJAAAADElEQVQI12NgYGAAAAAEAAEnNCcKAAAAAElFTkSuQmCC';
