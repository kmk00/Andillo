import 'dart:io';

import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/theme/app_theme.dart';
import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/media/media_repository.dart';
import 'package:andillo/core/media/media_store.dart';
import 'package:andillo/core/settings/settings_repository.dart';
import 'package:andillo/features/mining/data/mining_repository.dart';
import 'package:andillo/features/mining/domain/mining_models.dart';
import 'package:andillo/features/mobile/data/lan_interfaces.dart';
import 'package:andillo/features/mobile/data/mobile_card_server.dart';
import 'package:andillo/features/mobile/data/mobile_card_server_controller.dart';
import 'package:andillo/features/mobile/presentation/mobile_server_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late AppDatabase database;
  late Directory mediaRoot;
  late MediaStore store;

  setUp(() async {
    database = AppDatabase.memory();
    mediaRoot = await Directory.systemTemp.createTemp('andillo-phone-widget-');
    store = MediaStore(mediaRoot);
  });

  tearDown(() async {
    await database.close();
    if (mediaRoot.existsSync()) {
      await mediaRoot.delete(recursive: true);
    }
  });

  testWidgets('starts and stops the phone server from the screen', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final mining = MiningRepository(database);
      final deckId = await mining.ensureDefaultDeck();
      await mining.createNote(
        NoteInput(
          deckId: deckId,
          draft: const MiningDraft(
            expression: '映画',
            reading: 'えいが',
            sentence: '映画を見ました。',
          ),
        ),
      );
    });

    await tester.pumpWidget(_wrap(database, store));
    await tester.pumpAndSettle();

    expect(find.text('Phone access'), findsWidgets);
    expect(find.text('Start phone server'), findsOneWidget);
    expect(find.text('Network interface'), findsOneWidget);
    expect(find.text('Phone cannot open the link?'), findsOneWidget);
    expect(
      find.textContaining('Allow TCP port 8642 in the computer firewall.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Start phone server'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Server running on port'), findsOneWidget);
    expect(
      find.textContaining('http://192.168.1.42:', findRichText: true),
      findsNWidgets(2),
    );
    expect(find.text('Wi-Fi · 192.168.1.42'), findsOneWidget);
    expect(find.text('Recommended'), findsOneWidget);
    expect(find.text('Server diagnostics'), findsOneWidget);
    expect(find.text('Requests received: 0'), findsOneWidget);

    await tester.tap(find.text('Stop server'));
    await tester.pumpAndSettle();

    expect(find.text('Start phone server'), findsOneWidget);
    expect(find.text('Server stopped'), findsOneWidget);
  });

  testWidgets('handles an empty deck list without starting', (tester) async {
    await tester.pumpWidget(_wrap(database, store));
    await tester.pumpAndSettle();

    expect(
      find.text('Create or import a deck before starting phone access.'),
      findsOneWidget,
    );
    expect(find.text('Start phone server'), findsNothing);
  });
}

Widget _wrap(AppDatabase database, MediaStore store) {
  return ProviderScope(
    overrides: [
      appDatabaseProvider.overrideWithValue(database),
      mediaStoreProvider.overrideWithValue(store),
      mobileCardServerFactoryProvider.overrideWithValue(_testFactory),
      lanInterfaceDiscoveryProvider.overrideWithValue(
        () async => const [
          LanAddress(
            interfaceName: 'wlp2s0',
            address: '192.168.1.42',
            kind: LanInterfaceKind.wifi,
            isRecommended: true,
          ),
        ],
      ),
    ],
    child: MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: AndilloTheme.dark(),
      home: const MobileServerScreen(),
    ),
  );
}

MobileCardServer _testFactory({
  required CardHtmlBuilder html,
  required int port,
  InternetAddress? bindAddress,
  String? token,
  Future<List<LanAddress>> Function()? lanInterfaces,
}) {
  return MobileCardServer(
    html: html,
    port: 0,
    bindAddress: InternetAddress.loopbackIPv4,
    token: token ?? 'widget-token',
    lanInterfaces:
        lanInterfaces ??
        () async => const [
          LanAddress(
            interfaceName: 'wlp2s0',
            address: '192.168.1.42',
            kind: LanInterfaceKind.wifi,
            isRecommended: true,
          ),
        ],
  );
}
