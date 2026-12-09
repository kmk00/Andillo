import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/theme/app_theme.dart';
import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/settings/settings_repository.dart';
import 'package:andillo/features/library/domain/library_models.dart';
import 'package:andillo/features/player/presentation/player_spike_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _pumpPlayer(
  WidgetTester tester, {
  LibraryPlayback? playback,
  String? initialVideoPath,
}) async {
  final database = AppDatabase.memory();
  addTearDown(database.close);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [appDatabaseProvider.overrideWithValue(database)],
      child: MaterialApp(
        theme: AndilloTheme.dark(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: PlayerSpikeScreen(
          playback: playback,
          initialVideoPath: initialVideoPath,
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
}

void main() {
  testWidgets('library-bound player hides Open video in app bar and controls', (
    tester,
  ) async {
    await _pumpPlayer(
      tester,
      playback: const LibraryPlayback(
        episodeId: 'episode-1',
        videoPath: '/tmp/andillo-missing-bound-episode.mkv',
        showTitle: 'Test show',
        number: 1,
      ),
    );

    expect(find.byTooltip('Open video'), findsNothing);
    expect(find.text('Open video'), findsNothing);
    expect(find.byType(PlayerSpikeScreen), findsOneWidget);
  });

  testWidgets('standalone player keeps Open video in the empty state', (
    tester,
  ) async {
    await _pumpPlayer(tester);

    expect(find.text('Open video'), findsOneWidget);
    expect(find.byTooltip('Open video'), findsOneWidget);
  });

  testWidgets('standalone player keeps Open video in the bottom controls', (
    tester,
  ) async {
    await _pumpPlayer(
      tester,
      initialVideoPath: '/tmp/andillo-missing-standalone-video.mkv',
    );

    // App bar action plus bottom control.
    expect(find.byTooltip('Open video'), findsNWidgets(2));
  });
}
