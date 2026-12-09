import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Runs a system command. Injected so tests never touch `pkexec` or `sudo`.
typedef FirewallProcessRunner = Future<ProcessResult> Function(
  String executable,
  List<String> arguments,
);

/// Runs `sudo -A ...` with the askpass environment. Injected for tests.
typedef FirewallSudoRunner = Future<ProcessResult> Function({
  required String executable,
  required List<String> arguments,
  required Map<String, String> environment,
});

/// Reads a text file, returning `null` when it is missing or unreadable.
typedef FirewallFileReader = Future<String?> Function(String path);

/// Resolves an executable on `PATH` without running it or requiring root.
typedef FirewallExecutableLookup = bool Function(String executable);

/// Resolves the first available graphical terminal, or `null`.
typedef FirewallTerminalResolver = String? Function();

/// Resolves `zenity` or `kdialog`, or `null` when neither is installed.
typedef FirewallAskpassToolResolver = String? Function();

/// Creates a temporary 0600 askpass helper and returns its path and cleanup.
typedef FirewallAskpassScriptFactory = Future<FirewallAskpassScript> Function(
  String contents,
);

/// Starts a terminal without waiting for it to close.
typedef FirewallTerminalLauncher = Future<void> Function(
  String executable,
  List<String> arguments,
);

/// Temporary askpass script owned by one sudo attempt.
class FirewallAskpassScript {
  const FirewallAskpassScript({required this.path, required this.cleanup});

  final String path;
  final Future<void> Function() cleanup;
}

/// Why `allowPort` did not change the firewall.
enum FirewallAllowFailure {
  none,
  unsupportedPlatform,
  ufwMissing,
  pkexecMissing,
  askpassMissing,
  passwordCancelled,
  authorizationCancelled,
  noAuthenticationAgent,
  failed,
}

/// Outcome of a user-initiated `pkexec`/`sudo -A ufw allow` call.
class FirewallAllowResult {
  const FirewallAllowResult({
    required this.success,
    this.exitCode,
    this.failure = FirewallAllowFailure.none,
    this.error,
  });

  final bool success;

  /// Process exit code when a command actually ran.
  final int? exitCode;

  final FirewallAllowFailure failure;

  /// Raw command output, for the "failed" case and logging.
  final String? error;

  @override
  String toString() =>
      'FirewallAllowResult(success: $success, exitCode: $exitCode, '
      'failure: $failure)';
}

/// Why launching the terminal fallback did not work.
enum FirewallTerminalFailure {
  none,
  unsupportedPlatform,
  noTerminal,
  launchFailed,
}

/// Outcome of the "Open terminal to allow port" fallback.
class FirewallTerminalResult {
  const FirewallTerminalResult({
    required this.launched,
    this.executable,
    this.failure = FirewallTerminalFailure.none,
    this.error,
  });

  final bool launched;
  final String? executable;
  final FirewallTerminalFailure failure;
  final String? error;
}

/// What Andillo could learn about UFW without elevated privileges.
class FirewallStatus {
  const FirewallStatus({
    required this.port,
    required this.platformSupported,
    required this.ufwInstalled,
    required this.pkexecInstalled,
    required this.ufwEnabled,
    required this.rulesInspected,
    required this.portRuleDetected,
    this.terminalAvailable = false,
    this.terminalExecutable,
    this.askpassTool,
  });

  const FirewallStatus.unsupported({required this.port})
    : platformSupported = false,
      ufwInstalled = false,
      pkexecInstalled = false,
      ufwEnabled = null,
      rulesInspected = false,
      portRuleDetected = false,
      terminalAvailable = false,
      terminalExecutable = null,
      askpassTool = null;

  /// Port the status was computed for.
  final int port;

  /// False on Windows/macOS, where this Linux helper does not apply.
  final bool platformSupported;

  final bool ufwInstalled;
  final bool pkexecInstalled;

  /// `ENABLED=yes|no` from `/etc/ufw/ufw.conf`; `null` when unreadable.
  final bool? ufwEnabled;

  /// True when `/etc/ufw/user.rules` could be read.
  final bool rulesInspected;

  /// True when an allow rule for [port] was found in the user rules.
  final bool portRuleDetected;

  /// A graphical terminal is available for the sudo fallback.
  final bool terminalAvailable;

  /// Full path to the detected terminal, when one exists.
  final String? terminalExecutable;

  /// Full path to `zenity` or `kdialog`, when one exists.
  final String? askpassTool;

  bool get askpassAvailable => askpassTool != null;

  /// UFW is active and its rule list says the port is not allowed yet.
  bool get ufwActive => platformSupported && ufwInstalled && ufwEnabled == true;

  /// The port is likely blocked, or UFW is active and rules are unknown.
  bool get mayBlockPort => ufwActive && !(rulesInspected && portRuleDetected);

  FirewallStatus copyWith({
    int? port,
    bool? rulesInspected,
    bool? portRuleDetected,
  }) {
    return FirewallStatus(
      port: port ?? this.port,
      platformSupported: platformSupported,
      ufwInstalled: ufwInstalled,
      pkexecInstalled: pkexecInstalled,
      ufwEnabled: ufwEnabled,
      rulesInspected: rulesInspected ?? this.rulesInspected,
      portRuleDetected: portRuleDetected ?? this.portRuleDetected,
      terminalAvailable: terminalAvailable,
      terminalExecutable: terminalExecutable,
      askpassTool: askpassTool,
    );
  }
}

/// Detects UFW and can ask polkit or sudo to allow the phone-access port.
///
/// Detection is deliberately unprivileged: it reads the world-readable UFW
/// configuration and scans `PATH`. Elevated commands run only when the user
/// presses a button in the phone access screen.
class LinuxFirewallService {
  LinuxFirewallService({
    this.configPath = '/etc/ufw/ufw.conf',
    this.userRulesPath = '/etc/ufw/user.rules',
    FirewallFileReader? readFile,
    FirewallExecutableLookup? executableOnPath,
    FirewallProcessRunner? processRunner,
    FirewallSudoRunner? sudoRunner,
    FirewallTerminalResolver? terminalResolver,
    FirewallAskpassToolResolver? askpassToolResolver,
    FirewallAskpassScriptFactory? askpassScriptFactory,
    FirewallTerminalLauncher? terminalLauncher,
    bool? isLinux,
  }) : _readFile = readFile ?? _readFileIfPossible,
       _executableOnPath = executableOnPath ?? _executableOnPathDefault,
       _processRunner = processRunner ?? Process.run,
       _sudoRunner = sudoRunner ?? _sudoRunDefault,
       _terminalResolver = terminalResolver ?? _resolveTerminalDefault,
       _askpassToolResolver = askpassToolResolver ?? _resolveAskpassToolDefault,
       _askpassScriptFactory = askpassScriptFactory ?? _createAskpassScript,
       _terminalLauncher = terminalLauncher ?? _launchTerminalDefault,
       _isLinux = isLinux ?? Platform.isLinux;

  final String configPath;
  final String userRulesPath;
  final FirewallFileReader _readFile;
  final FirewallExecutableLookup _executableOnPath;
  final FirewallProcessRunner _processRunner;
  final FirewallSudoRunner _sudoRunner;
  final FirewallTerminalResolver _terminalResolver;
  final FirewallAskpassToolResolver _askpassToolResolver;
  final FirewallAskpassScriptFactory _askpassScriptFactory;
  final FirewallTerminalLauncher _terminalLauncher;
  final bool _isLinux;

  /// Terminals tried in order for the manual sudo fallback.
  static const terminalCandidates = <String>[
    'x-terminal-emulator',
    'gnome-terminal',
    'konsole',
    'xfce4-terminal',
    'mate-terminal',
  ];

  /// Graphical password helpers tried in order for the askpass fallback.
  static const askpassCandidates = <String>['zenity', 'kdialog'];

  /// The command a user can run manually when every helper is unavailable.
  String manualCommand(int port) => 'sudo ufw allow $port/tcp';

  /// The command used inside the terminal fallback.
  static String terminalCommand(int port) => 'sudo ufw allow $port/tcp';

  /// Arguments passed to `ufw`, after `pkexec ufw` or `sudo -A ufw`.
  static List<String> allowArguments(int port) => ['allow', '$port/tcp'];

  /// Parses `ENABLED=yes|no` from `/etc/ufw/ufw.conf`.
  ///
  /// Returns `null` when the line is missing or has an unexpected value.
  static bool? parseUfwEnabled(String contents) {
    for (final rawLine in contents.split('\n')) {
      final line = rawLine.trim();
      if (line.isEmpty || line.startsWith('#')) {
        continue;
      }
      final match = RegExp(
        r'^ENABLED\s*=\s*(\S+)$',
        caseSensitive: false,
      ).firstMatch(line);
      if (match == null) {
        continue;
      }
      final value = match.group(1)!.toLowerCase();
      if (value == 'yes' || value == 'true' || value == '1') {
        return true;
      }
      if (value == 'no' || value == 'false' || value == '0') {
        return false;
      }
      return null;
    }
    return null;
  }

  /// Looks for an existing UFW allow rule for TCP [port].
  ///
  /// Handles both the `### tuple ###` comments and the generated
  /// `-A ufw-user-input ... -j ACCEPT` lines.
  static bool hasAllowRule(String rules, int port) {
    for (final rawLine in rules.split('\n')) {
      final line = rawLine.trim();
      if (line.isEmpty) {
        continue;
      }
      if (line.startsWith('### tuple ###')) {
        final parts = line
            .substring('### tuple ###'.length)
            .trim()
            .split(RegExp(r'\s+'));
        if (parts.length >= 3 &&
            parts.first == 'allow' &&
            _portSpecIncludes(parts[2], port)) {
          return true;
        }
        continue;
      }
      if (!line.contains('-j ACCEPT') || !line.contains('-p tcp')) {
        continue;
      }
      final match = RegExp(r'--dports?\s+(\S+)').firstMatch(line);
      if (match == null) {
        continue;
      }
      if (_portSpecIncludes(match.group(1)!, port)) {
        return true;
      }
    }
    return false;
  }

  /// Reads the firewall state for [port] without needing root.
  Future<FirewallStatus> check(int port) async {
    if (!_isLinux) {
      return FirewallStatus.unsupported(port: port);
    }
    final ufwInstalled = _executableOnPath('ufw');
    final pkexecInstalled = _executableOnPath('pkexec');
    final terminal = _terminalResolver();
    final askpassTool = _askpassToolResolver();
    bool? enabled;
    var rulesInspected = false;
    var portRuleDetected = false;
    if (ufwInstalled) {
      final config = await _readFile(configPath);
      if (config != null) {
        enabled = parseUfwEnabled(config);
      }
      if (enabled == true) {
        final rules = await _readFile(userRulesPath);
        if (rules != null) {
          rulesInspected = true;
          portRuleDetected = hasAllowRule(rules, port);
        }
      }
    }
    return FirewallStatus(
      port: port,
      platformSupported: true,
      ufwInstalled: ufwInstalled,
      pkexecInstalled: pkexecInstalled,
      ufwEnabled: enabled,
      rulesInspected: rulesInspected,
      portRuleDetected: portRuleDetected,
      terminalAvailable: terminal != null,
      terminalExecutable: terminal,
      askpassTool: askpassTool,
    );
  }

  /// Runs `pkexec ufw allow <port>/tcp` after an explicit user action.
  ///
  /// Never called automatically: polkit prompts for the administrator
  /// password and the user must confirm the firewall change.
  Future<FirewallAllowResult> allowPort(int port) async {
    if (!_isLinux) {
      return const FirewallAllowResult(
        success: false,
        failure: FirewallAllowFailure.unsupportedPlatform,
      );
    }
    if (!_executableOnPath('ufw')) {
      return const FirewallAllowResult(
        success: false,
        failure: FirewallAllowFailure.ufwMissing,
        error: 'ufw is not installed',
      );
    }
    if (!_executableOnPath('pkexec')) {
      return const FirewallAllowResult(
        success: false,
        failure: FirewallAllowFailure.pkexecMissing,
        error: 'pkexec is not installed',
      );
    }
    try {
      final result = await _processRunner('pkexec', [
        'ufw',
        ...allowArguments(port),
      ]);
      if (result.exitCode == 0) {
        return FirewallAllowResult(success: true, exitCode: result.exitCode);
      }
      final output = _commandOutput(result);
      if (_mentionsMissingAuthenticationAgent(output)) {
        return FirewallAllowResult(
          success: false,
          exitCode: result.exitCode,
          failure: FirewallAllowFailure.noAuthenticationAgent,
          error: output,
        );
      }
      if (result.exitCode == 126 || result.exitCode == 127) {
        return FirewallAllowResult(
          success: false,
          exitCode: result.exitCode,
          failure: FirewallAllowFailure.authorizationCancelled,
          error: output,
        );
      }
      return FirewallAllowResult(
        success: false,
        exitCode: result.exitCode,
        failure: FirewallAllowFailure.failed,
        error: output,
      );
    } on ProcessException catch (error) {
      return FirewallAllowResult(
        success: false,
        failure: FirewallAllowFailure.failed,
        error: error.message,
      );
    } on Object catch (error) {
      return FirewallAllowResult(
        success: false,
        failure: FirewallAllowFailure.failed,
        error: '$error',
      );
    }
  }

  /// Runs `sudo -A ufw allow <port>/tcp` with a temporary zenity/kdialog
  /// askpass helper. This works on desktops such as Cinnamon where no polkit
  /// authentication agent is running.
  Future<FirewallAllowResult> allowPortWithAskpass(int port) async {
    if (!_isLinux) {
      return const FirewallAllowResult(
        success: false,
        failure: FirewallAllowFailure.unsupportedPlatform,
      );
    }
    if (!_executableOnPath('ufw')) {
      return const FirewallAllowResult(
        success: false,
        failure: FirewallAllowFailure.ufwMissing,
        error: 'ufw is not installed',
      );
    }
    final tool = _askpassToolResolver();
    if (tool == null) {
      return const FirewallAllowResult(
        success: false,
        failure: FirewallAllowFailure.askpassMissing,
        error: 'zenity and kdialog are not installed',
      );
    }
    FirewallAskpassScript? script;
    try {
      script = await _askpassScriptFactory(askpassScript(tool, port));
      final result = await _sudoRunner(
        executable: 'sudo',
        arguments: ['-A', 'ufw', ...allowArguments(port)],
        environment: {'SUDO_ASKPASS': script.path},
      );
      if (result.exitCode == 0) {
        return FirewallAllowResult(success: true, exitCode: result.exitCode);
      }
      final output = _commandOutput(result);
      if (result.exitCode == 1 || result.exitCode == 126) {
        return FirewallAllowResult(
          success: false,
          exitCode: result.exitCode,
          failure: FirewallAllowFailure.passwordCancelled,
          error: output,
        );
      }
      return FirewallAllowResult(
        success: false,
        exitCode: result.exitCode,
        failure: FirewallAllowFailure.failed,
        error: output,
      );
    } on ProcessException catch (error) {
      return FirewallAllowResult(
        success: false,
        failure: FirewallAllowFailure.failed,
        error: error.message,
      );
    } on Object catch (error) {
      return FirewallAllowResult(
        success: false,
        failure: FirewallAllowFailure.failed,
        error: '$error',
      );
    } finally {
      await script?.cleanup();
    }
  }

  /// Opens the user's terminal with the manual sudo command.
  Future<FirewallTerminalResult> openTerminal(int port) async {
    if (!_isLinux) {
      return const FirewallTerminalResult(
        launched: false,
        failure: FirewallTerminalFailure.unsupportedPlatform,
      );
    }
    final terminal = _terminalResolver();
    if (terminal == null) {
      return const FirewallTerminalResult(
        launched: false,
        failure: FirewallTerminalFailure.noTerminal,
        error: 'No supported terminal was found',
      );
    }
    try {
      await _terminalLauncher(terminal, terminalArguments(terminal, port));
      return FirewallTerminalResult(launched: true, executable: terminal);
    } on Object catch (error) {
      return FirewallTerminalResult(
        launched: false,
        executable: terminal,
        failure: FirewallTerminalFailure.launchFailed,
        error: '$error',
      );
    }
  }

  /// Shell script used as `SUDO_ASKPASS`.
  static String askpassScript(String executable, int port) {
    final title = 'Andillo — allow TCP port $port';
    final name = executable.split('/').last;
    final arguments = name == 'kdialog'
        ? '--password ${_shellQuote(title)}'
        : '--password --title=${_shellQuote(title)}';
    return '#!/bin/sh\nexec ${_shellQuote(executable)} $arguments\n';
  }

  /// Shell script opened in the terminal fallback, kept open after sudo exits.
  static String terminalScript(int port) {
    return '${terminalCommand(port)}; status=\$?; echo; '
        r'read -n 1 -s -r -p "Press any key to close…"; exit $status';
  }

  /// Builds terminal arguments for the detected emulator.
  static List<String> terminalArguments(String terminal, int port) {
    final name = terminal.split('/').last;
    final script = terminalScript(port);
    return switch (name) {
      'gnome-terminal' => ['--', 'bash', '-c', script],
      'xfce4-terminal' || 'mate-terminal' => ['-x', 'bash', '-c', script],
      _ => ['-e', 'bash', '-c', script],
    };
  }

  static bool _portSpecIncludes(String spec, int port) {
    for (final part in spec.split(',')) {
      final range = part.split(':');
      if (range.length == 2) {
        final start = int.tryParse(range[0]);
        final end = int.tryParse(range[1]);
        if (start != null && end != null && port >= start && port <= end) {
          return true;
        }
        continue;
      }
      if (int.tryParse(part) == port) {
        return true;
      }
    }
    return false;
  }

  static bool _mentionsMissingAuthenticationAgent(String? output) {
    return output?.toLowerCase().contains('authentication agent') ?? false;
  }

  static String? _commandOutput(ProcessResult result) {
    final text = '${result.stdout}\n${result.stderr}'.trim();
    return text.isEmpty ? null : text;
  }

  static String _shellQuote(String value) {
    return "'${value.replaceAll("'", r"'\''")}'";
  }

  static Future<String?> _readFileIfPossible(String path) async {
    try {
      final file = File(path);
      if (!file.existsSync()) {
        return null;
      }
      return await file.readAsString();
    } on Object {
      return null;
    }
  }

  static bool _executableOnPathDefault(String executable) {
    return _resolveFirstExecutable([executable]) != null;
  }

  static String? _resolveTerminalDefault() {
    return _resolveFirstExecutable(terminalCandidates);
  }

  static String? _resolveAskpassToolDefault() {
    return _resolveFirstExecutable(askpassCandidates);
  }

  static String? _resolveFirstExecutable(List<String> names) {
    final path = Platform.environment['PATH'] ?? '';
    final separator = Platform.isWindows ? ';' : ':';
    final directories = <String>{
      ...path.split(separator),
      '/usr/bin',
      '/usr/local/bin',
      '/bin',
    };
    for (final name in names) {
      for (final directory in directories) {
        if (directory.isEmpty) {
          continue;
        }
        final candidate = File(
          Platform.isWindows ? '$directory\\$name.exe' : '$directory/$name',
        );
        if (candidate.existsSync()) {
          return candidate.path;
        }
      }
    }
    return null;
  }

  static Future<ProcessResult> _sudoRunDefault({
    required String executable,
    required List<String> arguments,
    required Map<String, String> environment,
  }) {
    return Process.run(executable, arguments, environment: environment);
  }

  static Future<void> _launchTerminalDefault(
    String executable,
    List<String> arguments,
  ) async {
    await Process.start(executable, arguments, mode: ProcessStartMode.detached);
  }

  static Future<FirewallAskpassScript> _createAskpassScript(
    String contents,
  ) async {
    final directory = await Directory.systemTemp.createTemp('andillo-askpass-');
    final file = File('${directory.path}/askpass.sh');
    try {
      await file.writeAsString(contents);
      // Owner-execute is required for sudo to run the helper; 0700 still hides
      // it from group and other users.
      final chmod = await Process.run('chmod', ['700', file.path]);
      if (chmod.exitCode != 0) {
        throw FileSystemException(
          'Could not secure the askpass helper: ${chmod.stderr}',
          file.path,
        );
      }
    } on Object {
      await directory.delete(recursive: true);
      rethrow;
    }
    return FirewallAskpassScript(
      path: file.path,
      cleanup: () async {
        try {
          await directory.delete(recursive: true);
        } on Object {
          // Best-effort cleanup; the script is useless after sudo exits.
        }
      },
    );
  }
}

/// App-wide firewall helper. Tests and the screen override this provider.
final Provider<LinuxFirewallService> linuxFirewallServiceProvider =
    Provider<LinuxFirewallService>((ref) => LinuxFirewallService());
