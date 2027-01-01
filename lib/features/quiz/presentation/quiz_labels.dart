import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/features/quiz/domain/quiz_models.dart';

String quizQuestionTypeLabel(AppLocalizations l10n, QuizQuestionType type) {
  return switch (type) {
    QuizQuestionType.multipleChoice => l10n.quizTypeMultipleChoice,
    QuizQuestionType.freeMeaning => l10n.quizTypeFreeMeaning,
    QuizQuestionType.translation => l10n.quizTypeTranslation,
    QuizQuestionType.kanjiMeaning => l10n.quizTypeKanjiMeaning,
    QuizQuestionType.listeningChoice => l10n.quizTypeListeningChoice,
    QuizQuestionType.readingChoice => l10n.quizTypeReadingChoice,
    QuizQuestionType.clozeChoice => l10n.quizTypeClozeChoice,
    QuizQuestionType.trueFalse => l10n.quizTypeTrueFalse,
  };
}
