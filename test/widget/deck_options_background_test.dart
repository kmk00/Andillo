import 'dart:convert';
import 'dart:io';

import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/theme/app_theme.dart';
import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/settings/settings_repository.dart';
import 'package:andillo/features/mining/data/mining_repository.dart';
import 'package:andillo/features/review/presentation/deck_options_dialog.dart';
import 'package:andillo/features/settings/data/background_store.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

void main() {
  testWidgets('deck options choose and clear a background image', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final database = AppDatabase.memory();
    addTearDown(database.close);
    final repository = MiningRepository(database);
    late String deckId;
    await tester.runAsync(() async {
      deckId = await repository.createDeck('K-on');
    });

    final temp = Directory.systemTemp.createTempSync('andillo-deck-options-');
    addTearDown(() => temp.deleteSync(recursive: true));
    final image = File(p.join(temp.path, 'k-on.png'))
      ..writeAsBytesSync(base64Decode(_pngBase64));
    final store = BackgroundStore(
      backgroundsDirectory: Directory(p.join(temp.path, 'backgrounds')),
      coversDirectory: Directory(p.join(temp.path, 'covers')),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          backgroundStoreProvider.overrideWithValue(store),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AndilloTheme.dark(),
          home: Scaffold(
            body: DeckOptionsDialog(
              deckId: deckId,
              pickBackgroundFile: () async => XFile(image.path),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(DeckOptionsDialog.backgroundPreviewKey), findsOneWidget);
    expect(find.text('No background selected'), findsOneWidget);

    await tester.runAsync(() async {
      tester
          .widget<OutlinedButton>(
            find.byKey(DeckOptionsDialog.backgroundChooseKey),
          )
          .onPressed!
          .call();
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pumpAndSettle();

    final chosen = (await tester.runAsync(() => repository.getDeck(deckId)))!
        .backgroundPath;
    expect(chosen, endsWith('deck_$deckId.png'));
    expect(File(chosen!).existsSync(), isTrue);
    expect(find.text('No background selected'), findsNothing);

    await tester.runAsync(() async {
      tester
          .widget<TextButton>(find.byKey(DeckOptionsDialog.backgroundRemoveKey))
          .onPressed!
          .call();
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pumpAndSettle();

    expect(
      (await tester.runAsync(() => repository.getDeck(deckId)))!.backgroundPath,
      isNull,
    );
    expect(File(chosen).existsSync(), isFalse);
    expect(find.text('No background selected'), findsOneWidget);
  });

  testWidgets('deck options report an unsupported image format', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final database = AppDatabase.memory();
    addTearDown(database.close);
    final repository = MiningRepository(database);
    late String deckId;
    await tester.runAsync(() async {
      deckId = await repository.createDeck('K-on');
    });

    final temp = Directory.systemTemp.createTempSync('andillo-deck-options-');
    addTearDown(() => temp.deleteSync(recursive: true));
    final gif = File(p.join(temp.path, 'k-on.gif'))
      ..writeAsBytesSync(base64Decode(_pngBase64));
    final store = BackgroundStore(
      backgroundsDirectory: Directory(p.join(temp.path, 'backgrounds')),
      coversDirectory: Directory(p.join(temp.path, 'covers')),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          backgroundStoreProvider.overrideWithValue(store),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AndilloTheme.dark(),
          home: Scaffold(
            body: DeckOptionsDialog(
              deckId: deckId,
              pickBackgroundFile: () async => XFile(gif.path),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.runAsync(() async {
      tester
          .widget<OutlinedButton>(
            find.byKey(DeckOptionsDialog.backgroundChooseKey),
          )
          .onPressed!
          .call();
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pumpAndSettle();

    expect(
      find.text('Unsupported image format. Choose a JPG, PNG or WebP file.'),
      findsOneWidget,
    );
    expect(
      (await tester.runAsync(() => repository.getDeck(deckId)))!.backgroundPath,
      isNull,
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
