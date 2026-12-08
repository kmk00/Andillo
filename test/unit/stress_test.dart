import 'dart:convert';

import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/media/media_repository.dart';
import 'package:andillo/core/subtitles/parsers/srt_parser.dart';
import 'package:andillo/core/subtitles/subtitle_timeline.dart';
import 'package:andillo/features/review/data/review_repository.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('100-show library summaries stay inside the budget', () async {
    final database = AppDatabase.memory();
    addTearDown(database.close);
    final now = DateTime.now().millisecondsSinceEpoch;
    await database.batch((batch) {
      for (var show = 0; show < 100; show++) {
        batch.insert(
          database.libraryShows,
          LibraryShowsCompanion.insert(
            id: 'show-$show',
            title: 'Show $show',
            createdAt: now,
            updatedAt: now,
          ),
        );
        for (var episode = 0; episode < 12; episode++) {
          batch.insert(
            database.libraryEpisodes,
            LibraryEpisodesCompanion.insert(
              id: 'episode-$show-$episode',
              showId: 'show-$show',
              number: Value(episode + 1.0),
              videoPath: '/tmp/show-$show/episode-$episode.mkv',
              addedAt: now,
              updatedAt: now,
            ),
          );
        }
      }
    });

    final watch = Stopwatch()..start();
    final repository = ReviewRepository(database, MediaRepository(database));
    // Exercise the same aggregate queries the library and home screen use.
    final rows = await repository.getStats(now: DateTime.now());
    final summaries = await _summaries(database);
    watch.stop();
    // Benchmark output is useful in CI logs.
    // ignore: avoid_print
    print('stress library=${watch.elapsedMilliseconds}ms');
    expect(rows.cardsTotal, 0);
    expect(summaries, 100);
    expect(watch.elapsed, lessThan(const Duration(seconds: 8)));
  });

  test('large deck queue construction stays inside the budget', () async {
    final database = AppDatabase.memory();
    addTearDown(database.close);
    final now = DateTime.now();
    final nowMs = now.millisecondsSinceEpoch;
    await database
        .into(database.deckOptions)
        .insert(
          DeckOptionsCompanion.insert(
            id: 'options',
            name: 'Default',
            createdAt: nowMs,
            updatedAt: nowMs,
          ),
        );
    await database
        .into(database.decks)
        .insert(
          DecksCompanion.insert(
            id: 'deck',
            name: 'Large',
            path: 'Large',
            optionsId: 'options',
            createdAt: nowMs,
            updatedAt: nowMs,
          ),
        );
    const count = 4000;
    await database.batch((batch) {
      for (var index = 0; index < count; index++) {
        batch
          ..insert(
            database.notes,
            NotesCompanion.insert(
              id: 'note-$index',
              deckId: 'deck',
              expression: '語$index',
              sentence: 'これはテスト用の文です $index',
              definitionJson: Value(
                jsonEncode([
                  {
                    'source': 'Test',
                    'expression': '語$index',
                    'definitions': ['word $index'],
                  },
                ]),
              ),
              guid: 'guid-$index',
              createdAt: nowMs,
              updatedAt: nowMs,
            ),
          )
          ..insert(
            database.cards,
            CardsCompanion.insert(
              id: 'card-$index',
              noteId: 'note-$index',
              cardType: 'sentence_recognition',
              state: Value(index < count / 2 ? 'review' : 'new'),
              dueAt: Value(index < count / 2 ? nowMs - 1000 : null),
              createdAt: nowMs,
              updatedAt: nowMs,
            ),
          );
      }
    });

    final watch = Stopwatch()..start();
    final reviews = ReviewRepository(database, MediaRepository(database));
    final queue = await reviews.buildQueue(now: now);
    final browse = await reviews.browseCards(deckId: 'deck');
    final stats = await reviews.getStats(now: now);
    watch.stop();
    // Benchmark output is useful in CI logs.
    // ignore: avoid_print
    print(
      'stress deck=${watch.elapsedMilliseconds}ms '
      'queue=${queue.items.length} browse=${browse.length}',
    );
    expect(queue.items.length, lessThanOrEqualTo(220));
    expect(browse, hasLength(500));
    expect(stats.cardsTotal, count);
    expect(watch.elapsed, lessThan(const Duration(seconds: 12)));
  });

  test('30-minute subtitle timeline handles 5000 lines', () {
    final buffer = StringBuffer();
    const lines = 5000;
    for (var index = 0; index < lines; index++) {
      final start = index * 360;
      final end = start + 320;
      buffer
        ..writeln(index + 1)
        ..writeln('${_stamp(start)} --> ${_stamp(end)}')
        ..writeln('字幕 $index')
        ..writeln();
    }
    final watch = Stopwatch()..start();
    final document = SrtParser.parse(buffer.toString());
    final timeline = SubtitleTimeline(document.lines);
    final active = timeline.activeAt(1800 * 1000);
    final next = timeline.upcomingAt(1800 * 1000);
    watch.stop();
    // Benchmark output is useful in CI logs.
    // ignore: avoid_print
    print('stress subtitles=${watch.elapsedMilliseconds}ms');
    expect(document.lines, hasLength(lines));
    expect(active, isNotNull);
    expect(next, isNotEmpty);
    expect(watch.elapsed, lessThan(const Duration(seconds: 2)));
  });
}

Future<int> _summaries(AppDatabase database) async {
  final rows = await database
      .customSelect(
        'SELECT show_id, COUNT(*) AS count FROM library_episodes GROUP BY show_id',
      )
      .get();
  return rows.length;
}

String _stamp(int seconds) {
  final hours = (seconds ~/ 3600).toString().padLeft(2, '0');
  final minutes = ((seconds % 3600) ~/ 60).toString().padLeft(2, '0');
  final secs = (seconds % 60).toString().padLeft(2, '0');
  return '$hours:$minutes:$secs,000';
}
