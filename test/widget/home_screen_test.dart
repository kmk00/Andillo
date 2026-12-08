import 'package:andillo/app/app.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows the Andillo scaffold', (tester) async {
    await tester.pumpWidget(const AndilloApp());

    expect(find.text('Andillo'), findsOneWidget);
    expect(find.text('Immersion. Mining. SRS.'), findsOneWidget);
  });
}
