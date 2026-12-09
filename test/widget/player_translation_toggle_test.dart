import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/theme/app_theme.dart';
import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/settings/secret_store.dart';
import 'package:andillo/core/settings/settings_repository.dart';
import 'package:andillo/core/subtitles/models.dart';
import 'package:andillo/features/ai/data/ai_profile_repository.dart';
import 'package:andillo/features/ai/domain/ai_models.dart';
import 'package:andillo/features/library/domain/library_models.dart';
import 'package:andillo/features/player/presentation/player_spike_screen.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _primaryPath = '/tmp/andillo-primary.srt';
const _translationPath = '/tmp/andillo-translation.srt';
const _primaryText = 'これはテストです';
const _translationText = 'This is a test';

SubtitleDocument _document(String text) {
  return SubtitleDocument(
    format: SubtitleFormat.srt,
    lines: [
      SubtitleLine(
        index: 0,
        startMs: 0,
        endMs: 600000,
        text: text,
        rawText: text,
      ),
    ],
  );
}

Future<void> _pumpPlayer(
  WidgetTester tester, {
  required bool withTranslation,
  bool seedAiProfile = false,
}) async {
  final database = AppDatabase.memory();
  addTearDown(database.close);
  tester.view.physicalSize = const Size(1400, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final overrides = [
    appDatabaseProvider.overrideWithValue(database),
    secretStoreProvider.overrideWithValue(MemorySecretStore()),
  ];
  if (seedAiProfile) {
    await tester.runAsync(() async {
      final container = ProviderContainer(overrides: overrides);
      try {
        await container
            .read(aiProfileRepositoryProvider)
            .save(
              name: 'Test',
              provider: AiProvider.ollama,
              baseUrl: 'http://localhost:11434/v1',
              model: 'llama3',
            );
      } finally {
        container.dispose();
      }
    });
  }
  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: MaterialApp(
        locale: const Locale('en'),
        theme: AndilloTheme.dark(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: PlayerSpikeScreen(
          playback: const LibraryPlayback(
            episodeId: 'episode-1',
            videoPath: '/tmp/andillo-missing-video.mkv',
            subtitlePath: _primaryPath,
            showTitle: 'Test show',
            number: 1,
          ),
          initialTranslationPath: withTranslation ? _translationPath : null,
          subtitleLoader: (path) async => _document(
            path == _translationPath ? _translationText : _primaryText,
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 60));
}

void main() {
  testWidgets('T hides and restores only the translation subtitle', (
    tester,
  ) async {
    await _pumpPlayer(tester, withTranslation: true);
    expect(find.text(_primaryText), findsOneWidget);
    expect(find.text(_translationText), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.keyT);
    await tester.pump();

    expect(find.text(_translationText), findsNothing);
    expect(find.text(_primaryText), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.keyT);
    await tester.pump();

    expect(find.text(_translationText), findsOneWidget);
    expect(find.text(_primaryText), findsOneWidget);
  });

  testWidgets('T is a no-op when no translation track is loaded', (
    tester,
  ) async {
    await _pumpPlayer(tester, withTranslation: false);
    expect(find.text(_primaryText), findsOneWidget);
    expect(find.text(_translationText), findsNothing);

    await tester.sendKeyEvent(LogicalKeyboardKey.keyT);
    await tester.pump();

    expect(find.text(_primaryText), findsOneWidget);
    expect(find.text(_translationText), findsNothing);
  });

  testWidgets('T does not toggle while the AI question field is focused', (
    tester,
  ) async {
    await _pumpPlayer(tester, withTranslation: true, seedAiProfile: true);
    expect(find.text(_translationText), findsOneWidget);

    await tester.tap(find.byTooltip('AI tutor'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byType(TextField));
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.keyT);
    await tester.pump();

    expect(find.text(_translationText), findsOneWidget);
  });

  testWidgets('shortcut help lists the translation toggle', (tester) async {
    await _pumpPlayer(tester, withTranslation: true);

    await tester.tap(find.byTooltip('Player shortcuts'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('T'), findsOneWidget);
    expect(find.text('Show / hide translation subtitles'), findsOneWidget);
  });
}
