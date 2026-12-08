import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_pl.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('pl'),
  ];

  /// Application name
  ///
  /// In en, this message translates to:
  /// **'Andillo'**
  String get appTitle;

  /// Short product tagline
  ///
  /// In en, this message translates to:
  /// **'Immersion. Mining. SRS.'**
  String get appTagline;

  /// Primary action: open the player/library
  ///
  /// In en, this message translates to:
  /// **'Immerse'**
  String get homeImmerseTitle;

  /// Description of the immerse action
  ///
  /// In en, this message translates to:
  /// **'Watch anime with Japanese subtitles'**
  String get homeImmerseSubtitle;

  /// Primary action: open decks
  ///
  /// In en, this message translates to:
  /// **'Study'**
  String get homeStudyTitle;

  /// Description of the study action
  ///
  /// In en, this message translates to:
  /// **'Review your mined cards'**
  String get homeStudySubtitle;

  /// Number of cards due today
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No cards due} =1{1 card due} other{{count} cards due}}'**
  String homeDueLabel(int count);

  /// Number of new cards
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No new cards} =1{1 new card} other{{count} new cards}}'**
  String homeNewLabel(int count);

  /// Footer note
  ///
  /// In en, this message translates to:
  /// **'Local-first. Offline by default.'**
  String get homeFooter;

  /// Speech bubble next to the mascot
  ///
  /// In en, this message translates to:
  /// **'Let\'s immerse!'**
  String get homeMascotLine;

  /// Language selector label
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get homeLanguageLabel;

  /// Library screen title
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get navLibrary;

  /// Decks screen title
  ///
  /// In en, this message translates to:
  /// **'Decks'**
  String get navDecks;

  /// Player screen title
  ///
  /// In en, this message translates to:
  /// **'Player'**
  String get navPlayer;

  /// Settings screen title
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// Stats screen title
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get navStats;

  /// Review screen title
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get navReview;

  /// Onboarding screen title
  ///
  /// In en, this message translates to:
  /// **'Onboarding'**
  String get navOnboarding;

  /// Back button label
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get commonBack;

  /// English language name
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// Polish language name
  ///
  /// In en, this message translates to:
  /// **'Polski'**
  String get languagePolish;

  /// Placeholder text for not-yet-implemented screens
  ///
  /// In en, this message translates to:
  /// **'This screen is coming in a later step.'**
  String get placeholderBody;

  /// Episode label shown by the player placeholder
  ///
  /// In en, this message translates to:
  /// **'Episode {id}'**
  String playerEpisodeLabel(String id);

  /// Debug player screen title
  ///
  /// In en, this message translates to:
  /// **'Player spike'**
  String get playerSpikeTitle;

  /// Home shortcut to the debug player
  ///
  /// In en, this message translates to:
  /// **'Player spike'**
  String get playerSpikeLabel;

  /// Open a local video file
  ///
  /// In en, this message translates to:
  /// **'Open video'**
  String get playerOpenVideo;

  /// Empty player title
  ///
  /// In en, this message translates to:
  /// **'No video loaded'**
  String get playerNoVideoTitle;

  /// Empty player instructions
  ///
  /// In en, this message translates to:
  /// **'Pick a local MKV/MP4 to test media_kit playback, audio tracks and hwdec.'**
  String get playerNoVideoBody;

  /// Play button
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get playerPlay;

  /// Pause button
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get playerPause;

  /// Seek backwards button
  ///
  /// In en, this message translates to:
  /// **'Back 10s'**
  String get playerBack10;

  /// Seek forwards button
  ///
  /// In en, this message translates to:
  /// **'Forward 10s'**
  String get playerForward10;

  /// Volume label
  ///
  /// In en, this message translates to:
  /// **'Volume'**
  String get playerVolume;

  /// Playback speed label
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get playerSpeed;

  /// Audio track selector label
  ///
  /// In en, this message translates to:
  /// **'Audio track'**
  String get playerAudioTrack;

  /// Subtitle state for the spike
  ///
  /// In en, this message translates to:
  /// **'Subtitles off'**
  String get playerSubtitlesOff;

  /// Open an external subtitle file
  ///
  /// In en, this message translates to:
  /// **'Open subtitles'**
  String get playerOpenSubtitles;

  /// Lookahead panel title
  ///
  /// In en, this message translates to:
  /// **'Next subtitles'**
  String get playerNextSubtitles;

  /// Shift subtitles earlier button
  ///
  /// In en, this message translates to:
  /// **'Subtitles earlier'**
  String get playerSubtitlesEarlier;

  /// Shift subtitles later button
  ///
  /// In en, this message translates to:
  /// **'Subtitles later'**
  String get playerSubtitlesLater;

  /// Diagnostics section title
  ///
  /// In en, this message translates to:
  /// **'Diagnostics'**
  String get playerDiagnostics;

  /// Shown when the file has no selectable audio tracks
  ///
  /// In en, this message translates to:
  /// **'No audio tracks'**
  String get playerNoAudioTracks;

  /// Playback error title
  ///
  /// In en, this message translates to:
  /// **'Playback error'**
  String get playerError;

  /// Debug hover performance screen title
  ///
  /// In en, this message translates to:
  /// **'Hover spike'**
  String get hoverSpikeTitle;

  /// Home shortcut to the hover spike
  ///
  /// In en, this message translates to:
  /// **'Hover spike'**
  String get hoverSpikeLabel;

  /// Hover spike instructions
  ///
  /// In en, this message translates to:
  /// **'Hover a token to measure popup latency and frame timings.'**
  String get hoverSpikeHint;

  /// Hover spike dummy dictionary note
  ///
  /// In en, this message translates to:
  /// **'Dummy dictionary entries — real lookup comes in P2.'**
  String get hoverSpikeDummyNote;

  /// Hover latency label
  ///
  /// In en, this message translates to:
  /// **'Hover latency'**
  String get hoverSpikeHoverLatency;

  /// Frame timing label
  ///
  /// In en, this message translates to:
  /// **'Frame stats'**
  String get hoverSpikeFrameStats;

  /// Reset performance stats
  ///
  /// In en, this message translates to:
  /// **'Reset stats'**
  String get hoverSpikeReset;

  /// WidgetSpan variant label
  ///
  /// In en, this message translates to:
  /// **'WidgetSpan'**
  String get hoverSpikeVariantWidget;

  /// RichText hit-test variant label
  ///
  /// In en, this message translates to:
  /// **'RichText + hit-test'**
  String get hoverSpikeVariantRich;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'pl'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'pl':
      return AppLocalizationsPl();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
