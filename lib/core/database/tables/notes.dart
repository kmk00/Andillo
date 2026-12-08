import 'package:andillo/core/database/tables/decks.dart';
import 'package:andillo/core/database/tables/library_episodes.dart';
import 'package:andillo/core/database/tables/library_shows.dart';
import 'package:drift/drift.dart';

@DataClassName('NoteRow')
@TableIndex(name: 'idx_notes_deck', columns: {#deckId})
@TableIndex(name: 'idx_notes_source_show', columns: {#sourceShowId})
@TableIndex(name: 'idx_notes_expression', columns: {#expression})
@TableIndex(name: 'idx_notes_created', columns: {#createdAt})
class Notes extends Table {
  TextColumn get id => text()();

  TextColumn get deckId =>
      text().references(Decks, #id, onDelete: KeyAction.cascade)();

  TextColumn get expression => text()();

  TextColumn get reading => text().nullable()();

  TextColumn get sentence => text()();

  TextColumn get sentenceFuriganaJson => text().nullable()();

  TextColumn get translation => text().nullable()();

  TextColumn get definitionJson => text().nullable()();

  TextColumn get notes => text().nullable()();

  TextColumn get cardConfigJson => text().withDefault(const Constant('{}'))();

  TextColumn get sourceShowId => text().nullable().references(
    LibraryShows,
    #id,
    onDelete: KeyAction.setNull,
  )();

  TextColumn get sourceEpisodeId => text().nullable().references(
    LibraryEpisodes,
    #id,
    onDelete: KeyAction.setNull,
  )();

  IntColumn get sourceTimestampMs => integer().nullable()();

  TextColumn get sourceTitle => text().nullable()();

  TextColumn get sourceEpisodeLabel => text().nullable()();

  TextColumn get guid => text().unique()();

  IntColumn get createdAt => integer()();

  IntColumn get updatedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
