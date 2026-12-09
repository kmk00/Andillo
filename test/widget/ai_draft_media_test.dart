import 'dart:io';

import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/theme/app_theme.dart';
import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/media/clip_generator.dart';
import 'package:andillo/core/media/ffmpeg_locator.dart';
import 'package:andillo/core/media/ffmpeg_runner.dart';
import 'package:andillo/core/media/media_job_service.dart';
import 'package:andillo/core/media/media_models.dart';
import 'package:andillo/core/media/media_probe.dart';
import 'package:andillo/core/media/media_repository.dart';
import 'package:andillo/core/media/media_store.dart';
import 'package:andillo/core/settings/settings_repository.dart';
import 'package:andillo/features/ai/domain/ai_models.dart';
import 'package:andillo/features/ai/presentation/ai_card_draft_dialog.dart';
import 'package:andillo/features/settings/data/preferences_repository.dart';
import 'package:andillo/features/settings/domain/app_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _RecordingMediaJobService extends MediaJobService {
  _RecordingMediaJobService(AppDatabase database, MediaStore store)
    : super(
        database,
        MediaRepository(database),
        store,
        generator: ClipGenerator(
          runner: FfmpegRunner(FfmpegLocator()),
          probe: MediaProbe(FfmpegLocator()),
        ),
        autoStart: false,
      );

  final calls =
      <
        ({
          String noteId,
          MediaJobPayload payload,
          bool audio,
          bool image,
          bool video,
          int videoHeight,
          int paddingMs,
        })
      >[];

  @override
  Future<List<String>> enqueueNote({
    required String noteId,
    required MediaJobPayload payload,
    bool includeAudio = true,
    bool includeImage = true,
    bool includeVideo = true,
    int videoHeight = 540,
    int paddingMs = 150,
  }) async {
    calls.add((
      noteId: noteId,
      payload: payload,
      audio: includeAudio,
      image: includeImage,
      video: includeVideo,
      videoHeight: videoHeight,
      paddingMs: paddingMs,
    ));
    return const ['job'];
  }
}

void main() {
  late AppDatabase database;
  late Directory mediaDirectory;
  late _RecordingMediaJobService mediaJobs;

  setUp(() async {
    database = AppDatabase.memory();
    mediaDirectory = await Directory.systemTemp.createTemp('andillo-ai-media-');
    mediaJobs = _RecordingMediaJobService(database, MediaStore(mediaDirectory));
  });

  tearDown(() async {
    await database.close();
    if (mediaDirectory.existsSync()) {
      await mediaDirectory.delete(recursive: true);
    }
  });

  Widget wrap(Widget dialog) {
    return ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        appPreferencesProvider.overrideWith(
          (ref) async =>
              const AppPreferences(videoHeight: 720, miningPaddingMs: 200),
        ),
        mediaJobServiceProvider.overrideWithValue(mediaJobs),
      ],
      child: MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AndilloTheme.dark(),
        home: Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: TextButton(
                onPressed: () => showDialog<String>(
                  context: context,
                  builder: (_) => dialog,
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
  }

  const draft = AiCardDraft(
    expression: '映画',
    reading: 'えいが',
    sentence: '昨日は映画を見ました。',
    translation: 'I watched a movie yesterday.',
    definitions: ['movie', 'film'],
  );

  testWidgets('AI draft from the player queues audio, image and video', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      wrap(
        const AiCardDraftDialog(
          draft: draft,
          playbackContext: AiPlaybackContext(
            sourcePath: '/videos/episode01.mkv',
            sentenceStartMs: 1000,
            sentenceEndMs: 4200,
            audioTrack: 2,
            sourceTitle: 'episode01.mkv',
            sourceEpisodeLabel: 'Episode 1',
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('Media'), findsOneWidget);
    expect(find.textContaining('Will generate'), findsOneWidget);
    expect(find.textContaining('Audio clip'), findsWidgets);
    expect(find.textContaining('Video clip'), findsWidgets);
    expect(find.textContaining('episode01.mkv · Episode 1'), findsOneWidget);

    final save = find.widgetWithText(FilledButton, 'Save card');
    await tester.ensureVisible(save);
    await tester.pumpAndSettle();
    await tester.tap(save);
    await tester.pumpAndSettle();

    final notes = await database.select(database.notes).get();
    expect(notes, hasLength(1));
    final note = notes.single;
    expect(note.sourceTimestampMs, 1000);
    expect(note.sourceTitle, 'episode01.mkv');
    expect(note.sourceEpisodeLabel, 'Episode 1');
    expect(note.cardConfigJson, contains('"audio":true'));
    expect(note.cardConfigJson, contains('"image":true'));
    expect(note.cardConfigJson, contains('"video":true'));
    expect(
      note.cardConfigJson,
      contains('"sourcePath":"/videos/episode01.mkv"'),
    );
    expect(note.cardConfigJson, contains('"audioTrack":2'));
    expect(note.cardConfigJson, contains('"videoHeight":720'));
    expect(note.cardConfigJson, contains('"paddingMs":200'));

    expect(mediaJobs.calls, hasLength(1));
    final call = mediaJobs.calls.single;
    expect(call.audio, isTrue);
    expect(call.image, isTrue);
    expect(call.video, isTrue);
    expect(call.payload.startMs, 1000);
    expect(call.payload.endMs, 4200);
    expect(call.payload.audioTrack, 2);
    expect(call.videoHeight, 720);
    expect(call.paddingMs, 200);
  });

  testWidgets('AI draft without playback source saves text only', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(wrap(const AiCardDraftDialog(draft: draft)));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('needs an active playback source'),
      findsOneWidget,
    );
    expect(find.byType(CheckboxListTile), findsNothing);

    final save = find.widgetWithText(FilledButton, 'Save card');
    await tester.ensureVisible(save);
    await tester.pumpAndSettle();
    await tester.tap(save);
    await tester.pumpAndSettle();

    final notes = await database.select(database.notes).get();
    expect(notes, hasLength(1));
    expect(notes.single.sourceTimestampMs, isNull);
    expect(notes.single.cardConfigJson, contains('"audio":false'));
    expect(notes.single.cardConfigJson, contains('"image":false'));
    expect(notes.single.cardConfigJson, contains('"video":false'));
    expect(mediaJobs.calls, isEmpty);
  });
}
