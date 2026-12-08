import 'package:andillo/core/database/tables/subtitle_tracks.dart';
import 'package:drift/drift.dart';

@DataClassName('SubtitleLineRow')
@TableIndex(
  name: 'idx_subtitle_lines_track_start',
  columns: {#trackId, #startMs},
)
@TableIndex(
  name: 'idx_subtitle_lines_track_line',
  columns: {#trackId, #lineIndex},
  unique: true,
)
class SubtitleLines extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get trackId =>
      text().references(SubtitleTracks, #id, onDelete: KeyAction.cascade)();

  IntColumn get lineIndex => integer()();

  IntColumn get startMs => integer()();

  IntColumn get endMs => integer()();

  TextColumn get lineText => text().named('text')();

  TextColumn get rawText => text()();

  TextColumn get style => text().nullable()();

  BoolColumn get isSign => boolean().withDefault(const Constant(false))();

  TextColumn get translation => text().nullable()();

  TextColumn get metaJson => text().nullable()();
}
