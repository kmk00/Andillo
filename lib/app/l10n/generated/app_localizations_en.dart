// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Andillo';

  @override
  String get appTagline => 'Immersion. Mining. SRS.';

  @override
  String get homeImmerseTitle => 'Immerse';

  @override
  String get homeImmerseSubtitle => 'Watch anime with Japanese subtitles';

  @override
  String get homeStudyTitle => 'Study';

  @override
  String get homeStudySubtitle => 'Review your mined cards';

  @override
  String homeDueLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cards due',
      one: '1 card due',
      zero: 'No cards due',
    );
    return '$_temp0';
  }

  @override
  String homeNewLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new cards',
      one: '1 new card',
      zero: 'No new cards',
    );
    return '$_temp0';
  }

  @override
  String get homeFooter => 'Local-first. Offline by default.';

  @override
  String get homeMascotLine => 'Let\'s immerse!';

  @override
  String get homeLanguageLabel => 'Language';

  @override
  String get navLibrary => 'Library';

  @override
  String get navDecks => 'Decks';

  @override
  String get navPlayer => 'Player';

  @override
  String get navSettings => 'Settings';

  @override
  String get navStats => 'Stats';

  @override
  String get navReview => 'Review';

  @override
  String get navOnboarding => 'Onboarding';

  @override
  String get commonBack => 'Back';

  @override
  String get languageEnglish => 'English';

  @override
  String get languagePolish => 'Polski';

  @override
  String get placeholderBody => 'This screen is coming in a later step.';

  @override
  String playerEpisodeLabel(String id) {
    return 'Episode $id';
  }
}
