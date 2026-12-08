import 'dart:io';

import 'package:path/path.dart' as p;

class FfmpegNotFound implements Exception {
  const FfmpegNotFound(this.executable);

  final String executable;

  @override
  String toString() => 'ffmpeg executable not found: $executable';
}

class FfmpegVersion {
  const FfmpegVersion({required this.executable, required this.version});

  final String executable;
  final String version;

  bool get isSupported {
    final match = RegExp(r'(\d+)\.(\d+)').firstMatch(version);
    if (match == null) {
      return false;
    }
    final major = int.tryParse(match.group(1)!) ?? 0;
    return major >= 6;
  }
}

class FfmpegLocator {
  FfmpegLocator({Map<String, String>? environment, String? resolvedExecutable})
    : _environment = environment ?? Platform.environment,
      _resolvedExecutable = resolvedExecutable ?? Platform.resolvedExecutable;

  final Map<String, String> _environment;
  final String _resolvedExecutable;

  String? _cachedFfmpeg;
  String? _cachedFfprobe;

  Future<String?> resolveFfmpeg() async {
    if (_cachedFfmpeg != null) {
      return _cachedFfmpeg;
    }
    final explicit = _environment['ANDILLO_FFMPEG'];
    if (explicit != null && explicit.isNotEmpty) {
      if (File(explicit).existsSync()) {
        return _cachedFfmpeg = explicit;
      }
      throw FfmpegNotFound(explicit);
    }
    for (final candidate in _bundledCandidates('ffmpeg')) {
      if (File(candidate).existsSync()) {
        return _cachedFfmpeg = candidate;
      }
    }
    final fromPath = await _which('ffmpeg');
    if (fromPath != null) {
      return _cachedFfmpeg = fromPath;
    }
    for (final candidate in const [
      '/usr/bin/ffmpeg',
      '/usr/local/bin/ffmpeg',
    ]) {
      if (File(candidate).existsSync()) {
        return _cachedFfmpeg = candidate;
      }
    }
    return null;
  }

  Future<String?> resolveFfprobe() async {
    if (_cachedFfprobe != null) {
      return _cachedFfprobe;
    }
    final explicit = _environment['ANDILLO_FFPROBE'];
    if (explicit != null && explicit.isNotEmpty) {
      if (File(explicit).existsSync()) {
        return _cachedFfprobe = explicit;
      }
      throw FfmpegNotFound(explicit);
    }
    for (final candidate in _bundledCandidates('ffprobe')) {
      if (File(candidate).existsSync()) {
        return _cachedFfprobe = candidate;
      }
    }
    final fromPath = await _which('ffprobe');
    if (fromPath != null) {
      return _cachedFfprobe = fromPath;
    }
    for (final candidate in const [
      '/usr/bin/ffprobe',
      '/usr/local/bin/ffprobe',
    ]) {
      if (File(candidate).existsSync()) {
        return _cachedFfprobe = candidate;
      }
    }
    return null;
  }

  Future<FfmpegVersion> validate() async {
    final ffmpeg = await resolveFfmpeg();
    if (ffmpeg == null) {
      throw const FfmpegNotFound('ffmpeg');
    }
    final result = await Process.run(ffmpeg, ['-version']);
    if (result.exitCode != 0) {
      throw FfmpegNotFound(ffmpeg);
    }
    final output = '${result.stdout}\n${result.stderr}';
    final firstLine = output.split('\n').first;
    final match = RegExp(r'ffmpeg version\s+(\S+)').firstMatch(firstLine);
    return FfmpegVersion(
      executable: ffmpeg,
      version: match?.group(1) ?? firstLine,
    );
  }

  List<String> _bundledCandidates(String name) {
    final executable = File(_resolvedExecutable).parent;
    final extension = Platform.isWindows ? '.exe' : '';
    return [
      p.join(executable.path, 'bin', '$name$extension'),
      p.join(
        executable.path,
        name == 'ffmpeg' ? 'ffmpeg$extension' : 'ffprobe$extension',
      ),
      p.join(executable.path, '..', 'Resources', '$name$extension'),
    ];
  }

  Future<String?> _which(String name) async {
    final path = _environment['PATH'] ?? '';
    for (final directory in path.split(':')) {
      if (directory.isEmpty) {
        continue;
      }
      final candidate = p.join(directory, name);
      if (File(candidate).existsSync()) {
        return candidate;
      }
    }
    return null;
  }
}
