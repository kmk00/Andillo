import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';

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

  testWidgets('immerse opens the library route', (tester) async {
    await pumpAndilloApp(tester);

    await tester.tap(find.text('Immerse'));
    await tester.pumpAndSettle();

    expect(find.text('Library'), findsOneWidget);
  });
}
