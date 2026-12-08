import 'package:andillo/core/database/tables/library_episodes.dart';
import 'package:drift/drift.dart';

@DataClassName('SubtitleTrackRow')
@TableIndex(name: 'idx_subtitle_tracks_episode', columns: {#episodeId})
class SubtitleTracks extends Table {
  TextColumn get id => text()();

  TextColumn get episodeId =>
      text().references(LibraryEpisodes, #id, onDelete: KeyAction.cascade)();

  TextColumn get language => text().withDefault(const Constant('ja'))();

  TextColumn get format => text()();

  TextColumn get path => text()();

  IntColumn get offsetMs => integer().withDefault(const Constant(0))();

  BoolColumn get isPrimary => boolean().withDefault(const Constant(false))();

  TextColumn get encoding => text().withDefault(const Constant('utf8'))();

  /// JSON metadata for generated tracks (origin, provider, model, language).
  TextColumn get metaJson => text().nullable()();

  IntColumn get createdAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
