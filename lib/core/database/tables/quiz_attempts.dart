import 'package:andillo/core/database/tables/quizzes.dart';
import 'package:drift/drift.dart';

@DataClassName('QuizAttemptRow')
@TableIndex(name: 'idx_quiz_attempts_quiz', columns: {#quizId})
@TableIndex(name: 'idx_quiz_attempts_completed', columns: {#completedAt})
class QuizAttempts extends Table {
  TextColumn get id => text()();

  TextColumn get quizId =>
      text().references(Quizzes, #id, onDelete: KeyAction.cascade)();

  IntColumn get startedAt => integer()();

  IntColumn get completedAt => integer()();

  IntColumn get score => integer()();

  IntColumn get total => integer()();

  IntColumn get elapsedMs => integer().withDefault(const Constant(0))();

  /// JSON list of answers (question id, response text, correctness).
  TextColumn get answersJson => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
