import 'dart:io';

import 'package:path/path.dart' as p;

/// Thrown when an explicitly configured yt-dlp binary cannot be used.
class YtDlpNotFound implements Exception {
  const YtDlpNotFound(this.executable, {this.reason});

  final String executable;
  final String? reason;

  String get message =>
      reason ??
      'yt-dlp not found at $executable. Install yt-dlp or choose its binary '
          'in the YouTube import dialog.';

  @override
  String toString() => message;
}

class YtDlpAvailability {
  const YtDlpAvailability({
    required this.available,
    this.executable,
    this.version,
    this.reason,
  });

  final bool available;
  final String? executable;
  final String? version;
  final String? reason;

  String get label {
    if (!available) {
      return reason ?? 'yt-dlp is not installed';
    }
    return '${executable ?? 'yt-dlp'}${version == null ? '' : ' · $version'}';
  }
}

/// Finds a yt-dlp executable using the same conventions as the ffmpeg
/// locator: explicit override, bundled app directory, PATH and common Unix
/// locations.
class YtDlpLocator {
  YtDlpLocator({Map<String, String>? environment, String? resolvedExecutable})
    : _environment = environment ?? Platform.environment,
      _resolvedExecutable = resolvedExecutable ?? Platform.resolvedExecutable;

  static const installHint =
      'Install yt-dlp (for example with pipx, pip or your package manager), '
      'put `yt-dlp` on PATH, or choose the binary in the YouTube import '
      'dialog.';

  final Map<String, String> _environment;
  final String _resolvedExecutable;

  Future<YtDlpAvailability> detect({String? executable}) async {
    final explicit = _firstNonEmpty([
      executable,
      _environment['ANDILLO_YTDLP'],
    ]);
    if (explicit != null) {
      if (!File(explicit).existsSync()) {
        return YtDlpAvailability(
          available: false,
          executable: explicit,
          reason: 'yt-dlp not found at $explicit. $installHint',
        );
      }
      final version = await _version(explicit);
      if (version == null) {
        return YtDlpAvailability(
          available: false,
          executable: explicit,
          reason:
              'yt-dlp was found at $explicit but could not be started. '
              'Check that the file is executable. $installHint',
        );
      }
      return YtDlpAvailability(
        available: true,
        executable: explicit,
        version: version,
      );
    }

    final fromPath = await _which('yt-dlp');
    if (fromPath != null) {
      final version = await _version(fromPath);
      if (version != null) {
        return YtDlpAvailability(
          available: true,
          executable: fromPath,
          version: version,
        );
      }
    }

    for (final candidate in const [
      '/usr/bin/yt-dlp',
      '/usr/local/bin/yt-dlp',
    ]) {
      if (!File(candidate).existsSync()) {
        continue;
      }
      final version = await _version(candidate);
      if (version != null) {
        return YtDlpAvailability(
          available: true,
          executable: candidate,
          version: version,
        );
      }
    }

    return const YtDlpAvailability(
      available: false,
      reason: 'yt-dlp is not installed. $installHint',
    );
  }

  Future<String> resolveExecutable({String? executable}) async {
    final availability = await detect(executable: executable);
    if (!availability.available || availability.executable == null) {
      throw YtDlpNotFound(executable ?? 'yt-dlp', reason: availability.reason);
    }
    return availability.executable!;
  }

  Future<String?> _which(String name) async {
    final path = _environment['PATH'] ?? '';
    final separator = Platform.isWindows ? ';' : ':';
    final extensions = Platform.isWindows
        ? (_environment['PATHEXT'] ?? '.EXE;.BAT;.CMD').split(';')
        : const [''];
    for (final directory in path.split(separator)) {
      if (directory.isEmpty) {
        continue;
      }
      for (final extension in extensions) {
        final candidate = p.join(directory, '$name$extension');
        if (File(candidate).existsSync()) {
          return candidate;
        }
      }
    }
    final appBin = p.join(File(_resolvedExecutable).parent.path, 'bin');
    for (final extension in extensions) {
      final candidate = p.join(appBin, '$name$extension');
      if (File(candidate).existsSync()) {
        return candidate;
      }
    }
    return null;
  }

  Future<String?> _version(String executable) async {
    try {
      final result = await Process.run(executable, [
        '--version',
      ]).timeout(const Duration(seconds: 4));
      if (result.exitCode != 0) {
        return null;
      }
      final text = '${result.stdout}\n${result.stderr}'.trim();
      if (text.isEmpty) {
        return null;
      }
      return text.split('\n').first.trim();
    } on Object {
      return null;
    }
  }

  static String? _firstNonEmpty(List<String?> values) {
    for (final value in values) {
      final clean = value?.trim();
      if (clean != null && clean.isNotEmpty) {
        return clean;
      }
    }
    return null;
  }
}
