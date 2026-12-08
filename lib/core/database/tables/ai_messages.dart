import 'package:andillo/core/database/tables/ai_threads.dart';
import 'package:drift/drift.dart';

@DataClassName('AiMessageRow')
@TableIndex(name: 'idx_ai_messages_thread', columns: {#threadId, #createdAt})
class AiMessages extends Table {
  TextColumn get id => text()();

  TextColumn get threadId =>
      text().references(AiThreads, #id, onDelete: KeyAction.cascade)();

  TextColumn get role => text()();

  TextColumn get content => text()();

  TextColumn get model => text().nullable()();

  TextColumn get usageJson => text().nullable()();

  IntColumn get createdAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
