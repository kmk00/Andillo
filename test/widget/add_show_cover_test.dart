import 'dart:convert';
import 'dart:io';

import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/theme/app_theme.dart';
import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/settings/settings_repository.dart';
import 'package:andillo/features/library/data/anilist_client.dart';
import 'package:andillo/features/library/data/library_repository.dart';
import 'package:andillo/features/library/domain/library_models.dart';
import 'package:andillo/features/library/presentation/add_show_dialog.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late AppDatabase database;
  late Directory temp;
  late Directory covers;

  setUp(() {
    database = AppDatabase.memory();
    temp = Directory.systemTemp.createTempSync('andillo-cover-test-');
    covers = Directory('${temp.path}/covers')..createSync(recursive: true);
  });

  tearDown(() async {
    await database.close();
    if (temp.existsSync()) {
      temp.deleteSync(recursive: true);
    }
  });

  Widget wrap(Widget home) {
    return ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        coverCacheProvider.overrideWithValue(CoverCache(covers)),
      ],
      child: MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AndilloTheme.dark(),
        home: home,
      ),
    );
  }

  File writeImage(String name, List<int> bytes) {
    final file = File('${temp.path}/$name');
    return file..writeAsBytesSync(bytes);
  }

  Future<void> pumpFrames(WidgetTester tester, [int count = 10]) async {
    for (var i = 0; i < count; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Future<void> openManualTab(
    WidgetTester tester,
    CoverFilePicker picker,
  ) async {
    await tester.pumpWidget(wrap(_DialogLauncher(picker: picker)));
    await tester.tap(find.text('Open'));
    await pumpFrames(tester);
    await tester.tap(find.text('Manual'));
    await pumpFrames(tester);
  }

  Future<void> chooseCover(WidgetTester tester) async {
    await tester.runAsync(() async {
      await tester.tap(find.text('Choose image'));
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await pumpFrames(tester);
  }

  Future<void> tapAdd(WidgetTester tester) async {
    await tester.runAsync(() async {
      await tester.tap(find.widgetWithText(FilledButton, 'Add'));
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await pumpFrames(tester);
  }

  Future<List<Show>> shows() {
    return LibraryRepository(database).getShows();
  }

  testWidgets('manual show saves a selected cover and previews it', (
    tester,
  ) async {
    final source = writeImage('cover.png', base64Decode(_pngBase64));
    await openManualTab(tester, () async => XFile(source.path));

    await chooseCover(tester);

    expect(find.byKey(AddShowDialog.coverPreviewKey), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(AddShowDialog.coverPreviewKey),
        matching: find.byType(Image),
      ),
      findsOneWidget,
    );

    await tester.enterText(find.byType(TextField).first, 'K-ON!');
    await tapAdd(tester);

    final saved = (await tester.runAsync(shows))!;
    expect(saved, hasLength(1));
    final coverPath = saved.single.coverPath;
    expect(coverPath, isNotNull);
    expect(coverPath, startsWith(covers.path));
    expect(File(coverPath!).existsSync(), isTrue);
    expect(File(coverPath).readAsBytesSync(), source.readAsBytesSync());
  });

  testWidgets('clearing the selected cover keeps the placeholder', (
    tester,
  ) async {
    final source = writeImage('cover.png', base64Decode(_pngBase64));
    await openManualTab(tester, () async => XFile(source.path));

    await chooseCover(tester);
    expect(
      find.descendant(
        of: find.byKey(AddShowDialog.coverPreviewKey),
        matching: find.byType(Image),
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Clear cover'));
    await pumpFrames(tester);
    expect(
      find.descendant(
        of: find.byKey(AddShowDialog.coverPreviewKey),
        matching: find.byType(Image),
      ),
      findsNothing,
    );

    await tester.enterText(find.byType(TextField).first, 'K-ON!');
    await tapAdd(tester);

    final saved = (await tester.runAsync(shows))!;
    expect(saved, hasLength(1));
    expect(saved.single.coverPath, isNull);
    expect(covers.listSync(), isEmpty);
  });

  testWidgets('unsupported cover extension shows a clear error', (
    tester,
  ) async {
    final source = writeImage('cover.gif', base64Decode(_pngBase64));
    await openManualTab(tester, () async => XFile(source.path));

    await chooseCover(tester);

    expect(
      find.text('Unsupported image format. Choose a JPG, PNG or WebP file.'),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(AddShowDialog.coverPreviewKey),
        matching: find.byType(Image),
      ),
      findsNothing,
    );
  });

  testWidgets('corrupt cover file shows a clear error', (tester) async {
    final source = writeImage('broken.png', const [1, 2, 3, 4, 5]);
    await openManualTab(tester, () async => XFile(source.path));

    await chooseCover(tester);

    expect(
      find.text('This image could not be read. Choose a different file.'),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(AddShowDialog.coverPreviewKey),
        matching: find.byType(Image),
      ),
      findsNothing,
    );
  });
}

class _DialogLauncher extends StatefulWidget {
  const _DialogLauncher({required this.picker});

  final CoverFilePicker picker;

  @override
  State<_DialogLauncher> createState() => _DialogLauncherState();
}

class _DialogLauncherState extends State<_DialogLauncher> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: FilledButton(
          onPressed: () async {
            await showDialog<Show>(
              context: context,
              builder: (context) => AddShowDialog(coverPicker: widget.picker),
            );
          },
          child: const Text('Open'),
        ),
      ),
    );
  }
}

const _pngBase64 =
    'iVBORw0KGgoAAAANSUhEUgAAAAIAAAACAQMAAABIeJ9nAAAAIGNIUk0AAHomAACAhAAA'
    '+gAAAIDoAAB1MAAA6mAAADqYAAAXcJy6UTwAAAADUExURS+eYtgVm+cAAAAHdElNRQfq'
    'DAkGGjkoVj6uAAAAJXRFWHRkYXRlOmNyZWF0ZQAyMDI2LTEyLTA5VDA2OjI2OjU3KzAw'
    'OjAwyhUpqgAAACV0RVh0ZGF0ZTptb2RpZnkAMjAyNi0xMi0wOVQwNjoyNjo1NyswMDow'
    'MLtIkRYAAAAodEVYdGRhdGU6dGltZXN0YW1wADIwMjYtMTItMDlUMDY6MjY6NTcrMDA6'
    'MDDsXbDJAAAADElEQVQI12NgYGAAAAAEAAEnNCcKAAAAAElFTkSuQmCC';
