import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/theme/app_theme.dart';
import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/dictionary/deinflector.dart';
import 'package:andillo/core/dictionary/dictionary_repository.dart';
import 'package:andillo/core/dictionary/dictionary_service.dart';
import 'package:andillo/core/dictionary/yomitan_importer.dart';
import 'package:andillo/core/settings/settings_repository.dart';
import 'package:andillo/features/dictionary/presentation/dictionary_hover_text.dart';
import 'package:andillo/features/dictionary/presentation/dictionary_popup.dart';
import 'package:andillo/features/dictionary/presentation/dictionary_screen.dart';
import 'package:andillo/features/quiz/presentation/quiz_japanese_text.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fixtures.dart';

void main() {
  late AppDatabase database;
  late DictionaryRepository repository;

  setUp(() async {
    database = AppDatabase.memory();
    repository = DictionaryRepository(database);
  });

  tearDown(() async {
    await database.close();
  });

  Future<DictionaryService> importAndLoad() async {
    await YomitanImporter(database).importZip(File(miniDictionaryFixture));
    final deinflector = Deinflector.fromJson(
      jsonDecode(File('assets/dictionary/deinflect.json').readAsStringSync())
          as Map<String, dynamic>,
    );
    final service = DictionaryService(repository, deinflector);
    await service.refresh();
    return service;
  }

  Widget wrap(Widget child, {DictionaryService? service}) {
    return ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        if (service != null)
          dictionaryServiceProvider.overrideWith((ref) async => service),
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

  void useDesktopSurface(WidgetTester tester) {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets('dictionary screen shows an empty state', (tester) async {
    useDesktopSurface(tester);
    await tester.pumpWidget(wrap(const DictionaryScreen()));
    await tester.pumpAndSettle();

    expect(find.text('No dictionaries installed'), findsOneWidget);
    expect(find.text('Import Yomitan ZIP'), findsOneWidget);
  });

  testWidgets('dictionary screen lists imported sources', (tester) async {
    useDesktopSurface(tester);
    await tester.runAsync(importAndLoad);

    await tester.pumpWidget(wrap(const DictionaryScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Mini Test Dictionary'), findsOneWidget);
    expect(find.text('10 terms'), findsOneWidget);
    expect(find.text('10 kanji'), findsOneWidget);
    expect(find.text('Enabled'), findsOneWidget);
  });

  testWidgets('popup renders definitions, frequency, pitch and kanji', (
    tester,
  ) async {
    useDesktopSurface(tester);
    final service = (await tester.runAsync(importAndLoad))!;
    final line = (await tester.runAsync(() => service.annotate('映画')))!;
    final match = line.tokens.first.match!;
    var addToDeckTapped = false;

    await tester.pumpWidget(
      wrap(
        Scaffold(
          body: Center(
            child: DictionaryPopup(
              match: match,
              service: service,
              onClose: () {},
              onAddToDeck: () => addToDeckTapped = true,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('映画'), findsOneWidget);
    expect(find.text('えいが'), findsNWidgets(2));
    expect(find.text('Mini Test Dictionary'), findsOneWidget);
    expect(find.text('LHH'), findsOneWidget);
    expect(find.text('Kanji'), findsOneWidget);
    expect(find.text('映'), findsOneWidget);

    final addButton = find.widgetWithText(TextButton, 'Add to deck');
    expect(addButton, findsOneWidget);
    await tester.tap(addButton);
    await tester.pump();
    expect(addToDeckTapped, isTrue);
  });

  testWidgets(
    'Shift + right-click runs the current AI action without a popup',
    (tester) async {
      useDesktopSurface(tester);
      final service = (await tester.runAsync(importAndLoad))!;
      String? tappedExpression;

      await tester.pumpWidget(
        wrap(
          Scaffold(
            body: Center(
              child: DictionaryHoverText(
                text: '映画',
                onShiftSecondaryTap: (match) =>
                    tappedExpression = match.matchedForm,
              ),
            ),
          ),
          service: service,
        ),
      );
      await tester.pumpAndSettle();

      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.tap(find.text('映画'), buttons: kSecondaryMouseButton);
      await tester.pumpAndSettle();
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);

      expect(tappedExpression, '映画');
      expect(find.byType(DictionaryPopup), findsNothing);
    },
  );

  testWidgets('right-click without Shift does not run the AI action', (
    tester,
  ) async {
    useDesktopSurface(tester);
    final service = (await tester.runAsync(importAndLoad))!;
    var tapped = false;

    await tester.pumpWidget(
      wrap(
        Scaffold(
          body: Center(
            child: DictionaryHoverText(
              text: '映画',
              onShiftSecondaryTap: (_) => tapped = true,
            ),
          ),
        ),
        service: service,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('映画'), buttons: kSecondaryMouseButton);
    await tester.pumpAndSettle();

    expect(tapped, isFalse);
  });

  testWidgets('hovering a token opens the dictionary popup', (tester) async {
    useDesktopSurface(tester);
    final service = (await tester.runAsync(importAndLoad))!;

    await tester.pumpWidget(
      wrap(
        const Scaffold(
          body: Center(
            child: DictionaryHoverText(
              text: '映画',
              style: TextStyle(fontSize: 28),
            ),
          ),
        ),
        service: service,
      ),
    );
    await tester.pumpAndSettle();

    final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await gesture.addPointer(location: Offset.zero);
    addTearDown(gesture.removePointer);

    await gesture.moveTo(tester.getCenter(find.text('映画')));
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pumpAndSettle();

    expect(find.text('Mini Test Dictionary'), findsWidgets);
    expect(find.text('Kanji'), findsOneWidget);
  });

  testWidgets('tapEnabled false lets button taps through while hover works', (
    tester,
  ) async {
    useDesktopSurface(tester);
    final service = (await tester.runAsync(importAndLoad))!;
    var pressed = false;

    await tester.pumpWidget(
      wrap(
        Scaffold(
          body: Center(
            child: FilledButton(
              onPressed: () => pressed = true,
              child: const DictionaryHoverText(
                text: '映画',
                style: TextStyle(fontSize: 28),
                tapEnabled: false,
              ),
            ),
          ),
        ),
        service: service,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('映画'));
    await tester.pumpAndSettle();
    expect(pressed, isTrue);
    expect(find.byType(DictionaryPopup), findsNothing);

    final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await gesture.addPointer(location: Offset.zero);
    addTearDown(gesture.removePointer);
    await gesture.moveTo(tester.getCenter(find.text('映画')));
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pumpAndSettle();
    expect(find.byType(DictionaryPopup), findsOneWidget);
  });

  testWidgets('hovering a token opens the popup for that token', (
    tester,
  ) async {
    useDesktopSurface(tester);
    final service = (await tester.runAsync(importAndLoad))!;

    await tester.pumpWidget(
      wrap(
        const Scaffold(
          body: Center(
            child: DictionaryHoverText(
              text: '映画と猫',
              style: TextStyle(fontSize: 28),
            ),
          ),
        ),
        service: service,
      ),
    );
    await tester.pumpAndSettle();

    final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await gesture.addPointer(location: Offset.zero);
    addTearDown(gesture.removePointer);

    await gesture.moveTo(tester.getCenter(find.text('猫')));
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pumpAndSettle();

    final popup = find.byType(DictionaryPopup);
    expect(popup, findsOneWidget);
    expect(find.descendant(of: popup, matching: find.text('猫')), findsWidgets);
    expect(find.descendant(of: popup, matching: find.text('ねこ')), findsWidgets);
    expect(
      find.descendant(of: popup, matching: find.text('えいが')),
      findsNothing,
    );
  });

  testWidgets('changing the line resets stale token contexts', (tester) async {
    useDesktopSurface(tester);
    final service = (await tester.runAsync(importAndLoad))!;
    final gate = GlobalKey();

    await tester.pumpWidget(
      wrap(
        Scaffold(
          body: Center(
            child: DictionaryHoverText(
              key: gate,
              text: '映画',
              style: const TextStyle(fontSize: 28),
            ),
          ),
        ),
        service: service,
      ),
    );
    await tester.pumpAndSettle();

    final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await gesture.addPointer(location: Offset.zero);
    addTearDown(gesture.removePointer);
    await gesture.moveTo(tester.getCenter(find.text('映画')));
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pumpAndSettle();
    expect(find.byType(DictionaryPopup), findsOneWidget);
    expect(find.text('えいが'), findsWidgets);

    await gesture.moveTo(const Offset(10, 10));
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pumpAndSettle();

    await tester.pumpWidget(
      wrap(
        Scaffold(
          body: Center(
            child: DictionaryHoverText(
              key: gate,
              text: '猫',
              style: const TextStyle(fontSize: 28),
            ),
          ),
        ),
        service: service,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(DictionaryPopup), findsNothing);

    await gesture.moveTo(tester.getCenter(find.text('猫')));
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pumpAndSettle();

    final popup = find.byType(DictionaryPopup);
    expect(popup, findsOneWidget);
    expect(find.descendant(of: popup, matching: find.text('ねこ')), findsWidgets);
    expect(
      find.descendant(of: popup, matching: find.text('えいが')),
      findsNothing,
    );
  });

  testWidgets('reports when the lookup popup actually opens', (tester) async {
    useDesktopSurface(tester);
    final service = (await tester.runAsync(importAndLoad))!;
    var opened = 0;

    await tester.pumpWidget(
      wrap(
        Scaffold(
          body: Center(
            child: DictionaryHoverText(
              text: '映画',
              style: const TextStyle(fontSize: 28),
              onPopupOpened: () => opened++,
            ),
          ),
        ),
        service: service,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('映画'));
    await tester.pumpAndSettle();

    expect(opened, 1);
    expect(find.text('Mini Test Dictionary'), findsWidgets);
  });

  testWidgets('does not report popup opens when lookup is gated', (
    tester,
  ) async {
    useDesktopSurface(tester);
    final service = (await tester.runAsync(importAndLoad))!;
    var opened = 0;

    await tester.pumpWidget(
      wrap(
        Scaffold(
          body: Center(
            child: DictionaryHoverText(
              text: '映画',
              style: const TextStyle(fontSize: 28),
              hoverEnabled: false,
              onPopupOpened: () => opened++,
            ),
          ),
        ),
        service: service,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('映画'));
    await tester.pumpAndSettle();

    expect(opened, 0);
    expect(find.text('Mini Test Dictionary'), findsNothing);
  });

  testWidgets('tapping a token respects hoverEnabled gating', (tester) async {
    useDesktopSurface(tester);
    final service = (await tester.runAsync(importAndLoad))!;

    await tester.pumpWidget(
      wrap(
        const Scaffold(
          body: Center(
            child: DictionaryHoverText(
              text: '映画',
              style: TextStyle(fontSize: 28),
              hoverEnabled: false,
            ),
          ),
        ),
        service: service,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('映画'));
    await tester.pumpAndSettle();

    expect(find.text('Mini Test Dictionary'), findsNothing);
  });

  testWidgets('paused Shift+hover gating opens the popup', (tester) async {
    useDesktopSurface(tester);
    final service = (await tester.runAsync(importAndLoad))!;

    await tester.pumpWidget(
      wrap(
        const Scaffold(
          body: Center(
            child: DictionaryHoverText(
              text: '映画',
              style: TextStyle(fontSize: 28),
              requireShift: true,
            ),
          ),
        ),
        service: service,
      ),
    );
    await tester.pumpAndSettle();

    final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await gesture.addPointer(location: Offset.zero);
    addTearDown(gesture.removePointer);
    final center = tester.getCenter(find.text('映画'));

    await gesture.moveTo(center);
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('Mini Test Dictionary'), findsNothing);

    await gesture.moveTo(const Offset(10, 10));
    await simulateKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    addTearDown(() => simulateKeyUpEvent(LogicalKeyboardKey.shiftLeft));
    await gesture.moveTo(center);
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pumpAndSettle();
    expect(find.text('Mini Test Dictionary'), findsWidgets);
  });

  testWidgets('pressing Shift after hovering opens the popup', (tester) async {
    useDesktopSurface(tester);
    final service = (await tester.runAsync(importAndLoad))!;

    await tester.pumpWidget(
      wrap(
        const Scaffold(
          body: Center(
            child: DictionaryHoverText(
              text: '映画',
              style: TextStyle(fontSize: 28),
              requireShift: true,
            ),
          ),
        ),
        service: service,
      ),
    );
    await tester.pumpAndSettle();

    final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await gesture.addPointer(location: Offset.zero);
    addTearDown(gesture.removePointer);
    final center = tester.getCenter(find.text('映画'));

    await gesture.moveTo(center);
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('Mini Test Dictionary'), findsNothing);

    await simulateKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    addTearDown(() => simulateKeyUpEvent(LogicalKeyboardKey.shiftLeft));
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pumpAndSettle();
    expect(find.text('Mini Test Dictionary'), findsWidgets);
  });

  testWidgets('Shift hover highlights the targeted subtitle token', (
    tester,
  ) async {
    useDesktopSurface(tester);
    final service = (await tester.runAsync(importAndLoad))!;

    await tester.pumpWidget(
      wrap(
        const Scaffold(
          body: Center(
            child: DictionaryHoverText(
              text: '映画',
              style: TextStyle(fontSize: 28),
              requireShift: true,
            ),
          ),
        ),
        service: service,
      ),
    );
    await tester.pumpAndSettle();

    final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await gesture.addPointer(location: Offset.zero);
    addTearDown(gesture.removePointer);
    final center = tester.getCenter(find.text('映画'));

    await gesture.moveTo(center);
    await tester.pump(const Duration(milliseconds: 250));
    expect(
      find.byKey(const ValueKey('dictionary-token-highlight-0')),
      findsNothing,
    );

    await simulateKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    addTearDown(() => simulateKeyUpEvent(LogicalKeyboardKey.shiftLeft));
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('dictionary-token-highlight-0')),
      findsOneWidget,
    );
  });

  testWidgets(
    'quiz Japanese text keeps plain colors and needs Shift for hover lookup',
    (tester) async {
      useDesktopSurface(tester);
      final service = (await tester.runAsync(importAndLoad))!;
      final before = (await tester.runAsync(() => service.annotate('映画')))!;
      await tester.runAsync(
        () => service.markKnown(before.tokens.first.match!),
      );
      const textColor = Color(0xFFF3FFF4);

      await tester.pumpWidget(
        wrap(
          const Scaffold(
            body: Center(
              child: QuizJapaneseText(
                '映画',
                style: TextStyle(fontSize: 28, color: textColor),
              ),
            ),
          ),
          service: service,
        ),
      );
      await tester.pumpAndSettle();

      final token = tester.widget<Text>(find.text('映画'));
      expect(token.style?.color, textColor);
      expect(token.style?.decoration, isNot(TextDecoration.underline));

      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await gesture.addPointer(location: Offset.zero);
      addTearDown(gesture.removePointer);
      await gesture.moveTo(tester.getCenter(find.text('映画')));
      await tester.pump(const Duration(milliseconds: 250));
      await tester.pumpAndSettle();
      expect(find.byType(DictionaryPopup), findsNothing);

      await simulateKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      addTearDown(() => simulateKeyUpEvent(LogicalKeyboardKey.shiftLeft));
      await tester.pump(const Duration(milliseconds: 250));
      await tester.pumpAndSettle();
      expect(find.byType(DictionaryPopup), findsOneWidget);
    },
  );

  testWidgets('known words are reflected after marking from annotator', (
    tester,
  ) async {
    useDesktopSurface(tester);
    final service = (await tester.runAsync(importAndLoad))!;
    final before = (await tester.runAsync(() => service.annotate('映画')))!;
    await tester.runAsync(() => service.markKnown(before.tokens.first.match!));
    final after = (await tester.runAsync(() => service.annotate('映画')))!;

    expect(after.tokens.first.isKnown, isTrue);
  });
}
