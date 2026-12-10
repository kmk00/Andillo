import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/theme/app_theme.dart';
import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/dictionary/dictionary_repository.dart';
import 'package:andillo/core/dictionary/models.dart';
import 'package:andillo/core/settings/settings_repository.dart';
import 'package:andillo/core/subtitles/models.dart';
import 'package:andillo/features/jlpt/data/jlpt_repository.dart';
import 'package:andillo/features/jlpt/data/jlpt_stats_service.dart';
import 'package:andillo/features/jlpt/domain/jlpt_models.dart';
import 'package:andillo/features/jlpt/presentation/jlpt_screen.dart';
import 'package:andillo/features/library/data/library_repository.dart';
import 'package:andillo/features/library/domain/library_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late AppDatabase database;
  late JlptStatsService service;
  final now = DateTime(2026, 12, 10, 12);

  setUp(() async {
    database = AppDatabase.memory();
    final library = LibraryRepository(database);
    final jlpt = JlptRepository(database);
    service = JlptStatsService(library, jlpt, (text) async => _annotate(text));
    await library.upsertShow(
      Show(id: 'show-1', title: 'Frieren', createdAt: now, updatedAt: now),
    );
    await library.upsertEpisode(
      Episode(
        id: 'ep-1',
        showId: 'show-1',
        number: 1,
        title: 'The Journey Begins',
        videoPath: '/tmp/ep1.mkv',
        addedAt: now,
        updatedAt: now,
      ),
    );
    final track = SubtitleTrack(
      id: 'track-1',
      episodeId: 'ep-1',
      format: SubtitleFormat.srt,
      path: '/tmp/ep1.srt',
      isPrimary: true,
      createdAt: now,
    );
    await library.upsertTrack(track);
    await library.replaceLines(track.id, const [
      SubtitleLine(
        index: 0,
        startMs: 0,
        endMs: 1000,
        text: '猫と映画。',
        rawText: '猫と映画。',
      ),
      SubtitleLine(
        index: 1,
        startMs: 1000,
        endMs: 2000,
        text: '日本語を勉強する。',
        rawText: '日本語を勉強する。',
      ),
    ]);
    await DictionaryRepository(database)
        .markKnown(expression: '猫', reading: 'ねこ');
  });

  tearDown(() async {
    await database.close();
  });

  Widget wrap() {
    return ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        jlptStatsServiceProvider.overrideWith((ref) async => service),
      ],
      child: MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AndilloTheme.dark(),
        home: const JlptScreen(showId: 'show-1'),
      ),
    );
  }

  testWidgets('shows coverage, levels and filters the word list', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(wrap());
    await tester.pumpAndSettle();

    expect(find.text('JLPT'), findsWidgets);
    expect(find.textContaining('Unique words'), findsOneWidget);
    expect(find.text('Vocabulary by JLPT level'), findsOneWidget);
    expect(find.text('Words'), findsOneWidget);
    expect(find.text('猫'), findsOneWidget);

    await tester.tap(find.text('Known').first);
    await tester.pumpAndSettle();
    expect(find.text('猫'), findsOneWidget);

    await tester.tap(find.text('Unknown').first);
    await tester.pumpAndSettle();
    expect(find.text('猫'), findsNothing);

    await tester.tap(find.text('Unknown').first);
    await tester.pumpAndSettle();
    expect(find.text('猫'), findsOneWidget);
  });

  testWidgets('opens the exam setup dialog', (tester) async {
    tester.view.physicalSize = const Size(1400, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(wrap());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Generate JLPT exam'));
    await tester.pumpAndSettle();
    expect(find.text('Generate exam'), findsOneWidget);
    expect(find.text('JLPT level'), findsOneWidget);
    expect(find.text('Question types'), findsOneWidget);
  });
}

AnnotatedLine _annotate(String text) {
  const words = <String, ({String reading, JlptLevel level})>{
    '猫': (reading: 'ねこ', level: JlptLevel.n5),
    '映画': (reading: 'えいが', level: JlptLevel.n4),
    '日本語': (reading: 'にほんご', level: JlptLevel.n3),
    '勉強': (reading: 'べんきょう', level: JlptLevel.n4),
  };
  final tokens = <AnnotatedToken>[];
  for (final entry in words.entries) {
    final index = text.indexOf(entry.key);
    if (index < 0) {
      continue;
    }
    tokens.add(
      AnnotatedToken(
        text: entry.key,
        start: index,
        end: index + entry.key.length,
        match: DictionaryMatch(
          surface: entry.key,
          matchedForm: entry.key,
          start: index,
          end: index + entry.key.length,
          entries: [
            DictionaryEntry(
              sourceId: 'test',
              sourceName: 'Test',
              expression: entry.key,
              reading: entry.value.reading,
              definitions: const [],
              tags: ['jlpt-${entry.value.level.label.toLowerCase()}'],
            ),
          ],
          reasons: const [],
          isKnown: false,
          reading: entry.value.reading,
        ),
      ),
    );
  }
  tokens.sort((a, b) => a.start.compareTo(b.start));
  return AnnotatedLine(text: text, tokens: tokens);
}
