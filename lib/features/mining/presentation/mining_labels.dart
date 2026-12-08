import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/features/mining/domain/mining_models.dart';

String cardTypeLabel(AppLocalizations l10n, CardType type) {
  return switch (type) {
    CardType.sentenceRecognition => l10n.cardSentenceRecognition,
    CardType.listening => l10n.cardListening,
    CardType.wordRecognition => l10n.cardWordRecognition,
    CardType.cloze => l10n.cardCloze,
  };
}
