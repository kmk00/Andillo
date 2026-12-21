import 'dart:io';

import 'package:andillo/app/app.dart';
import 'package:andillo/app/locale_provider.dart';
import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/media/clip_generator.dart';
import 'package:andillo/core/media/ffmpeg_locator.dart';
import 'package:andillo/core/media/ffmpeg_runner.dart';
import 'package:andillo/core/media/media_job_service.dart';
import 'package:andillo/core/media/media_probe.dart';
import 'package:andillo/core/media/media_repository.dart';
import 'package:andillo/core/media/media_store.dart';
import 'package:andillo/core/settings/settings_repository.dart';
import 'package:andillo/features/onboarding/data/onboarding_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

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

  int resumeCalls = 0;

  @override
  Future<void> resume() async {
    resumeCalls++;
  }
}

void main() {
  testWidgets('resumes interrupted media jobs when the app starts', (
    tester,
  ) async {
    final directory = Directory.systemTemp.createTempSync('andillo-startup-');
    final database = AppDatabase.memory();
    addTearDown(() async {
      await database.close();
      if (directory.existsSync()) {
        directory.deleteSync(recursive: true);
      }
    });
    await SettingsRepository(database)
        .setBool(OnboardingRepository.completedKey, value: true);
    final service = _RecordingMediaJobService(database, MediaStore(directory));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          databaseFilePathProvider.overrideWithValue(
            '${directory.path}/andillo.sqlite',
          ),
          initialLocaleProvider.overrideWithValue(null),
          mediaJobServiceProvider.overrideWithValue(service),
        ],
        child: const AndilloApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(service.resumeCalls, 1);
  });
}
