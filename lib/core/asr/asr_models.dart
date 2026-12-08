import 'dart:io';

enum AsrStage { checking, extractingAudio, transcribing, registering, done }

class AsrProgress {
  const AsrProgress(this.stage, this.message, {this.fraction});

  final AsrStage stage;
  final String message;
  final double? fraction;
}

class AsrAvailability {
  const AsrAvailability({
    required this.available,
    this.executable,
    this.modelPath,
    this.version,
    this.reason,
  });

  final bool available;
  final String? executable;
  final String? modelPath;
  final String? version;
  final String? reason;

  String get label {
    if (!available) {
      return reason ?? 'Speech recognition is not configured';
    }
    return '${executable ?? 'whisper'} · ${modelPath ?? 'model'}';
  }
}

class AsrResult {
  const AsrResult({required this.file, required this.segments});

  final File file;
  final int segments;
}

class AsrException implements Exception {
  const AsrException(this.message);

  final String message;

  @override
  String toString() => message;
}

class AsrUnavailableException extends AsrException {
  const AsrUnavailableException(super.message);
}

class AsrCancelledException extends AsrException {
  const AsrCancelledException() : super('Subtitle generation was cancelled');
}

class AsrCancellation {
  bool _cancelled = false;
  Process? _process;

  bool get isCancelled => _cancelled;

  void cancel() {
    _cancelled = true;
    _process?.kill();
  }

  void bind(Process process) {
    _process = process;
    if (_cancelled) {
      process.kill();
    }
  }

  void unbind() {
    _process = null;
  }
}
