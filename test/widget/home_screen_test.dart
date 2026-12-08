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
}
