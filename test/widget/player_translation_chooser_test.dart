import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/theme/app_theme.dart';
import 'package:andillo/core/media/media_probe.dart';
import 'package:andillo/features/player/presentation/translation_subtitle_chooser.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _englishText = MediaStreamInfo(
  index: 3,
  type: 'subtitle',
  codec: 'subrip',
  language: 'eng',
  title: 'English text',
);

const _japaneseText = MediaStreamInfo(
  index: 4,
  type: 'subtitle',
  codec: 'ass',
  language: 'jpn',
  title: 'Japanese text',
);

const _bitmapTrack = MediaStreamInfo(
  index: 5,
  type: 'subtitle',
  codec: 'hdmv_pgs_subtitle',
  language: 'eng',
  title: 'Bitmap track',
);

Future<void> _pumpChooser(
  WidgetTester tester, {
  required List<MediaStreamInfo> tracks,
  int? primaryIndex,
  Future<void> Function()? onPickExternal,
  Future<void> Function(MediaStreamInfo)? onSelectEmbedded,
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
                  builder: (context) => TranslationSubtitleChooserDialog(
                    embeddedTracks: tracks,
                    primaryTrackIndex: primaryIndex,
                    onPickExternal: onPickExternal ?? () async {},
                    onSelectEmbedded: onSelectEmbedded ?? (_) async {},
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
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('lists external and embedded text tracks, hides bitmap tracks', (
    tester,
  ) async {
    await _pumpChooser(
      tester,
      tracks: const [_englishText, _japaneseText, _bitmapTrack],
    );

    expect(find.text('External file…'), findsOneWidget);
    expect(find.textContaining('English text'), findsOneWidget);
    expect(find.textContaining('Japanese text'), findsOneWidget);
    expect(find.textContaining('Bitmap track'), findsNothing);
    expect(find.textContaining('hdmv_pgs_subtitle'), findsNothing);
  });

  testWidgets('selecting an embedded track returns it to the caller', (
    tester,
  ) async {
    MediaStreamInfo? selected;
    await _pumpChooser(
      tester,
      tracks: const [_englishText, _japaneseText],
      onSelectEmbedded: (track) async => selected = track,
    );

    await tester.tap(find.textContaining('English text'));
    await tester.pumpAndSettle();

    expect(selected?.index, _englishText.index);
    expect(find.byType(TranslationSubtitleChooserDialog), findsNothing);
  });

  testWidgets('primary track is disabled and explains the conflict', (
    tester,
  ) async {
    MediaStreamInfo? selected;
    await _pumpChooser(
      tester,
      tracks: const [_englishText, _japaneseText],
      primaryIndex: _englishText.index,
      onSelectEmbedded: (track) async => selected = track,
    );

    expect(
      find.text('This track is already the primary subtitle track.'),
      findsOneWidget,
    );
    final tile = tester.widget<ListTile>(
      find.ancestor(
        of: find.textContaining('English text'),
        matching: find.byType(ListTile),
      ),
    );
    expect(tile.enabled, isFalse);

    await tester.tap(find.textContaining('English text'));
    await tester.pumpAndSettle();
    expect(selected, isNull);
  });

  testWidgets(
    'shows an error and keeps the chooser open when extraction fails',
    (tester) async {
      await _pumpChooser(
        tester,
        tracks: const [_englishText],
        onSelectEmbedded: (_) async => throw StateError('ffmpeg failed'),
      );

      await tester.tap(find.textContaining('English text'));
      await tester.pumpAndSettle();

      expect(
        find.textContaining('Could not load the translation subtitle'),
        findsOneWidget,
      );
      expect(find.byType(TranslationSubtitleChooserDialog), findsOneWidget);
    },
  );

  testWidgets('explains when no embedded text tracks exist', (tester) async {
    await _pumpChooser(tester, tracks: const [_bitmapTrack]);

    expect(find.text('External file…'), findsOneWidget);
    expect(
      find.textContaining('No embedded text tracks were found'),
      findsOneWidget,
    );
  });
}
