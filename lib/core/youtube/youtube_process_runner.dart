import 'dart:convert';
import 'dart:io';

/// Result of a short-lived yt-dlp invocation.
class YoutubeProcessResult {
  const YoutubeProcessResult({
    required this.exitCode,
    required this.stdout,
    required this.stderr,
  });

  final int exitCode;
  final String stdout;
  final String stderr;
}

/// A running yt-dlp process that can be observed and cancelled.
abstract interface class YoutubeProcessHandle {
  Stream<String> get stdoutLines;
  Stream<String> get stderrLines;
  Future<int> get exitCode;
  void kill();
}

/// Starts yt-dlp processes. Tests inject a fake implementation.
abstract interface class YoutubeProcessRunner {
  Future<YoutubeProcessHandle> start(
    String executable,
    List<String> arguments, {
    String? workingDirectory,
  });
}

class IoYoutubeProcessRunner implements YoutubeProcessRunner {
  const IoYoutubeProcessRunner();

  @override
  Future<YoutubeProcessHandle> start(
    String executable,
    List<String> arguments, {
    String? workingDirectory,
  }) async {
    final process = await Process.start(
      executable,
      arguments,
      workingDirectory: workingDirectory,
    );
    return _IoYoutubeProcessHandle(process);
  }
}

class _IoYoutubeProcessHandle implements YoutubeProcessHandle {
  _IoYoutubeProcessHandle(this._process);

  final Process _process;

  @override
  Stream<String> get stdoutLines =>
      _process.stdout.transform(utf8.decoder).transform(const LineSplitter());

  @override
  Stream<String> get stderrLines =>
      _process.stderr.transform(utf8.decoder).transform(const LineSplitter());

  @override
  Future<int> get exitCode => _process.exitCode;

  @override
  void kill() {
    _process.kill();
  }
}
