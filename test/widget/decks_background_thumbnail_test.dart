import 'dart:convert';
import 'dart:io';

import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/theme/app_theme.dart';
import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/settings/settings_repository.dart';
import 'package:andillo/features/mining/data/mining_repository.dart';
import 'package:andillo/features/mining/presentation/decks_screen.dart';
import 'package:andillo/shared/background/banner_backdrop.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

void main() {
  testWidgets('deck row renders its background thumbnail', (tester) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final database = AppDatabase.memory();
    addTearDown(database.close);
    final repository = MiningRepository(database);
    final temp = Directory.systemTemp.createTempSync('andillo-deck-row-');
    addTearDown(() => temp.deleteSync(recursive: true));
    final image = File(p.join(temp.path, 'k-on.png'))
      ..writeAsBytesSync(base64Decode(_pngBase64));

    late String deckId;
    await tester.runAsync(() async {
      deckId = await repository.createDeck('K-on');
      await repository.setDeckBackground(deckId, image.path);
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          bannerListProvider.overrideWith((ref) async => const <String>[]),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AndilloTheme.dark(),
          home: const DecksScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final thumbnail = find.byKey(DecksScreen.deckThumbnailKey(deckId));
    expect(thumbnail, findsOneWidget);
    final rendered = find.descendant(
      of: thumbnail,
      matching: find.byType(Image),
    );
    expect(rendered, findsOneWidget);
    expect(
      (tester.widget<Image>(rendered).image as FileImage).file.path,
      image.path,
    );
  });

  testWidgets('deck row falls back to an icon when the file is missing', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final database = AppDatabase.memory();
    addTearDown(database.close);
    final repository = MiningRepository(database);

    late String deckId;
    await tester.runAsync(() async {
      deckId = await repository.createDeck('K-on');
      await repository.setDeckBackground(
        deckId,
        '/does/not/exist/deck-background.png',
      );
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          bannerListProvider.overrideWith((ref) async => const <String>[]),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AndilloTheme.dark(),
          home: const DecksScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final thumbnail = find.byKey(DecksScreen.deckThumbnailKey(deckId));
    expect(thumbnail, findsOneWidget);
    expect(
      find.descendant(of: thumbnail, matching: find.byType(Image)),
      findsNothing,
    );
    expect(
      find.descendant(
        of: thumbnail,
        matching: find.byIcon(Icons.folder_outlined),
      ),
      findsOneWidget,
    );
  });
}

const _pngBase64 =
    'iVBORw0KGgoAAAANSUhEUgAAAAIAAAACAQMAAABIeJ9nAAAAIGNIUk0AAHomAACAhAAA'
    '+gAAAIDoAAB1MAAA6mAAADqYAAAXcJy6UTwAAAADUExURS+eYtgVm+cAAAAHdElNRQfq'
    'DAkGGjkoVj6uAAAAJXRFWHRkYXRlOmNyZWF0ZQAyMDI2LTEyLTA5VDA2OjI2OjU3KzAw'
    'OjAwyhUpqgAAACV0RVh0ZGF0ZTptb2RpZnkAMjAyNi0xMi0wOVQwNjoyNjo1NyswMDow'
    'MLtIkRYAAAAodEVYdGRhdGU6dGltZXN0YW1wADIwMjYtMTItMDlUMDY6MjY6NTcrMDA6'
    'MDDsXbDJAAAADElEQVQI12NgYGAAAAAEAAEnNCcKAAAAAElFTkSuQmCC';
