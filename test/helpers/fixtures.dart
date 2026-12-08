import 'dart:io';

const mediaFixture = 'test/fixtures/generated/sample_5s.mp4';
const mediaMkvFixture = 'test/fixtures/generated/sample_5s.mkv';
const embeddedSubtitleFixture =
    'test/fixtures/generated/sample_embedded_subs.mkv';
const shiftJisFixture = 'test/fixtures/generated/shift_jis.srt';
const miniDictionaryFixture = 'test/fixtures/dictionary/mini_dict.zip';

/// Generates the local media/dictionary fixtures when they are missing.
Future<void> ensureFixtures() async {
  final required = <String>[
    mediaFixture,
    mediaMkvFixture,
    embeddedSubtitleFixture,
    shiftJisFixture,
    miniDictionaryFixture,
  ];
  if (required.every((path) => File(path).existsSync())) {
    return;
  }

  final result = await Process.run('bash', [
    'tool/make_fixtures.sh',
  ], workingDirectory: Directory.current.path);
  if (result.exitCode != 0) {
    throw StateError(
      'tool/make_fixtures.sh failed (${result.exitCode}):\n'
      '${result.stdout}\n${result.stderr}',
    );
  }
}
