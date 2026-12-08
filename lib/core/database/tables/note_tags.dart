import 'package:andillo/core/database/tables/notes.dart';
import 'package:andillo/core/database/tables/tags.dart';
import 'package:drift/drift.dart';

@DataClassName('NoteTagRow')
@TableIndex(name: 'idx_note_tags_tag', columns: {#tagId})
class NoteTags extends Table {
  TextColumn get noteId =>
      text().references(Notes, #id, onDelete: KeyAction.cascade)();

  TextColumn get tagId =>
      text().references(Tags, #id, onDelete: KeyAction.cascade)();

  @override
  Set<Column<Object>> get primaryKey => {noteId, tagId};
}
