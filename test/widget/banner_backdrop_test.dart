import 'dart:convert';
import 'dart:io';

import 'package:andillo/app/theme/app_theme.dart';
import 'package:andillo/features/settings/data/preferences_repository.dart';
import 'package:andillo/features/settings/domain/app_preferences.dart';
import 'package:andillo/features/settings/domain/background_playlist_item.dart';
import 'package:andillo/shared/background/banner_backdrop.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('keeps the gradient fallback when no banners exist', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          bannerListProvider.overrideWith((ref) async => const <String>[]),
        ],
        child: MaterialApp(
          theme: AndilloTheme.dark(),
          home: const BannerBackdrop(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(BannerBackdrop.fallbackKey), findsOneWidget);
    expect(find.byType(AnimatedSwitcher), findsNothing);
  });

  testWidgets('loads the banner list once for multiple backdrops', (
    tester,
  ) async {
    var loads = 0;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          bannerListProvider.overrideWith((ref) async {
            loads += 1;
            return const [
              'assets/images/app_icon.png',
              'assets/images/croc_sticker.png',
            ];
          }),
        ],
        child: MaterialApp(
          theme: AndilloTheme.dark(),
          home: const Stack(
            fit: StackFit.expand,
            children: [BannerBackdrop(), BannerBackdrop()],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(loads, 1);
    expect(find.byKey(BannerBackdrop.backdropKey), findsNWidgets(2));
  });

  testWidgets('rotates the shared banner index over time', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          bannerListProvider.overrideWith(
            (ref) async => const [
              'assets/images/app_icon.png',
              'assets/images/croc_sticker.png',
            ],
          ),
        ],
        child: MaterialApp(
          theme: AndilloTheme.dark(),
          home: const BannerBackdrop(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    AnimatedSwitcher switcher() =>
        tester.widget<AnimatedSwitcher>(find.byType(AnimatedSwitcher));
    expect(switcher().child?.key, const ValueKey(0));

    await tester.pump(BannerRotation.rotationInterval);
    await tester.pump();

    expect(switcher().child?.key, const ValueKey(1));
  });

  testWidgets('reduced motion keeps the first banner', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appPreferencesProvider.overrideWith(
            (ref) async => const AppPreferences(reducedMotion: true),
          ),
          bannerListProvider.overrideWith(
            (ref) async => const [
              'assets/images/app_icon.png',
              'assets/images/croc_sticker.png',
            ],
          ),
        ],
        child: MaterialApp(
          theme: AndilloTheme.dark(),
          home: const BannerBackdrop(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    AnimatedSwitcher switcher() =>
        tester.widget<AnimatedSwitcher>(find.byType(AnimatedSwitcher));
    expect(switcher().child?.key, const ValueKey(0));

    await tester.pump(BannerRotation.rotationInterval);
    await tester.pump();

    expect(switcher().child?.key, const ValueKey(0));
  });

  testWidgets('renders a custom background image', (tester) async {
    final temp = Directory.systemTemp.createTempSync('andillo-backdrop-');
    addTearDown(() => temp.deleteSync(recursive: true));
    final image = File('${temp.path}/wallpaper.png')
      ..writeAsBytesSync(base64Decode(_pngBase64));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appPreferencesProvider.overrideWith(
            (ref) async => AppPreferences(
              backgroundMode: BackgroundSourceMode.custom,
              backgroundPath: image.path,
              backgroundBlur: 0,
            ),
          ),
          bannerListProvider.overrideWith((ref) async => const <String>[]),
        ],
        child: MaterialApp(
          theme: AndilloTheme.dark(),
          home: const BannerBackdrop(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(BannerBackdrop.imageKey), findsOneWidget);
    expect(find.byType(AnimatedSwitcher), findsNothing);
    expect(find.byKey(BannerBackdrop.fallbackKey), findsOneWidget);
  });

  testWidgets('mirrors a single image into alternating flipped rows', (
    tester,
  ) async {
    final temp = Directory.systemTemp.createTempSync('andillo-backdrop-');
    addTearDown(() => temp.deleteSync(recursive: true));
    final image = File('${temp.path}/wallpaper.png')
      ..writeAsBytesSync(base64Decode(_pngBase64));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appPreferencesProvider.overrideWith(
            (ref) async => AppPreferences(
              backgroundMode: BackgroundSourceMode.custom,
              backgroundPath: image.path,
              backgroundMirror: true,
              backgroundBlur: 0,
            ),
          ),
          bannerListProvider.overrideWith((ref) async => const <String>[]),
        ],
        child: MaterialApp(
          theme: AndilloTheme.dark(),
          home: const BannerBackdrop(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(BannerBackdrop.imageKey), findsNothing);
    expect(find.byKey(BannerBackdrop.mirrorRowKey(0)), findsOneWidget);
    expect(find.byKey(BannerBackdrop.mirrorRowKey(1)), findsOneWidget);
    expect(find.byKey(BannerBackdrop.mirrorRowKey(2)), findsOneWidget);

    final evenRow = tester.widget<Transform>(
      find.descendant(
        of: find.byKey(BannerBackdrop.mirrorRowKey(0)),
        matching: find.byType(Transform),
      ),
    );
    final oddRow = tester.widget<Transform>(
      find.descendant(
        of: find.byKey(BannerBackdrop.mirrorRowKey(1)),
        matching: find.byType(Transform),
      ),
    );
    expect(evenRow.transform.storage[5], 1);
    expect(oddRow.transform.storage[5], -1);
  });

  testWidgets('renders a single unmirrored row by default', (tester) async {
    final temp = Directory.systemTemp.createTempSync('andillo-backdrop-');
    addTearDown(() => temp.deleteSync(recursive: true));
    final image = File('${temp.path}/wallpaper.png')
      ..writeAsBytesSync(base64Decode(_pngBase64));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appPreferencesProvider.overrideWith(
            (ref) async => AppPreferences(
              backgroundMode: BackgroundSourceMode.custom,
              backgroundPath: image.path,
              backgroundBlur: 0,
            ),
          ),
          bannerListProvider.overrideWith((ref) async => const <String>[]),
        ],
        child: MaterialApp(
          theme: AndilloTheme.dark(),
          home: const BannerBackdrop(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(BannerBackdrop.imageKey), findsOneWidget);
    expect(find.byKey(BannerBackdrop.mirrorRowKey(0)), findsNothing);
  });

  testWidgets('uses and rotates playlist items instead of the single image', (
    tester,
  ) async {
    final temp = Directory.systemTemp.createTempSync('andillo-backdrop-');
    addTearDown(() => temp.deleteSync(recursive: true));
    final first = File('${temp.path}/first.png')
      ..writeAsBytesSync(base64Decode(_pngBase64));
    final second = File('${temp.path}/second.png')
      ..writeAsBytesSync(base64Decode(_pngBase64));
    final single = File('${temp.path}/single.png')
      ..writeAsBytesSync(base64Decode(_pngBase64));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appPreferencesProvider.overrideWith(
            (ref) async => AppPreferences(
              backgroundMode: BackgroundSourceMode.custom,
              backgroundPath: single.path,
              backgroundPlaylist: [
                BackgroundPlaylistItem(
                  id: 'first',
                  path: first.path,
                  label: 'First',
                ),
                BackgroundPlaylistItem(
                  id: 'second',
                  path: second.path,
                  label: 'Second',
                ),
              ],
              backgroundPlaylistEnabled: true,
              backgroundRotationSeconds: 10,
              backgroundBlur: 0,
            ),
          ),
          bannerListProvider.overrideWith((ref) async => const <String>[]),
        ],
        child: MaterialApp(
          theme: AndilloTheme.dark(),
          home: const BannerBackdrop(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    String shownPath() {
      final image = tester.widget<Image>(find.byKey(BannerBackdrop.imageKey));
      return (image.image as FileImage).file.path;
    }

    expect(shownPath(), first.path);
    await tester.pump(const Duration(seconds: 10));
    expect(shownPath(), second.path);
    await tester.pump(const Duration(seconds: 10));
    expect(shownPath(), first.path);
  });

  testWidgets('falls back to the gradient when the image is missing', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appPreferencesProvider.overrideWith(
            (ref) async => const AppPreferences(
              backgroundMode: BackgroundSourceMode.custom,
              backgroundPath: '/does/not/exist/background.png',
            ),
          ),
          bannerListProvider.overrideWith((ref) async => const <String>[]),
        ],
        child: MaterialApp(
          theme: AndilloTheme.dark(),
          home: const BannerBackdrop(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(BannerBackdrop.imageKey), findsNothing);
    expect(find.byKey(BannerBackdrop.fallbackKey), findsOneWidget);
  });

  testWidgets('deck background overrides the global image and playlist', (
    tester,
  ) async {
    final temp = Directory.systemTemp.createTempSync('andillo-deck-backdrop-');
    addTearDown(() => temp.deleteSync(recursive: true));
    final global = File('${temp.path}/global.png')
      ..writeAsBytesSync(base64Decode(_pngBase64));
    final deck = File('${temp.path}/deck.png')
      ..writeAsBytesSync(base64Decode(_pngBase64));
    final playlist = File('${temp.path}/playlist.png')
      ..writeAsBytesSync(base64Decode(_pngBase64));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appPreferencesProvider.overrideWith(
            (ref) async => AppPreferences(
              backgroundMode: BackgroundSourceMode.custom,
              backgroundPath: global.path,
              backgroundPlaylist: [
                BackgroundPlaylistItem(
                  id: 'playlist',
                  path: playlist.path,
                  label: 'Playlist',
                ),
              ],
              backgroundPlaylistEnabled: true,
              backgroundBlur: 0,
            ),
          ),
          activeDeckBackgroundProvider.overrideWith(
            () => _FixedDeckBackground(deck.path),
          ),
          bannerListProvider.overrideWith((ref) async => const <String>[]),
        ],
        child: MaterialApp(
          theme: AndilloTheme.dark(),
          home: const BannerBackdrop(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final image = tester.widget<Image>(find.byKey(BannerBackdrop.imageKey));
    expect((image.image as FileImage).file.path, deck.path);
    expect(find.byKey(BannerBackdrop.mirrorRowKey(0)), findsNothing);
  });

  testWidgets('deck background can use the mirrored row effect', (
    tester,
  ) async {
    final temp = Directory.systemTemp.createTempSync('andillo-deck-backdrop-');
    addTearDown(() => temp.deleteSync(recursive: true));
    final deck = File('${temp.path}/deck.png')
      ..writeAsBytesSync(base64Decode(_pngBase64));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appPreferencesProvider.overrideWith(
            (ref) async => const AppPreferences(
              backgroundMode: BackgroundSourceMode.custom,
              backgroundMirror: true,
              backgroundBlur: 0,
            ),
          ),
          activeDeckBackgroundProvider.overrideWith(
            () => _FixedDeckBackground(deck.path),
          ),
          bannerListProvider.overrideWith((ref) async => const <String>[]),
        ],
        child: MaterialApp(
          theme: AndilloTheme.dark(),
          home: const BannerBackdrop(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(BannerBackdrop.imageKey), findsNothing);
    expect(find.byKey(BannerBackdrop.mirrorRowKey(0)), findsOneWidget);
    expect(find.byKey(BannerBackdrop.mirrorRowKey(1)), findsOneWidget);
  });

  testWidgets('missing deck background falls back to the global image', (
    tester,
  ) async {
    final temp = Directory.systemTemp.createTempSync('andillo-deck-backdrop-');
    addTearDown(() => temp.deleteSync(recursive: true));
    final global = File('${temp.path}/global.png')
      ..writeAsBytesSync(base64Decode(_pngBase64));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appPreferencesProvider.overrideWith(
            (ref) async => AppPreferences(
              backgroundMode: BackgroundSourceMode.custom,
              backgroundPath: global.path,
              backgroundBlur: 0,
            ),
          ),
          activeDeckBackgroundProvider.overrideWith(
            () => _FixedDeckBackground('${temp.path}/missing.png'),
          ),
          bannerListProvider.overrideWith((ref) async => const <String>[]),
        ],
        child: MaterialApp(
          theme: AndilloTheme.dark(),
          home: const BannerBackdrop(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final image = tester.widget<Image>(find.byKey(BannerBackdrop.imageKey));
    expect((image.image as FileImage).file.path, global.path);
  });
}

class _FixedDeckBackground extends ActiveDeckBackground {
  _FixedDeckBackground(this.value);

  final String? value;

  @override
  String? build() => value;
}

const _pngBase64 =
    'iVBORw0KGgoAAAANSUhEUgAAAAIAAAACAQMAAABIeJ9nAAAAIGNIUk0AAHomAACAhAAA'
    '+gAAAIDoAAB1MAAA6mAAADqYAAAXcJy6UTwAAAADUExURS+eYtgVm+cAAAAHdElNRQfq'
    'DAkGGjkoVj6uAAAAJXRFWHRkYXRlOmNyZWF0ZQAyMDI2LTEyLTA5VDA2OjI2OjU3KzAw'
    'OjAwyhUpqgAAACV0RVh0ZGF0ZTptb2RpZnkAMjAyNi0xMi0wOVQwNjoyNjo1NyswMDow'
    'MLtIkRYAAAAodEVYdGRhdGU6dGltZXN0YW1wADIwMjYtMTItMDlUMDY6MjY6NTcrMDA6'
    'MDDsXbDJAAAADElEQVQI12NgYGAAAAAEAAEnNCcKAAAAAElFTkSuQmCC';
