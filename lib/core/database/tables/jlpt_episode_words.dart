import 'package:andillo/core/database/tables/library_episodes.dart';
import 'package:drift/drift.dart';

@DataClassName('JlptEpisodeWordRow')
@TableIndex(name: 'idx_jlpt_words_episode', columns: {#episodeId})
@TableIndex(name: 'idx_jlpt_words_level', columns: {#level})
class JlptEpisodeWords extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get episodeId =>
      text().references(LibraryEpisodes, #id, onDelete: KeyAction.cascade)();

  TextColumn get expression => text()();

  TextColumn get reading => text().nullable()();

  /// 1 = N5 … 5 = N1. Null means the word has no JLPT tag.
  IntColumn get level => integer().nullable()();

  IntColumn get occurrences => integer().withDefault(const Constant(1))();

  TextColumn get exampleSentence => text().nullable()();

  TextColumn get exampleSurface => text().nullable()();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {episodeId, expression},
  ];
}
