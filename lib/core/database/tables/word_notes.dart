import 'package:drift/drift.dart';

@DataClassName('WordNoteRow')
@TableIndex(name: 'idx_word_notes_expression', columns: {#expression})
@TableIndex(name: 'idx_word_notes_lookup', columns: {#expression, #reading})
class WordNotes extends Table {
  TextColumn get id => text()();

  TextColumn get expression => text()();

  TextColumn get reading => text().nullable()();

  TextColumn get dictionarySource => text().nullable()();

  TextColumn get title => text().nullable()();

  TextColumn get body => text()();

  TextColumn get origin => text().withDefault(const Constant('manual'))();

  TextColumn get aiAction => text().nullable()();

  TextColumn get aiProfileId => text().nullable()();

  TextColumn get aiContext => text().nullable()();

  IntColumn get createdAt => integer()();

  IntColumn get updatedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
