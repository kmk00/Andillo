import 'dart:convert';
import 'dart:io';

import 'package:andillo/app/theme/app_theme.dart';
import 'package:andillo/features/settings/data/preferences_repository.dart';
import 'package:andillo/features/settings/domain/app_preferences.dart';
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
}

const _pngBase64 =
    'iVBORw0KGgoAAAANSUhEUgAAAAIAAAACAQMAAABIeJ9nAAAAIGNIUk0AAHomAACAhAAA'
    '+gAAAIDoAAB1MAAA6mAAADqYAAAXcJy6UTwAAAADUExURS+eYtgVm+cAAAAHdElNRQfq'
    'DAkGGjkoVj6uAAAAJXRFWHRkYXRlOmNyZWF0ZQAyMDI2LTEyLTA5VDA2OjI2OjU3KzAw'
    'OjAwyhUpqgAAACV0RVh0ZGF0ZTptb2RpZnkAMjAyNi0xMi0wOVQwNjoyNjo1NyswMDow'
    'MLtIkRYAAAAodEVYdGRhdGU6dGltZXN0YW1wADIwMjYtMTItMDlUMDY6MjY6NTcrMDA6'
    'MDDsXbDJAAAADElEQVQI12NgYGAAAAAEAAEnNCcKAAAAAElFTkSuQmCC';
