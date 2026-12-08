import 'package:andillo/core/database/tables/media_assets.dart';
import 'package:andillo/core/database/tables/notes.dart';
import 'package:drift/drift.dart';

@DataClassName('NoteMediaRow')
@TableIndex(name: 'idx_note_media_media', columns: {#mediaId})
class NoteMedia extends Table {
  TextColumn get noteId =>
      text().references(Notes, #id, onDelete: KeyAction.cascade)();

  TextColumn get mediaId =>
      text().references(MediaAssets, #id, onDelete: KeyAction.restrict)();

  TextColumn get role => text()();

  IntColumn get createdAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {noteId, role};
}
