import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/theme/app_theme.dart';
import 'package:andillo/core/playback/unknown_word_heatmap.dart';
import 'package:andillo/features/player/presentation/unknown_heatmap_strip.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const heatmap = UnknownWordHeatmap(
    startMs: 0,
    endMs: 3000,
    bucketMs: 1000,
    lineStats: [],
    buckets: [
      UnknownHeatmapBucket(
        startMs: 0,
        endMs: 1000,
        trackedWords: 2,
        unknownWords: 0,
      ),
      UnknownHeatmapBucket(
        startMs: 1000,
        endMs: 2000,
        trackedWords: 2,
        unknownWords: 1,
      ),
      UnknownHeatmapBucket(
        startMs: 2000,
        endMs: 3000,
        trackedWords: 3,
        unknownWords: 3,
      ),
    ],
    totalWords: 7,
    unknownWords: 4,
  );

  const suggestion = IPlusOneSuggestion(
    lineIndex: 2,
    startMs: 2000,
    endMs: 3000,
    text: 'これはテストです。',
    trackedWords: 3,
    unknownWords: 1,
  );

  Widget wrap(Widget child) {
    return MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: AndilloTheme.dark(),
      home: Scaffold(body: child),
    );
  }

  Future<void> useDesktop(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1100, 500);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets('renders the heatmap, summary and i+1 suggestion', (
    tester,
  ) async {
    await useDesktop(tester);
    await tester.pumpWidget(
      wrap(
        UnknownHeatmapStrip(
          heatmap: heatmap,
          suggestion: suggestion,
          positionMs: 1500,
          loading: false,
          hasDictionary: true,
          failed: false,
          onSeekMs: (_) {},
        ),
      ),
    );

    expect(find.text('Unknown words'), findsOneWidget);
    expect(find.text('4 of 7 words unknown'), findsOneWidget);
    expect(find.textContaining('i+1 line'), findsOneWidget);
    expect(find.textContaining('これはテストです。'), findsOneWidget);
    expect(find.byKey(const ValueKey('heatmap-bucket-2')), findsOneWidget);
  });

  testWidgets('clicking a bucket seeks inside that bucket', (tester) async {
    await useDesktop(tester);
    final seeks = <int>[];
    await tester.pumpWidget(
      wrap(
        UnknownHeatmapStrip(
          heatmap: heatmap,
          suggestion: null,
          positionMs: 0,
          loading: false,
          hasDictionary: true,
          failed: false,
          onSeekMs: seeks.add,
        ),
      ),
    );

    await tester.tap(find.byKey(const ValueKey('heatmap-bucket-0')));

    expect(seeks, hasLength(1));
    expect(seeks.single, inInclusiveRange(0, 1000));
  });

  testWidgets('clicking the i+1 suggestion seeks to its line start', (
    tester,
  ) async {
    await useDesktop(tester);
    final seeks = <int>[];
    await tester.pumpWidget(
      wrap(
        UnknownHeatmapStrip(
          heatmap: heatmap,
          suggestion: suggestion,
          positionMs: 0,
          loading: false,
          hasDictionary: true,
          failed: false,
          onSeekMs: seeks.add,
        ),
      ),
    );

    await tester.tap(find.textContaining('i+1 line'));

    expect(seeks, [2000]);
  });

  testWidgets('shows loading, no-dictionary, unavailable and failure states', (
    tester,
  ) async {
    await useDesktop(tester);
    final states = <Widget>[
      UnknownHeatmapStrip(
        heatmap: null,
        suggestion: null,
        positionMs: 0,
        loading: true,
        hasDictionary: false,
        failed: false,
        onSeekMs: (_) {},
      ),
      UnknownHeatmapStrip(
        heatmap: null,
        suggestion: null,
        positionMs: 0,
        loading: false,
        hasDictionary: false,
        failed: false,
        onSeekMs: (_) {},
      ),
      UnknownHeatmapStrip(
        heatmap: const UnknownWordHeatmap(
          startMs: 0,
          endMs: 1000,
          bucketMs: 1000,
          lineStats: [],
          buckets: [],
          totalWords: 0,
          unknownWords: 0,
        ),
        suggestion: null,
        positionMs: 0,
        loading: false,
        hasDictionary: true,
        failed: false,
        onSeekMs: (_) {},
      ),
      UnknownHeatmapStrip(
        heatmap: null,
        suggestion: null,
        positionMs: 0,
        loading: false,
        hasDictionary: true,
        failed: true,
        onSeekMs: (_) {},
      ),
    ];
    const expected = [
      'Analyzing subtitles…',
      'Install a dictionary to see unknown words in this episode.',
      'No dictionary matches in this subtitle track.',
      'Could not analyze this subtitle track.',
    ];

    for (var index = 0; index < states.length; index++) {
      await tester.pumpWidget(wrap(states[index]));
      expect(find.text(expected[index]), findsOneWidget);
    }
  });
}
