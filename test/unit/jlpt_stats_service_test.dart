import 'dart:io';

import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/dictionary/dictionary_repository.dart';
import 'package:andillo/core/dictionary/models.dart';
import 'package:andillo/core/subtitles/models.dart';
import 'package:andillo/features/jlpt/data/jlpt_repository.dart';
import 'package:andillo/features/jlpt/data/jlpt_stats_service.dart';
import 'package:andillo/features/jlpt/domain/jlpt_models.dart';
import 'package:andillo/features/library/data/library_repository.dart';
import 'package:andillo/features/library/domain/library_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  late AppDatabase database;
  late LibraryRepository library;
  late JlptRepository jlpt;
  late JlptStatsService service;
  late int annotateCalls;
  final now = DateTime(2026, 12, 10, 12);

  setUp(() async {
    database = AppDatabase.memory();
    library = LibraryRepository(database);
    jlpt = JlptRepository(database);
    annotateCalls = 0;
    service = JlptStatsService(library, jlpt, (text) async {
      annotateCalls++;
      return _annotate(text);
    });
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
        text: '猫と猫が好き。',
        rawText: '猫と猫が好き。',
      ),
      SubtitleLine(
        index: 1,
        startMs: 1000,
        endMs: 2000,
        text: '映画を見た。',
        rawText: '映画を見た。',
      ),
      SubtitleLine(
        index: 2,
        startMs: 2000,
        endMs: 3000,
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

  test('analyzes an episode, counts words and persists the results', () async {
    final stats = await service.analyzeEpisode('ep-1');
    expect(stats.scopeType, JlptScopeType.episode);
    expect(stats.totalUnique, 5);
    expect(stats.knownUnique, 1);
    expect(stats.totalOccurrences, 6);
    expect(stats.breakdown(JlptLevel.n5).uniqueWords, 1);
    expect(stats.breakdown(JlptLevel.n5).occurrences, 2);
    expect(stats.breakdown(JlptLevel.n5).knownWords, 1);
    expect(stats.breakdown(JlptLevel.n4).uniqueWords, 3);
    expect(stats.breakdown(JlptLevel.n3).uniqueWords, 1);
    expect(stats.difficultyScore, inInclusiveRange(1, 5));

    final stored = await jlpt.getEpisodeStats('ep-1');
    expect(stored, isNotNull);
    expect(stored!.totalUnique, 5);
    final words = await jlpt.getEpisodeWords('ep-1');
    expect(words, hasLength(5));
    final cat = words.firstWhere((word) => word.expression == '猫');
    expect(cat.occurrences, 2);
    expect(cat.known, isTrue);
    expect(cat.exampleSentence, '猫と猫が好き。');
    expect(cat.exampleSurface, '猫');
  });

  test('reuses cached episode stats without re-annotating', () async {
    await service.analyzeEpisode('ep-1');
    expect(annotateCalls, 3);
    await service.analyzeEpisode('ep-1');
    expect(annotateCalls, 3);
    await service.analyzeEpisode('ep-1', refresh: true);
    expect(annotateCalls, 6);
  });

  test('aggregates a show from episode statistics', () async {
    final episodeStats = await service.analyzeEpisode('ep-1');
    final showStats = await service.analyzeShow('show-1');
    expect(showStats.scopeType, JlptScopeType.show);
    expect(showStats.totalUnique, episodeStats.totalUnique);
    expect(showStats.totalOccurrences, episodeStats.totalOccurrences);
    expect(showStats.episodeCount, 1);
    final stored = await jlpt.getShowStats('show-1');
    expect(stored, isNotNull);
    expect(stored!.knownUnique, 1);
    final words = await jlpt.getShowWords('show-1');
    expect(words, hasLength(5));
    expect(words.firstWhere((word) => word.expression == '猫').occurrences, 2);
  });

  test('parses an external subtitle file before analysis', () async {
    final directory = await Directory.systemTemp.createTemp('andillo-jlpt-');
    addTearDown(() async {
      if (directory.existsSync()) {
        await directory.delete(recursive: true);
      }
    });
    final subtitle = File(p.join(directory.path, 'ep3.srt'));
    await subtitle.writeAsString(
      '1\n'
      '00:00:01,000 --> 00:00:03,000\n'
      '猫と映画。\n'
      '\n'
      '2\n'
      '00:00:04,000 --> 00:00:06,000\n'
      '日本語を勉強する。\n',
    );
    await library.upsertEpisode(
      Episode(
        id: 'ep-3',
        showId: 'show-1',
        number: 3,
        videoPath: '/tmp/ep3.mkv',
        addedAt: now,
        updatedAt: now,
      ),
    );
    await library.upsertTrack(
      SubtitleTrack(
        id: 'track-3',
        episodeId: 'ep-3',
        format: SubtitleFormat.srt,
        path: subtitle.path,
        isPrimary: true,
        createdAt: now,
      ),
    );

    expect(await library.getLines('track-3'), isEmpty);
    final stats = await service.analyzeEpisode('ep-3');
    expect(stats.totalUnique, greaterThan(0));
    expect(await library.getLines('track-3'), isNotEmpty);
  });

  test('reports missing subtitles explicitly', () async {
    await library.upsertEpisode(
      Episode(
        id: 'ep-2',
        showId: 'show-1',
        number: 2,
        videoPath: '/tmp/ep2.mkv',
        addedAt: now,
        updatedAt: now,
      ),
    );
    await expectLater(
      service.analyzeEpisode('ep-2'),
      throwsA(isA<JlptNoSubtitlesException>()),
    );
  });
}

AnnotatedLine _annotate(String text) {
  const words = <String, ({String reading, JlptLevel level})>{
    '猫': (reading: 'ねこ', level: JlptLevel.n5),
    '映画': (reading: 'えいが', level: JlptLevel.n4),
    '見た': (reading: 'みた', level: JlptLevel.n4),
    '日本語': (reading: 'にほんご', level: JlptLevel.n3),
    '勉強': (reading: 'べんきょう', level: JlptLevel.n4),
  };
  final tokens = <AnnotatedToken>[];
  for (final entry in words.entries) {
    var index = text.indexOf(entry.key);
    while (index >= 0) {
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
      index = text.indexOf(entry.key, index + entry.key.length);
    }
  }
  tokens.sort((a, b) => a.start.compareTo(b.start));
  return AnnotatedLine(text: text, tokens: tokens);
}
