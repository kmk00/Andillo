import 'dart:io';

import 'package:andillo/features/mobile/data/linux_firewall_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('parseUfwEnabled', () {
    test('reads ENABLED=yes and ignores comments and spaces', () {
      expect(
        LinuxFirewallService.parseUfwEnabled('''
# /etc/ufw/ufw.conf
  ENABLED=yes
LOGLEVEL=low
'''),
        isTrue,
      );
    });

    test('reads ENABLED=no', () {
      expect(LinuxFirewallService.parseUfwEnabled('ENABLED=no\n'), isFalse);
    });

    test('returns null when the key is missing or the value is unknown', () {
      expect(LinuxFirewallService.parseUfwEnabled('# ENABLED=yes\n'), isNull);
      expect(LinuxFirewallService.parseUfwEnabled('ENABLED=maybe\n'), isNull);
      expect(LinuxFirewallService.parseUfwEnabled(''), isNull);
    });
  });

  group('hasAllowRule', () {
    test('detects the tuple comment UFW writes for an allowed port', () {
      expect(
        LinuxFirewallService.hasAllowRule(
          '### tuple ### allow tcp 8642 0.0.0.0/0 any 0.0.0.0/0 in\n',
          8642,
        ),
        isTrue,
      );
    });

    test('detects a generated iptables ACCEPT rule', () {
      expect(
        LinuxFirewallService.hasAllowRule(
          '-A ufw-user-input -p tcp -m tcp --dport 8642 -j ACCEPT\n',
          8642,
        ),
        isTrue,
      );
    });

    test('ignores other ports, deny rules and UDP-only rules', () {
      const rules = '''
-A ufw-user-input -p tcp -m tcp --dport 9000 -j ACCEPT
-A ufw-user-input -p tcp -m tcp --dport 8642 -j DROP
-A ufw-user-input -p udp -m udp --dport 8642 -j ACCEPT
''';
      expect(LinuxFirewallService.hasAllowRule(rules, 8642), isFalse);
    });

    test('handles comma and range port specifications', () {
      expect(
        LinuxFirewallService.hasAllowRule(
          '-A ufw-user-input -p tcp -m multiport --dports 8000,8642 -j ACCEPT',
          8642,
        ),
        isTrue,
      );
      expect(
        LinuxFirewallService.hasAllowRule(
          '-A ufw-user-input -p tcp -m tcp --dport 8000:9000 -j ACCEPT',
          8642,
        ),
        isTrue,
      );
    });
  });

  group('check', () {
    test('reports that enabled UFW may block an unknown rule list', () async {
      final status = await _service(
        config: 'ENABLED=yes\n',
        rules: null,
      ).check(8642);

      expect(status.platformSupported, isTrue);
      expect(status.ufwInstalled, isTrue);
      expect(status.ufwActive, isTrue);
      expect(status.rulesInspected, isFalse);
      expect(status.portRuleDetected, isFalse);
      expect(status.mayBlockPort, isTrue);
    });

    test('reports a missing allow rule as blocking', () async {
      final status = await _service(
        config: 'ENABLED=yes\n',
        rules: '-A ufw-user-input -p tcp -m tcp --dport 9000 -j ACCEPT\n',
      ).check(8642);

      expect(status.rulesInspected, isTrue);
      expect(status.mayBlockPort, isTrue);
    });

    test('reports an existing allow rule as open', () async {
      final status = await _service(
        config: 'ENABLED=yes\n',
        rules: '-A ufw-user-input -p tcp -m tcp --dport 8642 -j ACCEPT\n',
      ).check(8642);

      expect(status.rulesInspected, isTrue);
      expect(status.portRuleDetected, isTrue);
      expect(status.mayBlockPort, isFalse);
    });

    test('does not warn when UFW is disabled', () async {
      final status = await _service(
        config: 'ENABLED=no\n',
        rules: '',
      ).check(8642);

      expect(status.ufwEnabled, isFalse);
      expect(status.ufwActive, isFalse);
      expect(status.mayBlockPort, isFalse);
    });

    test('does not warn when ufw is not installed', () async {
      final status = await _service(
        config: 'ENABLED=yes\n',
        rules: '',
        ufwInstalled: false,
      ).check(8642);

      expect(status.ufwInstalled, isFalse);
      expect(status.mayBlockPort, isFalse);
    });

    test('is unsupported outside Linux', () async {
      final status = await _service(
        config: 'ENABLED=yes\n',
        rules: '',
        linux: false,
      ).check(8642);

      expect(status.platformSupported, isFalse);
      expect(status.mayBlockPort, isFalse);
    });

    test('reports available askpass and terminal fallbacks', () async {
      final status = await _service(
        config: 'ENABLED=yes\n',
        rules: '',
        terminal: '/usr/bin/gnome-terminal',
        askpassTool: '/usr/bin/zenity',
      ).check(8642);

      expect(status.terminalAvailable, isTrue);
      expect(status.terminalExecutable, '/usr/bin/gnome-terminal');
      expect(status.askpassAvailable, isTrue);
      expect(status.askpassTool, '/usr/bin/zenity');
    });

    test('reports no fallbacks when neither tool is installed', () async {
      final status = await _service(
        config: 'ENABLED=yes\n',
        rules: '',
      ).check(8642);

      expect(status.terminalAvailable, isFalse);
      expect(status.askpassAvailable, isFalse);
    });
  });

  group('allowPort', () {
    test('runs pkexec ufw allow with the TCP suffix', () async {
      String? executable;
      List<String>? arguments;
      final service = _service(
        config: 'ENABLED=yes\n',
        rules: '',
        runner: (command, args) async {
          executable = command;
          arguments = args;
          return ProcessResult(1, 0, 'Rule added', '');
        },
      );

      final result = await service.allowPort(8642);

      expect(executable, 'pkexec');
      expect(arguments, ['ufw', 'allow', '8642/tcp']);
      expect(result.success, isTrue);
      expect(result.exitCode, 0);
      expect(result.failure, FirewallAllowFailure.none);
    });

    test('treats exit 126/127 as a cancelled authorization prompt', () async {
      for (final code in const [126, 127]) {
        final result = await _service(
          config: 'ENABLED=yes\n',
          rules: '',
          runner: (_, _) async => ProcessResult(1, code, '', 'dismissed'),
        ).allowPort(8642);

        expect(result.success, isFalse);
        expect(result.exitCode, code);
        expect(result.failure, FirewallAllowFailure.authorizationCancelled);
      }
    });

    test('surfaces command output for other failures', () async {
      final result = await _service(
        config: 'ENABLED=yes\n',
        rules: '',
        runner: (_, _) async => ProcessResult(1, 1, '', 'ERROR: bad rule'),
      ).allowPort(8642);

      expect(result.success, isFalse);
      expect(result.failure, FirewallAllowFailure.failed);
      expect(result.error, contains('bad rule'));
    });

    test('does not run anything when ufw is missing', () async {
      var called = false;
      final result = await _service(
        config: 'ENABLED=yes\n',
        rules: '',
        ufwInstalled: false,
        runner: (_, _) async {
          called = true;
          return ProcessResult(1, 0, '', '');
        },
      ).allowPort(8642);

      expect(called, isFalse);
      expect(result.failure, FirewallAllowFailure.ufwMissing);
    });

    test('does not run anything when pkexec is missing', () async {
      var called = false;
      final result = await _service(
        config: 'ENABLED=yes\n',
        rules: '',
        pkexecInstalled: false,
        runner: (_, _) async {
          called = true;
          return ProcessResult(1, 0, '', '');
        },
      ).allowPort(8642);

      expect(called, isFalse);
      expect(result.failure, FirewallAllowFailure.pkexecMissing);
    });

    test('reports unsupported platforms without running a command', () async {
      var called = false;
      final result = await _service(
        config: '',
        rules: '',
        linux: false,
        runner: (_, _) async {
          called = true;
          return ProcessResult(1, 0, '', '');
        },
      ).allowPort(8642);

      expect(called, isFalse);
      expect(result.failure, FirewallAllowFailure.unsupportedPlatform);
    });

    test('handles a ProcessException', () async {
      final result = await _service(
        config: 'ENABLED=yes\n',
        rules: '',
        runner: (_, _) async =>
            throw const ProcessException('pkexec', ['ufw'], 'not found'),
      ).allowPort(8642);

      expect(result.success, isFalse);
      expect(result.failure, FirewallAllowFailure.failed);
      expect(result.error, contains('not found'));
    });

    test('exposes the manual sudo command', () {
      final service = _service(config: '', rules: '');
      expect(service.manualCommand(8642), 'sudo ufw allow 8642/tcp');
      expect(LinuxFirewallService.allowArguments(8642), ['allow', '8642/tcp']);
    });

    test('detects a missing polkit authentication agent', () async {
      final result = await _service(
        config: 'ENABLED=yes\n',
        rules: '',
        runner: (_, _) async => ProcessResult(
          1,
          126,
          '',
          'Error executing command as another user: '
              'No authentication agent found.',
        ),
      ).allowPort(8642);

      expect(result.success, isFalse);
      expect(result.failure, FirewallAllowFailure.noAuthenticationAgent);
    });
  });

  group('allowPortWithAskpass', () {
    test('runs sudo -A with a temporary zenity askpass script', () async {
      String? scriptContents;
      var cleanedUp = false;
      String? capturedExecutable;
      List<String>? capturedArguments;
      Map<String, String>? capturedEnvironment;
      final service = _service(
        config: 'ENABLED=yes\n',
        rules: '',
        askpassTool: '/usr/bin/zenity',
        scriptFactory: (contents) async {
          scriptContents = contents;
          return FirewallAskpassScript(
            path: '/tmp/andillo-askpass.sh',
            cleanup: () async => cleanedUp = true,
          );
        },
        sudoRunner:
            ({
              required executable,
              required arguments,
              required environment,
            }) async {
              capturedExecutable = executable;
              capturedArguments = arguments;
              capturedEnvironment = environment;
              return ProcessResult(1, 0, 'Rule added', '');
            },
      );

      final result = await service.allowPortWithAskpass(8642);

      expect(scriptContents, startsWith('#!/bin/sh'));
      expect(scriptContents, contains('zenity'));
      expect(scriptContents, contains('Andillo'));
      expect(scriptContents, contains('8642'));
      expect(capturedExecutable, 'sudo');
      expect(capturedArguments, ['-A', 'ufw', 'allow', '8642/tcp']);
      expect(capturedEnvironment?['SUDO_ASKPASS'], '/tmp/andillo-askpass.sh');
      expect(cleanedUp, isTrue);
      expect(result.success, isTrue);
    });

    test('reports a cancelled password dialog and does not retry', () async {
      for (final code in const [1, 126]) {
        var calls = 0;
        var cleanedUp = false;
        final result = await _service(
          config: 'ENABLED=yes\n',
          rules: '',
          askpassTool: '/usr/bin/zenity',
          scriptFactory: (contents) async => FirewallAskpassScript(
            path: '/tmp/andillo-askpass.sh',
            cleanup: () async => cleanedUp = true,
          ),
          sudoRunner:
              ({
                required executable,
                required arguments,
                required environment,
              }) async {
                calls++;
                return ProcessResult(1, code, '', 'cancelled');
              },
        ).allowPortWithAskpass(8642);

        expect(result.success, isFalse);
        expect(result.exitCode, code);
        expect(result.failure, FirewallAllowFailure.passwordCancelled);
        expect(calls, 1);
        expect(cleanedUp, isTrue);
      }
    });

    test('reports missing zenity and kdialog without running sudo', () async {
      var called = false;
      final result = await _service(
        config: 'ENABLED=yes\n',
        rules: '',
        sudoRunner:
            ({
              required executable,
              required arguments,
              required environment,
            }) async {
              called = true;
              return ProcessResult(1, 0, '', '');
            },
      ).allowPortWithAskpass(8642);

      expect(called, isFalse);
      expect(result.failure, FirewallAllowFailure.askpassMissing);
    });

    test('builds a kdialog password prompt when kdialog is used', () {
      final script = LinuxFirewallService.askpassScript(
        '/usr/bin/kdialog',
        8642,
      );
      expect(script, contains('/usr/bin/kdialog'));
      expect(script, contains('--password'));
      expect(script, contains('8642'));
    });
  });

  group('openTerminal', () {
    test('launches the detected terminal with the sudo command', () async {
      String? executable;
      List<String>? arguments;
      final service = _service(
        config: 'ENABLED=yes\n',
        rules: '',
        terminal: '/usr/bin/x-terminal-emulator',
        terminalLauncher: (command, args) async {
          executable = command;
          arguments = args;
        },
      );

      final result = await service.openTerminal(8642);

      expect(result.launched, isTrue);
      expect(result.executable, '/usr/bin/x-terminal-emulator');
      expect(executable, '/usr/bin/x-terminal-emulator');
      expect(arguments, isNotNull);
      expect(arguments!.join(' '), contains('sudo ufw allow 8642/tcp'));
      expect(arguments, containsAllInOrder(['-e', 'bash', '-c']));
    });

    test('uses gnome-terminal argument style', () async {
      List<String>? arguments;
      final service = _service(
        config: 'ENABLED=yes\n',
        rules: '',
        terminal: '/usr/bin/gnome-terminal',
        terminalLauncher: (_, args) async => arguments = args,
      );

      final result = await service.openTerminal(8642);

      expect(result.launched, isTrue);
      expect(arguments, containsAllInOrder(['--', 'bash', '-c']));
    });

    test('reports no terminal without launching anything', () async {
      var called = false;
      final result = await _service(
        config: 'ENABLED=yes\n',
        rules: '',
        terminalLauncher: (_, _) async => called = true,
      ).openTerminal(8642);

      expect(called, isFalse);
      expect(result.launched, isFalse);
      expect(result.failure, FirewallTerminalFailure.noTerminal);
    });
  });
}

LinuxFirewallService _service({
  required String? config,
  required String? rules,
  bool ufwInstalled = true,
  bool pkexecInstalled = true,
  bool linux = true,
  String? terminal,
  String? askpassTool,
  FirewallProcessRunner? runner,
  FirewallSudoRunner? sudoRunner,
  FirewallAskpassScriptFactory? scriptFactory,
  FirewallTerminalLauncher? terminalLauncher,
}) {
  return LinuxFirewallService(
    isLinux: linux,
    readFile: (path) async => switch (path) {
      '/etc/ufw/ufw.conf' => config,
      '/etc/ufw/user.rules' => rules,
      _ => null,
    },
    executableOnPath: (executable) => switch (executable) {
      'ufw' => ufwInstalled,
      'pkexec' => pkexecInstalled,
      _ => false,
    },
    terminalResolver: () => terminal,
    askpassToolResolver: () => askpassTool,
    processRunner:
        runner ?? (executable, arguments) async => ProcessResult(1, 0, '', ''),
    sudoRunner:
        sudoRunner ??
        ({
          required executable,
          required arguments,
          required environment,
        }) async => ProcessResult(1, 0, '', ''),
    askpassScriptFactory:
        scriptFactory ??
        (contents) async => FirewallAskpassScript(
          path: '/tmp/andillo-askpass.sh',
          cleanup: () async {},
        ),
    terminalLauncher: terminalLauncher ?? (_, _) async {},
  );
}
