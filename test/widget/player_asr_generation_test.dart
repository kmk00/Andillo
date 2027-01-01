import 'dart:io';

import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/theme/app_theme.dart';
import 'package:andillo/core/asr/asr_models.dart';
import 'package:andillo/core/asr/asr_service.dart';
import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/settings/settings_repository.dart';
import 'package:andillo/core/subtitles/models.dart';
import 'package:andillo/features/library/data/asr_subtitle_service.dart';
import 'package:andillo/features/library/data/library_repository.dart';
import 'package:andillo/features/library/domain/library_models.dart';
import 'package:andillo/features/player/presentation/player_spike_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _fixtureDocument = SubtitleDocument(
  format: SubtitleFormat.srt,
  lines: [
    SubtitleLine(
      index: 0,
      startMs: 0,
      endMs: 1200,
      text: 'こんにちは',
      rawText: 'こんにちは',
    ),
    SubtitleLine(
      index: 1,
      startMs: 1300,
      endMs: 2500,
      text: 'テストです',
      rawText: 'テストです',
    ),
    SubtitleLine(
      index: 2,
      startMs: 2600,
      endMs: 4000,
      text: '終わり',
      rawText: '終わり',
    ),
  ],
);

class _FakeAsrSubtitleService extends AsrSubtitleService {
  _FakeAsrSubtitleService(this.repository)
    : super(
        repository,
        AsrService(),
        outputRoot: Directory.systemTemp.createTempSync('andillo-asr-test-'),
      );

  final LibraryRepository repository;

  static const availabilityResult = AsrAvailability(
    available: true,
    executable: '/usr/bin/whisper-cli',
    modelPath: '/models/ggml-large-v3.bin',
  );

  @override
  Future<AsrAvailability> availability({
    String? executable,
    String? modelPath,
  }) async => availabilityResult;

  @override
  Future<SubtitleTrack> generateForEpisode({
    required String episodeId,
    String language = 'ja',
    int audioTrack = 0,
    String? executable,
    String? modelPath,
    bool setPrimary = true,
    bool replaceGenerated = true,
    AsrCancellation? cancellation,
    void Function(AsrProgress progress)? onProgress,
  }) async {
    final track = SubtitleTrack(
      id: 'generated-track',
      episodeId: episodeId,
      language: language,
      format: SubtitleFormat.srt,
      path: '/tmp/generated.srt',
      isPrimary: true,
      createdAt: DateTime(2026, 12, 9),
      metadata: const {'origin': 'asr', 'segments': 3},
    );
    await repository.upsertTrack(track);
    await repository.replaceLines(track.id, _fixtureDocument.lines);
    return track;
  }
}

class _FakeAsrService extends AsrService {
  @override
  Future<AsrAvailability> check({
    String? executable,
    String? modelPath,
  }) async => _FakeAsrSubtitleService.availabilityResult;

  @override
  Future<AsrResult> generate({
    required File media,
    required File output,
    String language = 'ja',
    int audioTrack = 0,
    String? executable,
    String? modelPath,
    AsrCancellation? cancellation,
    AsrProgressCallback? onProgress,
  }) async {
    return AsrResult(file: output, segments: _fixtureDocument.lines.length);
  }
}

Future<AppDatabase> _seedDatabase(String videoPath) async {
  final database = AppDatabase.memory();
  final repository = LibraryRepository(database);
  final now = DateTime(2026, 12, 9);
  await repository.upsertShow(
    Show(id: 'show-1', title: 'Test show', createdAt: now, updatedAt: now),
  );
  await repository.upsertEpisode(
    Episode(
      id: 'episode-1',
      showId: 'show-1',
      number: 1,
      videoPath: videoPath,
      addedAt: now,
      updatedAt: now,
    ),
  );
  return database;
}

Future<void> _pumpPlayer(
  WidgetTester tester, {
  required ProviderContainer container,
  LibraryPlayback? playback,
  String? initialVideoPath,
}) async {
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: AndilloTheme.dark(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: PlayerSpikeScreen(
          playback: playback,
          initialVideoPath: initialVideoPath,
          subtitleLoader: (_) async => _fixtureDocument,
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

Future<void> _tapAndPump(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

Future<void> _pumpUntil(
  WidgetTester tester,
  Finder finder, {
  int attempts = 40,
}) async {
  for (var i = 0; i < attempts; i++) {
    await tester.pump(const Duration(milliseconds: 50));
    if (finder.evaluate().isNotEmpty) {
      return;
    }
  }
}

void main() {
  testWidgets('library generation registers and selects the new track', (
    tester,
  ) async {
    const videoPath = '/tmp/andillo-missing-episode.mkv';
    final database = await _seedDatabase(videoPath);
    addTearDown(database.close);
    final repository = LibraryRepository(database);
    final service = _FakeAsrSubtitleService(repository);
    addTearDown(() => service.outputRoot.delete(recursive: true));
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        asrSubtitleServiceProvider.overrideWithValue(service),
      ],
    );
    addTearDown(container.dispose);

    await _pumpPlayer(
      tester,
      container: container,
      playback: const LibraryPlayback(
        episodeId: 'episode-1',
        videoPath: videoPath,
      ),
    );

    await _tapAndPump(tester, find.byTooltip('Player settings'));
    expect(find.text('Generate subtitles with Whisper'), findsOneWidget);

    await _tapAndPump(tester, find.text('Generate subtitles with Whisper'));
    expect(find.text('Generate subtitles'), findsOneWidget);

    await _tapAndPump(tester, find.widgetWithText(FilledButton, 'Generate'));
    await _pumpUntil(tester, find.text('Whisper subtitles'));

    final tracks = await repository.getTracks('episode-1');
    expect(tracks, hasLength(1));
    expect(tracks.single.isGenerated, isTrue);
    expect(tracks.single.isPrimary, isTrue);

    expect(find.text('Whisper subtitles'), findsOneWidget);
    expect(find.text('Generated subtitles with 3 lines'), findsOneWidget);
  });

  testWidgets('standalone generation loads a temporary subtitle track', (
    tester,
  ) async {
    const videoPath = '/tmp/andillo-missing-standalone.mkv';
    final database = await _seedDatabase(videoPath);
    addTearDown(database.close);
    final repository = LibraryRepository(database);
    final libraryService = _FakeAsrSubtitleService(repository);
    addTearDown(() => libraryService.outputRoot.delete(recursive: true));
    final standaloneService = _FakeAsrService();
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        asrSubtitleServiceProvider.overrideWithValue(libraryService),
        asrServiceProvider.overrideWithValue(standaloneService),
      ],
    );
    addTearDown(container.dispose);

    await _pumpPlayer(
      tester,
      container: container,
      initialVideoPath: videoPath,
    );

    await _tapAndPump(tester, find.byTooltip('Player settings'));
    expect(find.text('Generate subtitles with Whisper'), findsOneWidget);

    await _tapAndPump(tester, find.text('Generate subtitles with Whisper'));
    await _tapAndPump(tester, find.widgetWithText(FilledButton, 'Generate'));
    await _pumpUntil(tester, find.text('Whisper subtitles'));

    expect(find.text('Whisper subtitles'), findsOneWidget);
    expect(find.text('Generated subtitles with 3 lines'), findsOneWidget);
  });
}
