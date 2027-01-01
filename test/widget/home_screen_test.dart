import 'package:andillo/features/library/data/library_repository.dart';
import 'package:andillo/features/library/domain/library_models.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/pump_app.dart';

void main() {
  testWidgets('home shows the two entry points', (tester) async {
    await pumpAndilloApp(tester);

    expect(find.text('Immerse'), findsOneWidget);
    expect(find.text('Study'), findsOneWidget);
  });

  testWidgets('language toggle switches to Polish', (tester) async {
    await pumpAndilloApp(tester);

    await tester.tap(find.text('PL'));
    await tester.pumpAndSettle();

    expect(find.text('Oglądaj'), findsOneWidget);
    expect(find.text('Nauka'), findsOneWidget);
  });

  testWidgets('stored locale is applied on startup', (tester) async {
    await pumpAndilloApp(tester, initialLocale: const Locale('pl'));

    expect(find.text('Oglądaj'), findsOneWidget);
    expect(find.text('Nauka'), findsOneWidget);
  });

  testWidgets('home menu does not expose the debug hover spike link', (
    tester,
  ) async {
    await pumpAndilloApp(tester);

    expect(find.text('Hover spike'), findsNothing);
    expect(find.text('Test hovera'), findsNothing);
  });

  testWidgets('study opens decks and home returns to the menu', (tester) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpAndilloApp(tester);

    await tester.tap(find.text('Study'));
    await tester.pumpAndSettle();

    expect(find.text('Decks'), findsOneWidget);
    expect(find.text('Show answer'), findsNothing);

    await tester.tap(find.byIcon(Icons.home_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Immerse'), findsOneWidget);
  });

  testWidgets('immerse opens the library route', (tester) async {
    await pumpAndilloApp(tester);

    await tester.tap(find.text('Immerse'));
    await tester.pumpAndSettle();

    expect(find.text('Library'), findsOneWidget);
  });

  testWidgets('continue watching slides horizontally and removes entries', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 1100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final database = await pumpAndilloApp(
      tester,
      seedDatabase: (database) async {
        final repository = LibraryRepository(database);
        final now = DateTime(2027);
        for (var index = 1; index <= 6; index++) {
          await repository.upsertShow(
            Show(
              id: 'show-$index',
              title: 'Show $index',
              createdAt: now,
              updatedAt: now,
            ),
          );
          await repository.upsertEpisode(
            Episode(
              id: 'ep-$index',
              showId: 'show-$index',
              number: 1,
              videoPath: '/tmp/show-$index-ep1.mkv',
              addedAt: now,
              updatedAt: now,
            ),
          );
          await repository.updateProgress(
            episodeId: 'ep-$index',
            position: const Duration(minutes: 2),
            watched: const Duration(minutes: 2),
            finished: false,
          );
        }
      },
    );
    await tester.pumpAndSettle();

    expect(find.text('Continue watching'), findsOneWidget);
    final slider = find.byKey(const ValueKey('home-continue-slider'));
    expect(slider, findsOneWidget);
    final scrollable = tester.state<ScrollableState>(
      find.descendant(of: slider, matching: find.byType(Scrollable)),
    );
    expect(scrollable.position.pixels, 0);

    await tester.drag(slider, const Offset(-240, 0));
    await tester.pumpAndSettle();
    expect(scrollable.position.pixels, greaterThan(0));

    final removeButton = find.byKey(
      const ValueKey('home-continue-remove-ep-3'),
    );
    await tester.ensureVisible(removeButton);
    await tester.pumpAndSettle();
    await tester.tap(removeButton);
    await tester.pumpAndSettle();
    expect(find.text('Removed from continue watching'), findsOneWidget);
    expect(
      (await LibraryRepository(database).getEpisode('ep-3'))!.lastPosition,
      Duration.zero,
    );
    expect(find.text('Show 3'), findsNothing);
  });

  testWidgets(
    'home action cards are reachable and activatable with the keyboard',
    (tester) async {
      await pumpAndilloApp(tester);

      var focused = false;
      for (var attempt = 0; attempt < 20 && !focused; attempt++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        focused = _focusInsideLabel('Immerse');
      }
      expect(focused, isTrue, reason: 'Immerse card should be tab-reachable');

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.text('Library'), findsOneWidget);
    },
  );
}

bool _focusInsideLabel(String label) {
  final context = FocusManager.instance.primaryFocus?.context;
  if (context is! Element) {
    return false;
  }
  final inkWell = context.findAncestorWidgetOfExactType<InkWell>();
  if (inkWell == null) {
    return false;
  }
  return find
      .descendant(of: find.byWidget(inkWell), matching: find.text(label))
      .evaluate()
      .isNotEmpty;
}
