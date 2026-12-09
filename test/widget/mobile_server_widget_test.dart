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
import 'package:andillo/features/mobile/data/linux_firewall_service.dart';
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

  testWidgets('warns when UFW may block the phone port', (tester) async {
    _useTallView(tester);
    await tester.runAsync(() => _seedDeck(database));
    final firewall = _FakeFirewallService(
      status: _firewallStatus(enabled: true, rulesInspected: true),
    );

    await tester.pumpWidget(_wrap(database, store, firewall: firewall));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Firewall may be blocking port 8642. The phone cannot connect until '
        'the port is allowed.',
      ),
      findsOneWidget,
    );
    expect(find.text('Allow port in firewall'), findsOneWidget);
    expect(find.text('sudo ufw allow 8642/tcp'), findsOneWidget);
  });

  testWidgets('allows the port from the firewall panel', (tester) async {
    _useTallView(tester);
    await tester.runAsync(() => _seedDeck(database));
    final firewall = _FakeFirewallService(
      status: _firewallStatus(enabled: true, rulesInspected: true),
    );

    await tester.pumpWidget(_wrap(database, store, firewall: firewall));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Allow port in firewall'));
    await tester.pumpAndSettle();

    expect(firewall.allowCalls, [8642]);
    expect(find.text('Port 8642 allowed'), findsOneWidget);
    expect(find.textContaining('may be blocking port 8642'), findsNothing);
    expect(
      find.text('UFW is enabled and port 8642 is already allowed.'),
      findsOneWidget,
    );
  });

  testWidgets('shows a readable error when the firewall change fails', (
    tester,
  ) async {
    _useTallView(tester);
    await tester.runAsync(() => _seedDeck(database));
    final firewall = _FakeFirewallService(
      status: _firewallStatus(enabled: true, rulesInspected: true),
      result: const FirewallAllowResult(
        success: false,
        failure: FirewallAllowFailure.authorizationCancelled,
      ),
    );

    await tester.pumpWidget(_wrap(database, store, firewall: firewall));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Allow port in firewall'));
    await tester.pumpAndSettle();

    expect(firewall.allowCalls, [8642]);
    expect(
      find.text(
        'The firewall change was cancelled. If no password prompt appeared, '
        'Cinnamon may not have a polkit agent running — try the password '
        'dialog or terminal button below.',
      ),
      findsOneWidget,
    );
    expect(find.textContaining('may be blocking port 8642'), findsOneWidget);
  });

  testWidgets('offers askpass and terminal fallbacks after pkexec fails', (
    tester,
  ) async {
    _useTallView(tester);
    await tester.runAsync(() => _seedDeck(database));
    final firewall = _FakeFirewallService(
      status: _firewallStatus(
        enabled: true,
        rulesInspected: true,
        terminalAvailable: true,
        askpassTool: '/usr/bin/zenity',
      ),
      result: const FirewallAllowResult(
        success: false,
        failure: FirewallAllowFailure.noAuthenticationAgent,
      ),
    );

    await tester.pumpWidget(_wrap(database, store, firewall: firewall));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Allow port in firewall'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('No polkit authentication agent was found'),
      findsOneWidget,
    );
    expect(find.text('Use password dialog'), findsOneWidget);
    expect(find.text('Open terminal to allow port'), findsOneWidget);

    await tester.tap(find.text('Open terminal to allow port'));
    await tester.pumpAndSettle();

    expect(firewall.terminalCalls, [8642]);
    expect(
      find.text(
        'Terminal opened. Enter your password there to allow the port.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('allows the port through the askpass fallback', (tester) async {
    _useTallView(tester);
    await tester.runAsync(() => _seedDeck(database));
    final firewall = _FakeFirewallService(
      status: _firewallStatus(
        enabled: true,
        rulesInspected: true,
        askpassTool: '/usr/bin/zenity',
      ),
    );

    await tester.pumpWidget(_wrap(database, store, firewall: firewall));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Use password dialog'));
    await tester.pumpAndSettle();

    expect(firewall.askpassCalls, [8642]);
    expect(find.text('Port 8642 allowed'), findsOneWidget);
    expect(find.textContaining('may be blocking port 8642'), findsNothing);
  });

  testWidgets('shows only the manual command when no fallback exists', (
    tester,
  ) async {
    _useTallView(tester);
    await tester.runAsync(() => _seedDeck(database));
    final firewall = _FakeFirewallService(
      status: _firewallStatus(enabled: true, rulesInspected: true),
      result: const FirewallAllowResult(
        success: false,
        failure: FirewallAllowFailure.authorizationCancelled,
      ),
    );

    await tester.pumpWidget(_wrap(database, store, firewall: firewall));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Allow port in firewall'));
    await tester.pumpAndSettle();

    expect(find.text('Use password dialog'), findsNothing);
    expect(find.text('Open terminal to allow port'), findsNothing);
    expect(find.text('sudo ufw allow 8642/tcp'), findsOneWidget);
  });
}

void _useTallView(WidgetTester tester) {
  tester.view.physicalSize = const Size(1200, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> _seedDeck(AppDatabase database) async {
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
}

FirewallStatus _firewallStatus({
  required bool enabled,
  required bool rulesInspected,
  bool portRuleDetected = false,
  bool terminalAvailable = false,
  String? askpassTool,
}) {
  return FirewallStatus(
    port: 8642,
    platformSupported: true,
    ufwInstalled: true,
    pkexecInstalled: true,
    ufwEnabled: enabled,
    rulesInspected: rulesInspected,
    portRuleDetected: portRuleDetected,
    terminalAvailable: terminalAvailable,
    terminalExecutable: terminalAvailable
        ? '/usr/bin/x-terminal-emulator'
        : null,
    askpassTool: askpassTool,
  );
}

class _FakeFirewallService extends LinuxFirewallService {
  _FakeFirewallService({
    required this.status,
    this.result = const FirewallAllowResult(success: true, exitCode: 0),
  });

  final FirewallStatus status;
  final FirewallAllowResult result;
  final List<int> allowCalls = [];
  final List<int> askpassCalls = [];
  final List<int> terminalCalls = [];

  @override
  Future<FirewallStatus> check(int port) async {
    return FirewallStatus(
      port: port,
      platformSupported: status.platformSupported,
      ufwInstalled: status.ufwInstalled,
      pkexecInstalled: status.pkexecInstalled,
      ufwEnabled: status.ufwEnabled,
      rulesInspected: status.rulesInspected,
      portRuleDetected: status.portRuleDetected,
      terminalAvailable: status.terminalAvailable,
      terminalExecutable: status.terminalExecutable,
      askpassTool: status.askpassTool,
    );
  }

  @override
  Future<FirewallAllowResult> allowPort(int port) async {
    allowCalls.add(port);
    return result;
  }

  @override
  Future<FirewallAllowResult> allowPortWithAskpass(int port) async {
    askpassCalls.add(port);
    return const FirewallAllowResult(success: true, exitCode: 0);
  }

  @override
  Future<FirewallTerminalResult> openTerminal(int port) async {
    terminalCalls.add(port);
    return const FirewallTerminalResult(launched: true);
  }
}

Widget _wrap(
  AppDatabase database,
  MediaStore store, {
  LinuxFirewallService? firewall,
}) {
  return ProviderScope(
    overrides: [
      appDatabaseProvider.overrideWithValue(database),
      mediaStoreProvider.overrideWithValue(store),
      mobileCardServerFactoryProvider.overrideWithValue(_testFactory),
      linuxFirewallServiceProvider.overrideWithValue(
        firewall ??
            _FakeFirewallService(
              status: _firewallStatus(enabled: false, rulesInspected: true),
            ),
      ),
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
