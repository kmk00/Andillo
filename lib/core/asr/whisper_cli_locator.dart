import 'dart:io';

import 'package:andillo/core/asr/asr_models.dart';
import 'package:path/path.dart' as p;

/// Locates a Whisper-compatible CLI and validates the configured model.
///
/// Supported conventions:
/// - `whisper.cpp` / `whisper-cli`: `-m model -f audio -osrt -of base`
/// - OpenAI `whisper`: `--model model --output_format srt --output_dir dir`
class WhisperCliLocator {
  WhisperCliLocator({
    Map<String, String>? environment,
    String? resolvedExecutable,
  }) : _environment = environment ?? Platform.environment,
       _resolvedExecutable = resolvedExecutable ?? Platform.resolvedExecutable;

  final Map<String, String> _environment;
  final String _resolvedExecutable;

  static const _candidates = [
    'whisper-cli',
    'whisper.cpp',
    'whisper-cpp',
    'whisper',
  ];

  Future<AsrAvailability> detect({
    String? executable,
    String? modelPath,
  }) async {
    final explicit = executable?.trim().isNotEmpty == true
        ? executable!.trim()
        : _environment['ANDILLO_WHISPER']?.trim();
    final resolved = explicit != null && explicit.isNotEmpty
        ? (File(explicit).existsSync() ? explicit : null)
        : await _whichAny(_candidates);
    if (resolved == null) {
      return const AsrAvailability(
        available: false,
        reason:
            'Whisper CLI not found. Install whisper.cpp, put `whisper-cli` on '
            'PATH, or set its path in Settings → Subtitles.',
      );
    }
    final model = modelPath?.trim().isNotEmpty == true
        ? modelPath!.trim()
        : _environment['ANDILLO_WHISPER_MODEL']?.trim();
    if (model == null || model.isEmpty) {
      return AsrAvailability(
        available: false,
        executable: resolved,
        reason:
            'Whisper CLI found, but no model is configured. Download a '
            'whisper.cpp GGML model and select it in Settings → Subtitles.',
      );
    }
    if (!File(model).existsSync()) {
      return AsrAvailability(
        available: false,
        executable: resolved,
        modelPath: model,
        reason: 'Whisper model not found: $model',
      );
    }
    final version = await _version(resolved);
    return AsrAvailability(
      available: true,
      executable: resolved,
      modelPath: model,
      version: version,
    );
  }

  Future<String?> _whichAny(List<String> names) async {
    final path = _environment['PATH'] ?? '';
    final separator = Platform.isWindows ? ';' : ':';
    final extensions = Platform.isWindows
        ? (_environment['PATHEXT'] ?? '.EXE;.BAT;.CMD').split(';')
        : const [''];
    for (final directory in path.split(separator)) {
      if (directory.isEmpty) {
        continue;
      }
      for (final name in names) {
        for (final extension in extensions) {
          final candidate = p.join(directory, '$name$extension');
          if (File(candidate).existsSync()) {
            return candidate;
          }
        }
      }
    }
    // Some builds ship next to the app under bin/.
    final appBin = p.join(File(_resolvedExecutable).parent.path, 'bin');
    for (final name in names) {
      for (final extension in extensions) {
        final candidate = p.join(appBin, '$name$extension');
        if (File(candidate).existsSync()) {
          return candidate;
        }
      }
    }
    return null;
  }

  Future<String?> _version(String executable) async {
    try {
      final result = await Process.run(executable, [
        '--version',
      ]).timeout(const Duration(seconds: 4));
      final text = '${result.stdout}\n${result.stderr}'.trim();
      if (text.isEmpty) {
        return null;
      }
      return text.split('\n').first.trim();
    } on Object {
      return null;
    }
  }
}
