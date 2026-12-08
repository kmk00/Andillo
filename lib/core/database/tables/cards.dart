import 'package:andillo/core/database/tables/notes.dart';
import 'package:drift/drift.dart';

@DataClassName('CardRow')
@TableIndex(name: 'idx_cards_note', columns: {#noteId})
@TableIndex(name: 'idx_cards_state', columns: {#state})
@TableIndex(name: 'idx_cards_type', columns: {#cardType})
@TableIndex(name: 'idx_cards_due', columns: {#dueAt})
class Cards extends Table {
  TextColumn get id => text()();

  TextColumn get noteId =>
      text().references(Notes, #id, onDelete: KeyAction.cascade)();

  TextColumn get cardType => text()();

  TextColumn get state => text().withDefault(const Constant('new'))();

  IntColumn get dueAt => integer().nullable()();

  RealColumn get stability => real().nullable()();

  RealColumn get difficulty => real().nullable()();

  IntColumn get elapsedDays => integer().withDefault(const Constant(0))();

  IntColumn get scheduledDays => integer().withDefault(const Constant(0))();

  IntColumn get stepIndex => integer().withDefault(const Constant(0))();

  IntColumn get reps => integer().withDefault(const Constant(0))();

  IntColumn get lapses => integer().withDefault(const Constant(0))();

  IntColumn get lastReviewAt => integer().nullable()();

  BoolColumn get suspended => boolean().withDefault(const Constant(false))();

  IntColumn get buriedUntil => integer().nullable()();

  IntColumn get createdAt => integer()();

  IntColumn get updatedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {noteId, cardType},
  ];
}
