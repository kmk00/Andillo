import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/theme/app_theme.dart';
import 'package:andillo/core/asr/asr_models.dart';
import 'package:andillo/features/player/presentation/player_spike_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _pumpSettings(
  WidgetTester tester, {
  required bool showGenerateSubtitles,
  bool asrChecking = false,
  AsrAvailability? asrAvailability,
  VoidCallback? onGenerate,
  VoidCallback? onOpenSettings,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AndilloTheme.dark(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () {
                showDialog<void>(
                  context: context,
                  builder: (context) => PlayerSettingsDialog(
                    path: '/tmp/video.mkv',
                    audioTracks: const [],
                    selectedAudioId: null,
                    onAudioChanged: (_) {},
                    videoParams: null,
                    hwdecCurrent: null,
                    videoCodec: null,
                    audioCodec: null,
                    subtitleCount: 0,
                    embeddedSubtitles: const [],
                    selectedEmbeddedSubtitleIndex: null,
                    externalSubtitleName: null,
                    subtitleBusy: false,
                    onSubtitleSelected: (_) async {},
                    onPickSubtitle: () async {},
                    showGenerateSubtitles: showGenerateSubtitles,
                    asrChecking: asrChecking,
                    asrAvailability: asrAvailability,
                    onGenerateSubtitles: onGenerate ?? () {},
                    onOpenAsrSettings: onOpenSettings ?? () {},
                    l10n: AppLocalizations.of(context),
                  ),
                );
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

void main() {
  testWidgets('shows Generate subtitles with Whisper when no track exists', (
    tester,
  ) async {
    var generated = 0;
    await _pumpSettings(
      tester,
      showGenerateSubtitles: true,
      asrAvailability: const AsrAvailability(
        available: true,
        executable: '/usr/bin/whisper-cli',
        modelPath: '/models/ggml-large-v3.bin',
      ),
      onGenerate: () => generated++,
    );

    expect(find.text('Generate subtitles with Whisper'), findsOneWidget);
    await tester.tap(find.text('Generate subtitles with Whisper'));
    await tester.pump();
    expect(generated, 1);
  });

  testWidgets('hides the generation action when a usable track exists', (
    tester,
  ) async {
    await _pumpSettings(tester, showGenerateSubtitles: false);

    expect(find.text('Generate subtitles with Whisper'), findsNothing);
  });

  testWidgets('shows the not-installed state with a settings link', (
    tester,
  ) async {
    var openedSettings = 0;
    await _pumpSettings(
      tester,
      showGenerateSubtitles: true,
      asrAvailability: const AsrAvailability(
        available: false,
        reason: 'Whisper CLI not found',
      ),
      onOpenSettings: () => openedSettings++,
    );

    expect(find.text('Generate subtitles with Whisper'), findsNothing);
    expect(find.textContaining('Whisper CLI not found'), findsOneWidget);
    expect(find.text('Open subtitle settings'), findsOneWidget);

    await tester.tap(find.text('Open subtitle settings'));
    await tester.pump();
    expect(openedSettings, 1);
  });

  testWidgets('shows checking progress while availability is resolved', (
    tester,
  ) async {
    await _pumpSettings(tester, showGenerateSubtitles: true, asrChecking: true);

    expect(find.text('Checking Whisper installation…'), findsOneWidget);
    expect(find.text('Generate subtitles with Whisper'), findsNothing);
  });
}
