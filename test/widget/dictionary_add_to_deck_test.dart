import 'dart:convert';
import 'dart:io';

import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/theme/app_theme.dart';
import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/dictionary/deinflector.dart';
import 'package:andillo/core/dictionary/dictionary_repository.dart';
import 'package:andillo/core/dictionary/dictionary_service.dart';
import 'package:andillo/core/dictionary/yomitan_importer.dart';
import 'package:andillo/core/settings/settings_repository.dart';
import 'package:andillo/features/dictionary/presentation/dictionary_popup.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fixtures.dart';

void main() {
  testWidgets('Add to deck action in the dictionary popup is clickable', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final database = AppDatabase.memory();
    addTearDown(database.close);
    late DictionaryService service;
    await tester.runAsync(() async {
      await ensureFixtures();
      await YomitanImporter(database).importZip(File(miniDictionaryFixture));
      service = DictionaryService(
        DictionaryRepository(database),
        Deinflector.fromJson(
          jsonDecode(
            File('assets/dictionary/deinflect.json').readAsStringSync(),
          ) as Map<String, dynamic>,
        ),
      );
      await service.refresh();
    });
    final line = (await tester.runAsync(() => service.annotate('映画')))!;
    var tapped = false;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(database)],
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AndilloTheme.dark(),
          home: Scaffold(
            body: Center(
              child: DictionaryPopup(
                match: line.tokens.first.match!,
                service: service,
                onClose: () {},
                onAddToDeck: () => tapped = true,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final button = find.widgetWithText(TextButton, 'Add to deck');
    expect(button, findsOneWidget);
    await tester.tap(button);
    await tester.pump();
    expect(tapped, isTrue);
  });
}
