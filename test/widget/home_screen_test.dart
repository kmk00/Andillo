import 'package:andillo/app/app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('home shows the two entry points', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: AndilloApp()));
    await tester.pumpAndSettle();

    expect(find.text('Immerse'), findsOneWidget);
    expect(find.text('Study'), findsOneWidget);
  });

  testWidgets('language toggle switches to Polish', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: AndilloApp()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('PL'));
    await tester.pumpAndSettle();

    expect(find.text('Oglądaj'), findsOneWidget);
    expect(find.text('Nauka'), findsOneWidget);
  });

  testWidgets('immerse opens the library route', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: AndilloApp()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Immerse'));
    await tester.pumpAndSettle();

    expect(find.text('Library'), findsOneWidget);
  });
}
