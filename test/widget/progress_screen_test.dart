import 'package:andillo/features/gamification/data/gamification_award_service.dart';
import 'package:andillo/features/gamification/data/gamification_repository.dart';
import 'package:andillo/features/gamification/domain/gamification_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/pump_app.dart';

void main() {
  testWidgets('progress screen shows achievements, wallet, gallery and shop', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final database = await pumpAndilloApp(tester);
    final repository = GamificationRepository(database);
    await GamificationAwardService(
      repository,
      database,
    ).recordDailyGoal('2026-05-10', now: DateTime(2026, 5, 10, 12));
    await repository.appendCoin(
      amount: 200,
      reason: CoinReason.bonus,
      refId: 'widget:seed',
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Progress'));
    await tester.pumpAndSettle();

    expect(find.text('Your progress'), findsOneWidget);
    expect(find.text('220 coins'), findsOneWidget);
    expect(find.text('Achievements'), findsWidgets);
    expect(find.text('First steps'), findsWidgets);
    expect(find.text('Locked'), findsWidgets);

    await tester.tap(find.text('Wallet'));
    await tester.pumpAndSettle();
    expect(find.text('Recent coins'), findsOneWidget);
    expect(find.text('Daily goal'), findsOneWidget);

    await tester.tap(find.text('Mascot gallery'));
    await tester.pumpAndSettle();
    expect(find.text('Croc mascot'), findsOneWidget);
    expect(find.text('Equipped'), findsOneWidget);
    expect(find.text('Unlock in the shop for 40 coins'), findsOneWidget);

    await tester.tap(find.text('Shop'));
    await tester.pumpAndSettle();
    expect(find.text('Buy for 40 coins'), findsOneWidget);

    await tester.tap(find.text('Buy for 40 coins'));
    await tester.pumpAndSettle();
    expect(find.text('Buy this item?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Buy'));
    await tester.pumpAndSettle();
    expect(find.text('180 coins'), findsOneWidget);
    final buddy = (await repository.listShopItems()).firstWhere(
      (item) => item.definition.key == ShopItemKeys.crocBuddy,
    );
    expect(buddy.owned, isTrue);
  });
}
