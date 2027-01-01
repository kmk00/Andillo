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

  /// Shown when a library-bound player tries to open a different video
  ///
  /// In en, this message translates to:
  /// **'This player is bound to the current episode. Return to the library to choose another.'**
  String get playerBoundEpisodeMessage;

  /// Empty player body when the session is bound to a library episode
  ///
  /// In en, this message translates to:
  /// **'This player is bound to a library episode. Return to the library to choose an episode.'**
  String get playerBoundEpisodeEmptyBody;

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

  /// Player diagnostics and audio settings dialog title
  ///
  /// In en, this message translates to:
  /// **'Player settings'**
  String get playerSettings;

  /// Subtitle state shown in player settings
  ///
  /// In en, this message translates to:
  /// **'Subtitles off'**
  String get playerSubtitlesOff;

  /// Subtitle track selector label
  ///
  /// In en, this message translates to:
  /// **'Subtitles'**
  String get playerSubtitles;

  /// Label for an external subtitle track
  ///
  /// In en, this message translates to:
  /// **'External file'**
  String get playerSubtitlesExternal;

  /// Shown while extracting an embedded subtitle track
  ///
  /// In en, this message translates to:
  /// **'Extracting embedded subtitles…'**
  String get playerSubtitlesExtracting;

  /// Shown when the video has no usable embedded text subtitles
  ///
  /// In en, this message translates to:
  /// **'No supported embedded text subtitles found. Bitmap subtitles (PGS/DVD) are not supported by the overlay.'**
  String get playerSubtitlesNoEmbedded;

  /// Open an external subtitle file
  ///
  /// In en, this message translates to:
  /// **'Open subtitles'**
  String get playerOpenSubtitles;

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

  /// Shown in the player while a new card's media is generated
  ///
  /// In en, this message translates to:
  /// **'Generating card…'**
  String get playerGeneratingCard;

  /// Enter fullscreen button tooltip
  ///
  /// In en, this message translates to:
  /// **'Fullscreen'**
  String get playerFullscreen;

  /// Leave fullscreen button tooltip
  ///
  /// In en, this message translates to:
  /// **'Exit fullscreen'**
  String get playerExitFullscreen;

  /// Keyboard shortcuts help title
  ///
  /// In en, this message translates to:
  /// **'Player shortcuts'**
  String get playerShortcuts;

  /// Keyboard shortcut action
  ///
  /// In en, this message translates to:
  /// **'Play / pause'**
  String get playerShortcutPlayPause;

  /// Keyboard shortcut action
  ///
  /// In en, this message translates to:
  /// **'Seek back 15 s'**
  String get playerShortcutSeekBack15;

  /// Keyboard shortcut action
  ///
  /// In en, this message translates to:
  /// **'Seek forward 15 s'**
  String get playerShortcutSeekForward15;

  /// Keyboard shortcut action
  ///
  /// In en, this message translates to:
  /// **'Seek back 10 s'**
  String get playerShortcutSeekBack10;

  /// Keyboard shortcut action
  ///
  /// In en, this message translates to:
  /// **'Seek forward 10 s'**
  String get playerShortcutSeekForward10;

  /// Keyboard shortcut action
  ///
  /// In en, this message translates to:
  /// **'Previous subtitle line'**
  String get playerShortcutPreviousLine;

  /// Keyboard shortcut action
  ///
  /// In en, this message translates to:
  /// **'Next subtitle line'**
  String get playerShortcutNextLine;

  /// Keyboard shortcut action
  ///
  /// In en, this message translates to:
  /// **'Volume up / down'**
  String get playerShortcutVolumeUpDown;

  /// Keyboard shortcut action
  ///
  /// In en, this message translates to:
  /// **'Mute / unmute'**
  String get playerShortcutMute;

  /// Keyboard shortcut action
  ///
  /// In en, this message translates to:
  /// **'Toggle furigana'**
  String get playerShortcutToggleFurigana;

  /// Keyboard shortcut action
  ///
  /// In en, this message translates to:
  /// **'Show / hide translation subtitles'**
  String get playerShortcutToggleTranslation;

  /// Confirmation shown after enabling furigana
  ///
  /// In en, this message translates to:
  /// **'Furigana on'**
  String get playerFuriganaOn;

  /// Confirmation shown after disabling furigana
  ///
  /// In en, this message translates to:
  /// **'Furigana off'**
  String get playerFuriganaOff;

  /// Tooltip for enabling line loop / shadowing mode
  ///
  /// In en, this message translates to:
  /// **'Loop current line'**
  String get playerLoopLine;

  /// Visible indicator while line loop mode is active
  ///
  /// In en, this message translates to:
  /// **'Looping line'**
  String get playerLoopActive;

  /// Confirmation shown after enabling line loop
  ///
  /// In en, this message translates to:
  /// **'Looping current line'**
  String get playerLoopOn;

  /// Confirmation and tooltip for disabling line loop
  ///
  /// In en, this message translates to:
  /// **'Line loop off'**
  String get playerLoopOff;

  /// Title of the per-episode unknown-word heatmap strip
  ///
  /// In en, this message translates to:
  /// **'Unknown words'**
  String get playerHeatmapTitle;

  /// Total unknown-word count in the current subtitle track
  ///
  /// In en, this message translates to:
  /// **'{unknown} of {total} words unknown'**
  String playerHeatmapSummary(int unknown, int total);

  /// Shown while the unknown-word heatmap is computed
  ///
  /// In en, this message translates to:
  /// **'Analyzing subtitles…'**
  String get playerHeatmapLoading;

  /// Heatmap empty state when no dictionary is enabled
  ///
  /// In en, this message translates to:
  /// **'Install a dictionary to see unknown words in this episode.'**
  String get playerHeatmapNoDictionary;

  /// Heatmap empty state when dictionary lookups found no words
  ///
  /// In en, this message translates to:
  /// **'No dictionary matches in this subtitle track.'**
  String get playerHeatmapUnavailable;

  /// Heatmap failure state
  ///
  /// In en, this message translates to:
  /// **'Could not analyze this subtitle track.'**
  String get playerHeatmapFailed;

  /// Suggestion label for a nearby line with exactly one unknown word
  ///
  /// In en, this message translates to:
  /// **'i+1 line'**
  String get playerHeatmapIPlusOne;

  /// Suggestion label when no exact i+1 line is available
  ///
  /// In en, this message translates to:
  /// **'Low-unknown line'**
  String get playerHeatmapLowUnknown;

  /// Tooltip for the i+1 suggestion chip
  ///
  /// In en, this message translates to:
  /// **'Jump to a nearby line with one unknown word.'**
  String get playerHeatmapSuggestionHint;

  /// Tooltip for one heatmap time bucket
  ///
  /// In en, this message translates to:
  /// **'{time} · {unknown}/{total} unknown'**
  String playerHeatmapBucketTooltip(String time, int unknown, int total);

  /// Label for the optional secondary translation subtitle track
  ///
  /// In en, this message translates to:
  /// **'Translation subtitles'**
  String get playerTranslationSubtitles;

  /// Open a second subtitle file used as a translation track
  ///
  /// In en, this message translates to:
  /// **'Open translation subtitles'**
  String get playerTranslationOpen;

  /// Unload the secondary translation subtitle track
  ///
  /// In en, this message translates to:
  /// **'Clear translation subtitles'**
  String get playerTranslationClear;

  /// Title of the chooser for an external or embedded translation track
  ///
  /// In en, this message translates to:
  /// **'Translation subtitles'**
  String get playerTranslationChooserTitle;

  /// Choose an external subtitle file as the translation track
  ///
  /// In en, this message translates to:
  /// **'External file…'**
  String get playerTranslationExternal;

  /// Empty state in the translation chooser
  ///
  /// In en, this message translates to:
  /// **'No embedded text tracks were found. Bitmap subtitles (PGS/DVD) cannot be rendered by the overlay.'**
  String get playerTranslationNoEmbedded;

  /// Warning when the chosen translation track is the primary track
  ///
  /// In en, this message translates to:
  /// **'This track is already the primary subtitle track.'**
  String get playerTranslationPrimaryConflict;

  /// Progress text while extracting an embedded translation track
  ///
  /// In en, this message translates to:
  /// **'Extracting embedded subtitle…'**
  String get playerTranslationExtracting;

  /// Error shown when a translation track cannot be loaded
  ///
  /// In en, this message translates to:
  /// **'Could not load the translation subtitle: {error}'**
  String playerTranslationFailed(String error);

  /// Keyboard shortcut action
  ///
  /// In en, this message translates to:
  /// **'Loop current line'**
  String get playerShortcutLoopLine;

  /// Keyboard shortcut action
  ///
  /// In en, this message translates to:
  /// **'Speed down / up'**
  String get playerShortcutSpeedDownUp;

  /// Keyboard shortcut action
  ///
  /// In en, this message translates to:
  /// **'Toggle fullscreen'**
  String get playerShortcutToggleFullscreen;

  /// Keyboard shortcut action
  ///
  /// In en, this message translates to:
  /// **'Exit fullscreen'**
  String get playerShortcutExitFullscreen;

  /// Keyboard shortcut action
  ///
  /// In en, this message translates to:
  /// **'Show this help'**
  String get playerShortcutHelp;

  /// Open the AI panel and explain the current subtitle line
  ///
  /// In en, this message translates to:
  /// **'Explain current line with tutor'**
  String get playerShortcutTutor;

  /// Keyboard shortcut action
  ///
  /// In en, this message translates to:
  /// **'Open / close tutor panel'**
  String get playerShortcutToggleTutor;

  /// Shown when the tutor shortcut is used without an active subtitle
  ///
  /// In en, this message translates to:
  /// **'No active subtitle line to explain.'**
  String get playerTutorNoLine;

  /// Keyboard shortcuts help note
  ///
  /// In en, this message translates to:
  /// **'While the AI question field is focused, typing is not intercepted. Ctrl+T opens or closes the tutor panel.'**
  String get playerShortcutAiNote;

  /// Debug hover performance screen title
  ///
  /// In en, this message translates to:
  /// **'Hover spike'**
  String get hoverSpikeTitle;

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

  /// Dictionary settings screen title
  ///
  /// In en, this message translates to:
  /// **'Dictionary'**
  String get dictionaryTitle;

  /// Import dictionary button
  ///
  /// In en, this message translates to:
  /// **'Import Yomitan ZIP'**
  String get dictionaryImport;

  /// Import in progress
  ///
  /// In en, this message translates to:
  /// **'Importing…'**
  String get dictionaryImporting;

  /// Dictionary sources section
  ///
  /// In en, this message translates to:
  /// **'Sources'**
  String get dictionarySources;

  /// Empty dictionary state title
  ///
  /// In en, this message translates to:
  /// **'No dictionaries installed'**
  String get dictionaryNoSources;

  /// Empty dictionary state body
  ///
  /// In en, this message translates to:
  /// **'Import a Yomitan ZIP such as Jitendex, JMdict or KANJIDIC.'**
  String get dictionaryNoSourcesBody;

  /// Term count
  ///
  /// In en, this message translates to:
  /// **'{count} terms'**
  String dictionaryTerms(int count);

  /// Kanji count
  ///
  /// In en, this message translates to:
  /// **'{count} kanji'**
  String dictionaryKanjiCount(int count);

  /// Enable dictionary label
  ///
  /// In en, this message translates to:
  /// **'Enabled'**
  String get dictionaryEnabled;

  /// Increase dictionary priority
  ///
  /// In en, this message translates to:
  /// **'Increase priority'**
  String get dictionaryPriorityUp;

  /// Decrease dictionary priority
  ///
  /// In en, this message translates to:
  /// **'Decrease priority'**
  String get dictionaryPriorityDown;

  /// Delete dictionary action
  ///
  /// In en, this message translates to:
  /// **'Delete dictionary'**
  String get dictionaryDelete;

  /// Dictionary preview section
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get dictionaryPreview;

  /// Dictionary preview hint
  ///
  /// In en, this message translates to:
  /// **'Hover a word to open the dictionary.'**
  String get dictionaryPreviewHint;

  /// Mark word as known
  ///
  /// In en, this message translates to:
  /// **'Mark known'**
  String get dictionaryMarkKnown;

  /// Known word label
  ///
  /// In en, this message translates to:
  /// **'Known'**
  String get dictionaryKnown;

  /// Copy dictionary entry
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get dictionaryCopy;

  /// Close dictionary popup
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get dictionaryClose;

  /// Deinflection section
  ///
  /// In en, this message translates to:
  /// **'Deinflection'**
  String get dictionaryDeinflection;

  /// Frequency label
  ///
  /// In en, this message translates to:
  /// **'Frequency'**
  String get dictionaryFrequency;

  /// Pitch accent label
  ///
  /// In en, this message translates to:
  /// **'Pitch'**
  String get dictionaryPitch;

  /// Kanji section
  ///
  /// In en, this message translates to:
  /// **'Kanji'**
  String get dictionaryKanji;

  /// Placeholder card action
  ///
  /// In en, this message translates to:
  /// **'Add to deck'**
  String get dictionaryAddToDeck;

  /// Unmark a known word
  ///
  /// In en, this message translates to:
  /// **'Mark unknown'**
  String get dictionaryMarkUnknown;

  /// Copy confirmation
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get dictionaryCopied;

  /// Empty definition fallback
  ///
  /// In en, this message translates to:
  /// **'No definition available'**
  String get dictionaryNoDefinition;

  /// Kanji stroke count
  ///
  /// In en, this message translates to:
  /// **'Strokes {count}'**
  String dictionaryStrokes(int count);

  /// Kanji school grade
  ///
  /// In en, this message translates to:
  /// **'Grade {grade}'**
  String dictionaryGrade(String grade);

  /// Dictionary import success
  ///
  /// In en, this message translates to:
  /// **'Imported {name}'**
  String dictionaryImportSuccess(String name);

  /// Dictionary import failure
  ///
  /// In en, this message translates to:
  /// **'Import failed'**
  String get dictionaryImportFailed;

  /// Import picker hint
  ///
  /// In en, this message translates to:
  /// **'Select a Yomitan v3 ZIP (Jitendex, JMdict or KANJIDIC).'**
  String get dictionaryImportHint;

  /// Delete dictionary confirmation title
  ///
  /// In en, this message translates to:
  /// **'Delete dictionary?'**
  String get dictionaryDeleteConfirmTitle;

  /// Delete dictionary confirmation body
  ///
  /// In en, this message translates to:
  /// **'This removes {name} and all of its entries.'**
  String dictionaryDeleteConfirmBody(String name);

  /// Cancel action
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get dictionaryCancel;

  /// Delete action
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get dictionaryDeleteAction;

  /// Dictionary import progress
  ///
  /// In en, this message translates to:
  /// **'Importing dictionary…'**
  String get dictionaryImportProgress;

  /// Priority label
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get dictionaryPriority;

  /// Priority value
  ///
  /// In en, this message translates to:
  /// **'Priority {value}'**
  String dictionaryPriorityValue(int value);

  /// Import timestamp
  ///
  /// In en, this message translates to:
  /// **'Imported {date}'**
  String dictionaryImportedAt(String date);

  /// Empty dictionary preview
  ///
  /// In en, this message translates to:
  /// **'Import a dictionary to test hover lookups.'**
  String get dictionaryEmptyPreview;

  /// Dictionary lookup title
  ///
  /// In en, this message translates to:
  /// **'Lookup'**
  String get dictionarySearch;

  /// Dictionary lookup field hint
  ///
  /// In en, this message translates to:
  /// **'Type Japanese to test the dictionary'**
  String get dictionarySearchHint;

  /// Empty lookup result
  ///
  /// In en, this message translates to:
  /// **'No matches for \"{query}\"'**
  String dictionaryResultsEmpty(String query);

  /// Known words hint
  ///
  /// In en, this message translates to:
  /// **'Known words are dimmed in subtitles and popups.'**
  String get dictionaryKnownHint;

  /// Card composer title
  ///
  /// In en, this message translates to:
  /// **'New card'**
  String get miningComposeTitle;

  /// Card composer hint
  ///
  /// In en, this message translates to:
  /// **'Edit the card before saving.'**
  String get miningComposeHint;

  /// Card word field
  ///
  /// In en, this message translates to:
  /// **'Word'**
  String get miningExpression;

  /// Card reading field
  ///
  /// In en, this message translates to:
  /// **'Reading'**
  String get miningReading;

  /// Card sentence field
  ///
  /// In en, this message translates to:
  /// **'Sentence'**
  String get miningSentence;

  /// Card translation field
  ///
  /// In en, this message translates to:
  /// **'Translation'**
  String get miningTranslation;

  /// Card definition section
  ///
  /// In en, this message translates to:
  /// **'Definition'**
  String get miningDefinition;

  /// User notes field
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get miningNotes;

  /// Deck selector label
  ///
  /// In en, this message translates to:
  /// **'Deck'**
  String get miningDeck;

  /// Tags field
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get miningTags;

  /// Tags field hint
  ///
  /// In en, this message translates to:
  /// **'Comma-separated tags'**
  String get miningTagsHint;

  /// Card types section
  ///
  /// In en, this message translates to:
  /// **'Card types'**
  String get miningCardTypes;

  /// Media section
  ///
  /// In en, this message translates to:
  /// **'Media'**
  String get miningMedia;

  /// Audio media toggle
  ///
  /// In en, this message translates to:
  /// **'Audio'**
  String get miningAudio;

  /// Image media toggle
  ///
  /// In en, this message translates to:
  /// **'Image'**
  String get miningImage;

  /// Video media toggle
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get miningVideo;

  /// Video height label
  ///
  /// In en, this message translates to:
  /// **'Video height'**
  String get miningVideoHeight;

  /// Save card button
  ///
  /// In en, this message translates to:
  /// **'Save card'**
  String get miningSave;

  /// Save success
  ///
  /// In en, this message translates to:
  /// **'Card saved'**
  String get miningSaved;

  /// Save error
  ///
  /// In en, this message translates to:
  /// **'Could not save the card'**
  String get miningSaveError;

  /// Validation message
  ///
  /// In en, this message translates to:
  /// **'Word and sentence are required'**
  String get miningRequired;

  /// No decks warning
  ///
  /// In en, this message translates to:
  /// **'Create a deck first'**
  String get miningNoDecks;

  /// Create deck action
  ///
  /// In en, this message translates to:
  /// **'Create deck'**
  String get miningCreateDeck;

  /// Card preview
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get miningPreview;

  /// Card source
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get miningSource;

  /// Media queue message
  ///
  /// In en, this message translates to:
  /// **'Media generation queued'**
  String get miningMediaQueued;

  /// Media hint
  ///
  /// In en, this message translates to:
  /// **'Audio is generated by default.'**
  String get miningAudioAlways;

  /// Popup add action
  ///
  /// In en, this message translates to:
  /// **'Add to deck'**
  String get miningAddToDeck;

  /// Tag suggestions
  ///
  /// In en, this message translates to:
  /// **'Existing tags'**
  String get miningTagSuggestions;

  /// Empty definitions
  ///
  /// In en, this message translates to:
  /// **'No dictionary definition attached.'**
  String get miningNoDefinitions;

  /// Media unavailable hint
  ///
  /// In en, this message translates to:
  /// **'Open the player to generate audio, image and video clips.'**
  String get miningMediaUnavailable;

  /// Composer remembers deck and tags hint
  ///
  /// In en, this message translates to:
  /// **'Reusing the last deck and tags from this viewing session.'**
  String get miningReusingDefaults;

  /// Remembered deck was deleted
  ///
  /// In en, this message translates to:
  /// **'The remembered deck no longer exists. Using the default deck instead.'**
  String get miningDefaultsDeckMissing;

  /// Card type
  ///
  /// In en, this message translates to:
  /// **'Sentence recognition'**
  String get cardSentenceRecognition;

  /// Card type
  ///
  /// In en, this message translates to:
  /// **'Listening'**
  String get cardListening;

  /// Card type
  ///
  /// In en, this message translates to:
  /// **'Word recognition'**
  String get cardWordRecognition;

  /// Card type
  ///
  /// In en, this message translates to:
  /// **'Cloze'**
  String get cardCloze;

  /// Card scheduling state
  ///
  /// In en, this message translates to:
  /// **'new'**
  String get cardStateNew;

  /// Card scheduling state
  ///
  /// In en, this message translates to:
  /// **'learning'**
  String get cardStateLearning;

  /// Card scheduling state
  ///
  /// In en, this message translates to:
  /// **'relearning'**
  String get cardStateRelearning;

  /// Card scheduling state
  ///
  /// In en, this message translates to:
  /// **'review'**
  String get cardStateReview;

  /// Screen reader label for the card type
  ///
  /// In en, this message translates to:
  /// **'Card type: {type}'**
  String cardTypeSemantics(String type);

  /// Screen reader label for the card state
  ///
  /// In en, this message translates to:
  /// **'Card state: {state}'**
  String cardStateSemantics(String state);

  /// Screen reader label for a single card tag
  ///
  /// In en, this message translates to:
  /// **'Tag: {tag}'**
  String cardTagSemantics(String tag);

  /// Number of tags hidden behind the overflow indicator
  ///
  /// In en, this message translates to:
  /// **'{count} more tags'**
  String cardMoreTags(int count);

  /// Create deck dialog title
  ///
  /// In en, this message translates to:
  /// **'New deck'**
  String get decksCreateTitle;

  /// Deck name field
  ///
  /// In en, this message translates to:
  /// **'Deck name'**
  String get decksName;

  /// Parent deck selector
  ///
  /// In en, this message translates to:
  /// **'Parent deck'**
  String get decksParent;

  /// Empty notes
  ///
  /// In en, this message translates to:
  /// **'No cards in this deck yet.'**
  String get decksNoNotes;

  /// Notes search hint
  ///
  /// In en, this message translates to:
  /// **'Search word or sentence'**
  String get decksSearchHint;

  /// All notes deck label
  ///
  /// In en, this message translates to:
  /// **'All notes'**
  String get decksAllNotes;

  /// New card count
  ///
  /// In en, this message translates to:
  /// **'{count} new'**
  String decksNewCount(int count);

  /// Due card count
  ///
  /// In en, this message translates to:
  /// **'{count} due'**
  String decksDueCount(int count);

  /// Empty decks
  ///
  /// In en, this message translates to:
  /// **'No decks yet'**
  String get decksNoDecks;

  /// Preview cards button
  ///
  /// In en, this message translates to:
  /// **'Preview cards'**
  String get decksPreview;

  /// Card preview screen title
  ///
  /// In en, this message translates to:
  /// **'Card preview'**
  String get decksPreviewTitle;

  /// Empty card preview
  ///
  /// In en, this message translates to:
  /// **'No cards to preview in this deck.'**
  String get decksPreviewEmpty;

  /// Card preview navigation hint
  ///
  /// In en, this message translates to:
  /// **'Use ← / → to switch cards.'**
  String get decksPreviewHint;

  /// Preview previous card tooltip
  ///
  /// In en, this message translates to:
  /// **'Previous card'**
  String get decksPreviewPrevious;

  /// Preview next card tooltip
  ///
  /// In en, this message translates to:
  /// **'Next card'**
  String get decksPreviewNext;

  /// Common cancel
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// commonClear
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get commonClear;

  /// commonUndo
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get commonUndo;

  /// Common create
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get commonCreate;

  /// Common delete
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// Common save
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// Delete deck confirmation
  ///
  /// In en, this message translates to:
  /// **'Delete {name} and all its notes?'**
  String decksDeleteConfirm(String name);

  /// Common rename
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get commonRename;

  /// Rename deck dialog
  ///
  /// In en, this message translates to:
  /// **'Rename deck'**
  String get decksRenameTitle;

  /// Delete note action
  ///
  /// In en, this message translates to:
  /// **'Delete note'**
  String get decksDeleteNote;

  /// Delete note confirmation
  ///
  /// In en, this message translates to:
  /// **'Delete this note and its cards?'**
  String get decksDeleteNoteConfirm;

  /// All tags filter
  ///
  /// In en, this message translates to:
  /// **'All tags'**
  String get decksAllTags;

  /// Card count
  ///
  /// In en, this message translates to:
  /// **'{count} cards'**
  String decksCardsCount(int count);

  /// decksSaveFilter
  ///
  /// In en, this message translates to:
  /// **'Save filter'**
  String get decksSaveFilter;

  /// decksFilterName
  ///
  /// In en, this message translates to:
  /// **'Filter name'**
  String get decksFilterName;

  /// decksFilters
  ///
  /// In en, this message translates to:
  /// **'Saved filters'**
  String get decksFilters;

  /// noteMedia
  ///
  /// In en, this message translates to:
  /// **'Card media'**
  String get noteMedia;

  /// noteMediaEmpty
  ///
  /// In en, this message translates to:
  /// **'No media generated yet.'**
  String get noteMediaEmpty;

  /// mediaRegenerate
  ///
  /// In en, this message translates to:
  /// **'Regenerate'**
  String get mediaRegenerate;

  /// mediaDelete
  ///
  /// In en, this message translates to:
  /// **'Delete media'**
  String get mediaDelete;

  /// mediaMissing
  ///
  /// In en, this message translates to:
  /// **'File missing'**
  String get mediaMissing;

  /// mediaNoSource
  ///
  /// In en, this message translates to:
  /// **'Source video is no longer available.'**
  String get mediaNoSource;

  /// mediaPending
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get mediaPending;

  /// mediaRunning
  ///
  /// In en, this message translates to:
  /// **'Generating'**
  String get mediaRunning;

  /// mediaDone
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get mediaDone;

  /// mediaError
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get mediaError;

  /// mediaCancelled
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get mediaCancelled;

  /// Delete deck dialog title
  ///
  /// In en, this message translates to:
  /// **'Delete deck'**
  String get decksDeleteTitle;

  /// reviewTitle
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get reviewTitle;

  /// reviewAllCaughtUp
  ///
  /// In en, this message translates to:
  /// **'All caught up'**
  String get reviewAllCaughtUp;

  /// reviewAllCaughtUpBody
  ///
  /// In en, this message translates to:
  /// **'No cards are due right now.'**
  String get reviewAllCaughtUpBody;

  /// reviewShowAnswer
  ///
  /// In en, this message translates to:
  /// **'Show answer'**
  String get reviewShowAnswer;

  /// reviewAgain
  ///
  /// In en, this message translates to:
  /// **'Again'**
  String get reviewAgain;

  /// reviewHard
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get reviewHard;

  /// reviewGood
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get reviewGood;

  /// reviewEasy
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get reviewEasy;

  /// reviewUndo
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get reviewUndo;

  /// reviewSummary
  ///
  /// In en, this message translates to:
  /// **'Session summary'**
  String get reviewSummary;

  /// reviewReviewed
  ///
  /// In en, this message translates to:
  /// **'Reviewed'**
  String get reviewReviewed;

  /// reviewRetention
  ///
  /// In en, this message translates to:
  /// **'Retention'**
  String get reviewRetention;

  /// reviewTime
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get reviewTime;

  /// reviewProgress
  ///
  /// In en, this message translates to:
  /// **'{current} / {total}'**
  String reviewProgress(int current, int total);

  /// reviewListeningHint
  ///
  /// In en, this message translates to:
  /// **'Listen and recall the sentence.'**
  String get reviewListeningHint;

  /// reviewNoMedia
  ///
  /// In en, this message translates to:
  /// **'No media'**
  String get reviewNoMedia;

  /// Listening card without a sentence audio or video asset
  ///
  /// In en, this message translates to:
  /// **'No audio for this card'**
  String get reviewNoAudio;

  /// Compact audio indicator while the prompt is playing
  ///
  /// In en, this message translates to:
  /// **'Playing audio'**
  String get reviewAudioPlaying;

  /// Cards still needed to reach the daily goal
  ///
  /// In en, this message translates to:
  /// **'{count} left today'**
  String reviewDailyGoalRemaining(int count);

  /// Shown when the enforced daily goal has been reached
  ///
  /// In en, this message translates to:
  /// **'You answered {reviewed} of {goal} cards today. Come back after the next day cutover.'**
  String reviewGoalReachedBody(int reviewed, int goal);

  /// reviewSuspend
  ///
  /// In en, this message translates to:
  /// **'Suspend card'**
  String get reviewSuspend;

  /// reviewBury
  ///
  /// In en, this message translates to:
  /// **'Bury for a day'**
  String get reviewBury;

  /// reviewReset
  ///
  /// In en, this message translates to:
  /// **'Reset card'**
  String get reviewReset;

  /// reviewSetDue
  ///
  /// In en, this message translates to:
  /// **'Set due now'**
  String get reviewSetDue;

  /// reviewSuspended
  ///
  /// In en, this message translates to:
  /// **'Card suspended'**
  String get reviewSuspended;

  /// reviewBuried
  ///
  /// In en, this message translates to:
  /// **'Card buried'**
  String get reviewBuried;

  /// reviewResetDone
  ///
  /// In en, this message translates to:
  /// **'Card reset'**
  String get reviewResetDone;

  /// reviewSource
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get reviewSource;

  /// reviewStart
  ///
  /// In en, this message translates to:
  /// **'Start review'**
  String get reviewStart;

  /// reviewBackToDecks
  ///
  /// In en, this message translates to:
  /// **'Back to decks'**
  String get reviewBackToDecks;

  /// statsTitle
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get statsTitle;

  /// statsDueNow
  ///
  /// In en, this message translates to:
  /// **'Due now'**
  String get statsDueNow;

  /// statsNewCards
  ///
  /// In en, this message translates to:
  /// **'New cards'**
  String get statsNewCards;

  /// statsReviewsToday
  ///
  /// In en, this message translates to:
  /// **'Reviews today'**
  String get statsReviewsToday;

  /// statsRetention
  ///
  /// In en, this message translates to:
  /// **'Retention'**
  String get statsRetention;

  /// statsAverageTime
  ///
  /// In en, this message translates to:
  /// **'Average time'**
  String get statsAverageTime;

  /// statsForecast
  ///
  /// In en, this message translates to:
  /// **'Next 30 days'**
  String get statsForecast;

  /// statsHeatmap
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get statsHeatmap;

  /// statsNoData
  ///
  /// In en, this message translates to:
  /// **'No reviews yet'**
  String get statsNoData;

  /// decksOptions
  ///
  /// In en, this message translates to:
  /// **'Deck options'**
  String get decksOptions;

  /// Section title for choosing a background image for one deck
  ///
  /// In en, this message translates to:
  /// **'Deck background'**
  String get deckBackgroundTitle;

  /// Explanation of the per-deck background
  ///
  /// In en, this message translates to:
  /// **'Shown behind this deck\'s notes, preview and reviews. Uses the app background blur, dim and scale settings.'**
  String get deckBackgroundDesc;

  /// Button that picks a local image for the deck background
  ///
  /// In en, this message translates to:
  /// **'Choose image…'**
  String get deckBackgroundChoose;

  /// Button that clears the deck background
  ///
  /// In en, this message translates to:
  /// **'Remove background'**
  String get deckBackgroundRemove;

  /// Placeholder when the deck has no background image
  ///
  /// In en, this message translates to:
  /// **'No background selected'**
  String get deckBackgroundNone;

  /// srsNewPerDay
  ///
  /// In en, this message translates to:
  /// **'New cards/day'**
  String get srsNewPerDay;

  /// srsReviewsPerDay
  ///
  /// In en, this message translates to:
  /// **'Reviews/day'**
  String get srsReviewsPerDay;

  /// srsLearningSteps
  ///
  /// In en, this message translates to:
  /// **'Learning steps'**
  String get srsLearningSteps;

  /// srsRelearningSteps
  ///
  /// In en, this message translates to:
  /// **'Relearning steps'**
  String get srsRelearningSteps;

  /// srsDesiredRetention
  ///
  /// In en, this message translates to:
  /// **'Desired retention'**
  String get srsDesiredRetention;

  /// srsMaximumInterval
  ///
  /// In en, this message translates to:
  /// **'Maximum interval (days)'**
  String get srsMaximumInterval;

  /// srsBurySiblings
  ///
  /// In en, this message translates to:
  /// **'Bury siblings'**
  String get srsBurySiblings;

  /// srsNewOrder
  ///
  /// In en, this message translates to:
  /// **'New card order'**
  String get srsNewOrder;

  /// srsOrderSource
  ///
  /// In en, this message translates to:
  /// **'Source order'**
  String get srsOrderSource;

  /// srsOrderRandom
  ///
  /// In en, this message translates to:
  /// **'Random'**
  String get srsOrderRandom;

  /// srsOrderCreated
  ///
  /// In en, this message translates to:
  /// **'Newest first'**
  String get srsOrderCreated;

  /// commonDone
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get commonDone;

  /// Cards total
  ///
  /// In en, this message translates to:
  /// **'Cards total'**
  String get statsCardsTotal;

  /// aiTitle
  ///
  /// In en, this message translates to:
  /// **'AI'**
  String get aiTitle;

  /// aiSettings
  ///
  /// In en, this message translates to:
  /// **'AI settings'**
  String get aiSettings;

  /// aiProfiles
  ///
  /// In en, this message translates to:
  /// **'Profiles'**
  String get aiProfiles;

  /// aiAddProfile
  ///
  /// In en, this message translates to:
  /// **'Add profile'**
  String get aiAddProfile;

  /// aiEditProfile
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get aiEditProfile;

  /// aiDeleteProfile
  ///
  /// In en, this message translates to:
  /// **'Delete profile'**
  String get aiDeleteProfile;

  /// aiSetActive
  ///
  /// In en, this message translates to:
  /// **'Set active'**
  String get aiSetActive;

  /// aiActive
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get aiActive;

  /// aiProvider
  ///
  /// In en, this message translates to:
  /// **'Provider'**
  String get aiProvider;

  /// aiName
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get aiName;

  /// aiBaseUrl
  ///
  /// In en, this message translates to:
  /// **'Base URL'**
  String get aiBaseUrl;

  /// aiModel
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get aiModel;

  /// aiApiKey
  ///
  /// In en, this message translates to:
  /// **'API key'**
  String get aiApiKey;

  /// aiApiKeyHint
  ///
  /// In en, this message translates to:
  /// **'Stored in the system keychain, never in the database.'**
  String get aiApiKeyHint;

  /// aiFetchModels
  ///
  /// In en, this message translates to:
  /// **'Fetch models'**
  String get aiFetchModels;

  /// aiTestConnection
  ///
  /// In en, this message translates to:
  /// **'Test connection'**
  String get aiTestConnection;

  /// aiConnectionOk
  ///
  /// In en, this message translates to:
  /// **'Connection OK'**
  String get aiConnectionOk;

  /// aiConnectionFailed
  ///
  /// In en, this message translates to:
  /// **'Connection failed'**
  String get aiConnectionFailed;

  /// aiNoProfiles
  ///
  /// In en, this message translates to:
  /// **'No AI profiles configured.'**
  String get aiNoProfiles;

  /// aiConfigure
  ///
  /// In en, this message translates to:
  /// **'Configure AI'**
  String get aiConfigure;

  /// aiPanelTitle
  ///
  /// In en, this message translates to:
  /// **'AI tutor'**
  String get aiPanelTitle;

  /// aiExplainLine
  ///
  /// In en, this message translates to:
  /// **'Explain line'**
  String get aiExplainLine;

  /// aiExplainWord
  ///
  /// In en, this message translates to:
  /// **'Word'**
  String get aiExplainWord;

  /// aiKanji
  ///
  /// In en, this message translates to:
  /// **'Kanji'**
  String get aiKanji;

  /// aiTranslate
  ///
  /// In en, this message translates to:
  /// **'Translate'**
  String get aiTranslate;

  /// aiExamples
  ///
  /// In en, this message translates to:
  /// **'Examples'**
  String get aiExamples;

  /// aiQuiz
  ///
  /// In en, this message translates to:
  /// **'Quiz'**
  String get aiQuiz;

  /// Shown while the AI creates an interactive quiz
  ///
  /// In en, this message translates to:
  /// **'Generating a quiz question…'**
  String get aiQuizGenerating;

  /// Correct quiz answer feedback
  ///
  /// In en, this message translates to:
  /// **'Correct!'**
  String get aiQuizCorrect;

  /// Incorrect quiz answer feedback
  ///
  /// In en, this message translates to:
  /// **'Not quite.'**
  String get aiQuizIncorrect;

  /// Quiz explanation heading
  ///
  /// In en, this message translates to:
  /// **'Explanation'**
  String get aiQuizExplanation;

  /// Generate another quiz question
  ///
  /// In en, this message translates to:
  /// **'Next question'**
  String get aiQuizNext;

  /// Shown when an AI quiz response cannot be parsed
  ///
  /// In en, this message translates to:
  /// **'The AI did not return a structured quiz, so the raw answer is shown below.'**
  String get aiQuizFallback;

  /// aiAsk
  ///
  /// In en, this message translates to:
  /// **'Ask AI'**
  String get aiAsk;

  /// aiStop
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get aiStop;

  /// aiRegenerate
  ///
  /// In en, this message translates to:
  /// **'Regenerate'**
  String get aiRegenerate;

  /// aiCopy
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get aiCopy;

  /// aiCopied
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get aiCopied;

  /// aiClear
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get aiClear;

  /// aiIncludePrevious
  ///
  /// In en, this message translates to:
  /// **'Include previous lines'**
  String get aiIncludePrevious;

  /// aiPrivacy
  ///
  /// In en, this message translates to:
  /// **'Only text context is sent. No video, audio or file paths.'**
  String get aiPrivacy;

  /// aiNoKey
  ///
  /// In en, this message translates to:
  /// **'API key missing'**
  String get aiNoKey;

  /// aiLoading
  ///
  /// In en, this message translates to:
  /// **'Thinking…'**
  String get aiLoading;

  /// aiNoLine
  ///
  /// In en, this message translates to:
  /// **'No active subtitle.'**
  String get aiNoLine;

  /// aiQuestionHint
  ///
  /// In en, this message translates to:
  /// **'Ask about this line…'**
  String get aiQuestionHint;

  /// Hint shown for word actions without a selected word
  ///
  /// In en, this message translates to:
  /// **'Pause playback, hold Shift and hover a word in the subtitle. Then choose Ask AI in the dictionary.'**
  String get aiSelectWordHint;

  /// aiSend
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get aiSend;

  /// aiCacheHit
  ///
  /// In en, this message translates to:
  /// **'From cache'**
  String get aiCacheHit;

  /// aiClearHistory
  ///
  /// In en, this message translates to:
  /// **'Clear history'**
  String get aiClearHistory;

  /// aiClearCache
  ///
  /// In en, this message translates to:
  /// **'Clear cache'**
  String get aiClearCache;

  /// aiUsage
  ///
  /// In en, this message translates to:
  /// **'Tokens: {prompt} + {completion}'**
  String aiUsage(int prompt, int completion);

  /// dictionaryAskAi
  ///
  /// In en, this message translates to:
  /// **'Ask AI'**
  String get dictionaryAskAi;

  /// aiRetry
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get aiRetry;

  /// aiModelRequired
  ///
  /// In en, this message translates to:
  /// **'Model is required'**
  String get aiModelRequired;

  /// aiProfileSaved
  ///
  /// In en, this message translates to:
  /// **'Profile saved'**
  String get aiProfileSaved;

  /// aiDeleteConfirm
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String aiDeleteConfirm(String name);

  /// aiProfileName
  ///
  /// In en, this message translates to:
  /// **'Profile name'**
  String get aiProfileName;

  /// aiTemperature
  ///
  /// In en, this message translates to:
  /// **'Temperature'**
  String get aiTemperature;

  /// Reasoning effort selector label
  ///
  /// In en, this message translates to:
  /// **'Thinking effort'**
  String get aiThinkingEffort;

  /// Reasoning effort helper text
  ///
  /// In en, this message translates to:
  /// **'Default uses the provider setting. OpenCode Go DeepSeek supports low, high and max; unsupported levels may be rejected by the server.'**
  String get aiThinkingEffortHint;

  /// Use the provider default reasoning effort
  ///
  /// In en, this message translates to:
  /// **'Default (provider)'**
  String get aiThinkingDefault;

  /// Disable reasoning when supported
  ///
  /// In en, this message translates to:
  /// **'Off / none'**
  String get aiThinkingNone;

  /// Low reasoning effort
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get aiThinkingLow;

  /// Medium reasoning effort
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get aiThinkingMedium;

  /// High reasoning effort
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get aiThinkingHigh;

  /// Maximum reasoning effort
  ///
  /// In en, this message translates to:
  /// **'Max'**
  String get aiThinkingMax;

  /// aiMaxTokens
  ///
  /// In en, this message translates to:
  /// **'Max tokens'**
  String get aiMaxTokens;

  /// aiMaxTokensHint
  ///
  /// In en, this message translates to:
  /// **'Default: 4096. Increase it if responses get cut off.'**
  String get aiMaxTokensHint;

  /// Label for the optional AI request timeout field
  ///
  /// In en, this message translates to:
  /// **'Request timeout (seconds)'**
  String get aiRequestTimeout;

  /// Helper text explaining the AI request timeout
  ///
  /// In en, this message translates to:
  /// **'Blank: 120 s local, 30 s remote. Raise it for slow models.'**
  String get aiRequestTimeoutHint;

  /// aiLocalHint
  ///
  /// In en, this message translates to:
  /// **'Ollama and LM Studio run locally.'**
  String get aiLocalHint;

  /// aiSelectModel
  ///
  /// In en, this message translates to:
  /// **'Select model'**
  String get aiSelectModel;

  /// aiModels
  ///
  /// In en, this message translates to:
  /// **'Models'**
  String get aiModels;

  /// aiNoModels
  ///
  /// In en, this message translates to:
  /// **'No models returned.'**
  String get aiNoModels;

  /// aiThinking
  ///
  /// In en, this message translates to:
  /// **'AI is thinking…'**
  String get aiThinking;

  /// aiHistory
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get aiHistory;

  /// libraryAddShow
  ///
  /// In en, this message translates to:
  /// **'Add show'**
  String get libraryAddShow;

  /// libraryImportFolder
  ///
  /// In en, this message translates to:
  /// **'Import folder'**
  String get libraryImportFolder;

  /// librarySearch
  ///
  /// In en, this message translates to:
  /// **'Search library'**
  String get librarySearch;

  /// librarySort
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get librarySort;

  /// libraryFilter
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get libraryFilter;

  /// libraryAll
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get libraryAll;

  /// libraryWatching
  ///
  /// In en, this message translates to:
  /// **'Watching'**
  String get libraryWatching;

  /// libraryFinished
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get libraryFinished;

  /// libraryNotStarted
  ///
  /// In en, this message translates to:
  /// **'Not started'**
  String get libraryNotStarted;

  /// libraryContinue
  ///
  /// In en, this message translates to:
  /// **'Continue watching'**
  String get libraryContinue;

  /// libraryEpisodes
  ///
  /// In en, this message translates to:
  /// **'Episodes'**
  String get libraryEpisodes;

  /// libraryWatched
  ///
  /// In en, this message translates to:
  /// **'{count} watched'**
  String libraryWatched(int count);

  /// libraryNoShows
  ///
  /// In en, this message translates to:
  /// **'Your library is empty'**
  String get libraryNoShows;

  /// libraryNoShowsBody
  ///
  /// In en, this message translates to:
  /// **'Add a show from AniList or import a folder of episodes.'**
  String get libraryNoShowsBody;

  /// libraryNoEpisodes
  ///
  /// In en, this message translates to:
  /// **'No episodes yet'**
  String get libraryNoEpisodes;

  /// libraryAddEpisode
  ///
  /// In en, this message translates to:
  /// **'Add episode'**
  String get libraryAddEpisode;

  /// libraryEditShow
  ///
  /// In en, this message translates to:
  /// **'Edit show'**
  String get libraryEditShow;

  /// libraryDeleteShow
  ///
  /// In en, this message translates to:
  /// **'Delete show'**
  String get libraryDeleteShow;

  /// libraryDeleteShowConfirm
  ///
  /// In en, this message translates to:
  /// **'Delete {name} and all of its episodes?'**
  String libraryDeleteShowConfirm(String name);

  /// libraryPlay
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get libraryPlay;

  /// libraryMissing
  ///
  /// In en, this message translates to:
  /// **'Missing video'**
  String get libraryMissing;

  /// libraryRelink
  ///
  /// In en, this message translates to:
  /// **'Locate…'**
  String get libraryRelink;

  /// libraryRemoveEpisode
  ///
  /// In en, this message translates to:
  /// **'Remove episode'**
  String get libraryRemoveEpisode;

  /// libraryResetProgress
  ///
  /// In en, this message translates to:
  /// **'Reset progress'**
  String get libraryResetProgress;

  /// libraryEpisodeNumber
  ///
  /// In en, this message translates to:
  /// **'Episode number'**
  String get libraryEpisodeNumber;

  /// libraryEpisodeTitle
  ///
  /// In en, this message translates to:
  /// **'Episode title'**
  String get libraryEpisodeTitle;

  /// libraryAdd
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get libraryAdd;

  /// libraryManual
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get libraryManual;

  /// librarySearchAniList
  ///
  /// In en, this message translates to:
  /// **'AniList search'**
  String get librarySearchAniList;

  /// librarySearchHint
  ///
  /// In en, this message translates to:
  /// **'Search AniList…'**
  String get librarySearchHint;

  /// libraryNoResults
  ///
  /// In en, this message translates to:
  /// **'No results'**
  String get libraryNoResults;

  /// libraryImportFolderTitle
  ///
  /// In en, this message translates to:
  /// **'Import folder'**
  String get libraryImportFolderTitle;

  /// libraryImportPreview
  ///
  /// In en, this message translates to:
  /// **'Import preview'**
  String get libraryImportPreview;

  /// libraryImportShows
  ///
  /// In en, this message translates to:
  /// **'Shows'**
  String get libraryImportShows;

  /// libraryImportEpisodes
  ///
  /// In en, this message translates to:
  /// **'Episodes'**
  String get libraryImportEpisodes;

  /// libraryImportSubtitles
  ///
  /// In en, this message translates to:
  /// **'Subtitles'**
  String get libraryImportSubtitles;

  /// libraryImportSkipped
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get libraryImportSkipped;

  /// libraryImportDone
  ///
  /// In en, this message translates to:
  /// **'Import finished'**
  String get libraryImportDone;

  /// libraryImport
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get libraryImport;

  /// libraryScanning
  ///
  /// In en, this message translates to:
  /// **'Scanning…'**
  String get libraryScanning;

  /// librarySelectFolder
  ///
  /// In en, this message translates to:
  /// **'Select folder'**
  String get librarySelectFolder;

  /// libraryDescription
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get libraryDescription;

  /// libraryGenres
  ///
  /// In en, this message translates to:
  /// **'Genres'**
  String get libraryGenres;

  /// libraryYear
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get libraryYear;

  /// librarySource
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get librarySource;

  /// libraryOpenPlayer
  ///
  /// In en, this message translates to:
  /// **'Open in player'**
  String get libraryOpenPlayer;

  /// libraryEditTitle
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get libraryEditTitle;

  /// libraryEditNative
  ///
  /// In en, this message translates to:
  /// **'Native title'**
  String get libraryEditNative;

  /// libraryEditRomaji
  ///
  /// In en, this message translates to:
  /// **'Romaji title'**
  String get libraryEditRomaji;

  /// libraryEditYear
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get libraryEditYear;

  /// libraryEditEpisodes
  ///
  /// In en, this message translates to:
  /// **'Total episodes'**
  String get libraryEditEpisodes;

  /// libraryEditCoverUrl
  ///
  /// In en, this message translates to:
  /// **'Cover image URL'**
  String get libraryEditCoverUrl;

  /// libraryEditCoverHint
  ///
  /// In en, this message translates to:
  /// **'Direct link to a JPG, PNG or WebP image'**
  String get libraryEditCoverHint;

  /// libraryCoverFetchFailed
  ///
  /// In en, this message translates to:
  /// **'Could not download the cover image'**
  String get libraryCoverFetchFailed;

  /// Label for the optional manual show cover picker
  ///
  /// In en, this message translates to:
  /// **'Cover image'**
  String get libraryCoverLabel;

  /// Hint for the optional manual show cover picker
  ///
  /// In en, this message translates to:
  /// **'Optional. Choose a JPG, PNG or WebP image.'**
  String get libraryCoverHint;

  /// Button that opens the cover image picker
  ///
  /// In en, this message translates to:
  /// **'Choose image'**
  String get libraryChooseCover;

  /// Button that clears the selected manual cover
  ///
  /// In en, this message translates to:
  /// **'Clear cover'**
  String get libraryClearCover;

  /// Semantics label for the manual cover preview
  ///
  /// In en, this message translates to:
  /// **'Cover preview'**
  String get libraryCoverPreview;

  /// Error shown when the selected cover has an unsupported extension
  ///
  /// In en, this message translates to:
  /// **'Unsupported image format. Choose a JPG, PNG or WebP file.'**
  String get libraryCoverUnsupported;

  /// Error shown when the selected cover cannot be decoded
  ///
  /// In en, this message translates to:
  /// **'This image could not be read. Choose a different file.'**
  String get libraryCoverInvalid;

  /// Error shown when storing the manual cover fails
  ///
  /// In en, this message translates to:
  /// **'Could not save the cover image.'**
  String get libraryCoverSaveFailed;

  /// libraryContinueEmpty
  ///
  /// In en, this message translates to:
  /// **'Start watching to see continue watching here.'**
  String get libraryContinueEmpty;

  /// librarySubtitles
  ///
  /// In en, this message translates to:
  /// **'Subs'**
  String get librarySubtitles;

  /// libraryNoSubs
  ///
  /// In en, this message translates to:
  /// **'No subs'**
  String get libraryNoSubs;

  /// libraryDuration
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get libraryDuration;

  /// homeContinue
  ///
  /// In en, this message translates to:
  /// **'Continue watching'**
  String get homeContinue;

  /// homeLibrary
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get homeLibrary;

  /// settingsTitle
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// settingsAppearance
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// settingsPlayer
  ///
  /// In en, this message translates to:
  /// **'Player'**
  String get settingsPlayer;

  /// settingsSubtitles
  ///
  /// In en, this message translates to:
  /// **'Subtitles'**
  String get settingsSubtitles;

  /// settingsPlayback
  ///
  /// In en, this message translates to:
  /// **'Playback'**
  String get settingsPlayback;

  /// settingsSrs
  ///
  /// In en, this message translates to:
  /// **'SRS'**
  String get settingsSrs;

  /// settingsDictionary
  ///
  /// In en, this message translates to:
  /// **'Dictionary'**
  String get settingsDictionary;

  /// settingsAi
  ///
  /// In en, this message translates to:
  /// **'AI'**
  String get settingsAi;

  /// settingsLibrary
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get settingsLibrary;

  /// settingsData
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get settingsData;

  /// settingsShortcuts
  ///
  /// In en, this message translates to:
  /// **'Shortcuts'**
  String get settingsShortcuts;

  /// settingsAbout
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAbout;

  /// settingsLanguage
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// settingsTheme
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// settingsThemeDark
  ///
  /// In en, this message translates to:
  /// **'Crocodile dark'**
  String get settingsThemeDark;

  /// settingsShowFurigana
  ///
  /// In en, this message translates to:
  /// **'Show furigana'**
  String get settingsShowFurigana;

  /// settingsAutoplayAudio
  ///
  /// In en, this message translates to:
  /// **'Autoplay audio'**
  String get settingsAutoplayAudio;

  /// Toggle for pausing playback when a dictionary popup opens
  ///
  /// In en, this message translates to:
  /// **'Pause on dictionary lookup'**
  String get settingsAutoPauseOnLookup;

  /// Description of the auto-pause-on-lookup toggle
  ///
  /// In en, this message translates to:
  /// **'Pause when a lookup opens while the video is playing. Playback does not resume automatically.'**
  String get settingsAutoPauseOnLookupDesc;

  /// settingsSubtitleSize
  ///
  /// In en, this message translates to:
  /// **'Subtitle size'**
  String get settingsSubtitleSize;

  /// settingsSubtitleFont
  ///
  /// In en, this message translates to:
  /// **'Subtitle font'**
  String get settingsSubtitleFont;

  /// settingsFontBundled
  ///
  /// In en, this message translates to:
  /// **'Bundled Noto Sans JP'**
  String get settingsFontBundled;

  /// settingsImportFont
  ///
  /// In en, this message translates to:
  /// **'Import font…'**
  String get settingsImportFont;

  /// settingsFontImported
  ///
  /// In en, this message translates to:
  /// **'Font imported'**
  String get settingsFontImported;

  /// settingsDayCutover
  ///
  /// In en, this message translates to:
  /// **'Day cutover hour'**
  String get settingsDayCutover;

  /// settingsOpenDictionary
  ///
  /// In en, this message translates to:
  /// **'Manage dictionaries'**
  String get settingsOpenDictionary;

  /// settingsOpenAi
  ///
  /// In en, this message translates to:
  /// **'Manage AI profiles'**
  String get settingsOpenAi;

  /// settingsIncludePrevious
  ///
  /// In en, this message translates to:
  /// **'Include previous lines in AI context'**
  String get settingsIncludePrevious;

  /// settingsClearAiCache
  ///
  /// In en, this message translates to:
  /// **'Clear AI cache'**
  String get settingsClearAiCache;

  /// settingsClearAiHistory
  ///
  /// In en, this message translates to:
  /// **'Clear AI history'**
  String get settingsClearAiHistory;

  /// settingsOpenLibrary
  ///
  /// In en, this message translates to:
  /// **'Open library'**
  String get settingsOpenLibrary;

  /// settingsMediaUsage
  ///
  /// In en, this message translates to:
  /// **'Media usage'**
  String get settingsMediaUsage;

  /// settingsCollectGarbage
  ///
  /// In en, this message translates to:
  /// **'Collect media garbage'**
  String get settingsCollectGarbage;

  /// settingsVerifyMedia
  ///
  /// In en, this message translates to:
  /// **'Verify media'**
  String get settingsVerifyMedia;

  /// settingsVacuum
  ///
  /// In en, this message translates to:
  /// **'Vacuum database'**
  String get settingsVacuum;

  /// settingsBackup
  ///
  /// In en, this message translates to:
  /// **'Create backup'**
  String get settingsBackup;

  /// settingsRestore
  ///
  /// In en, this message translates to:
  /// **'Restore backup…'**
  String get settingsRestore;

  /// settingsResetData
  ///
  /// In en, this message translates to:
  /// **'Reset user data'**
  String get settingsResetData;

  /// settingsBackupDone
  ///
  /// In en, this message translates to:
  /// **'Backup created'**
  String get settingsBackupDone;

  /// settingsRestoreStaged
  ///
  /// In en, this message translates to:
  /// **'Backup staged — restart Andillo to apply'**
  String get settingsRestoreStaged;

  /// settingsRestoreFailed
  ///
  /// In en, this message translates to:
  /// **'Restore failed'**
  String get settingsRestoreFailed;

  /// settingsResetConfirm
  ///
  /// In en, this message translates to:
  /// **'Delete library, notes, cards, media, reviews and AI data? This cannot be undone.'**
  String get settingsResetConfirm;

  /// settingsResetDone
  ///
  /// In en, this message translates to:
  /// **'User data deleted'**
  String get settingsResetDone;

  /// settingsGarbageDone
  ///
  /// In en, this message translates to:
  /// **'Removed {count} orphan media files'**
  String settingsGarbageDone(int count);

  /// settingsVerifyDone
  ///
  /// In en, this message translates to:
  /// **'All media files are present'**
  String get settingsVerifyDone;

  /// settingsVerifyMissing
  ///
  /// In en, this message translates to:
  /// **'{count} media files are missing'**
  String settingsVerifyMissing(int count);

  /// settingsShortcutReveal
  ///
  /// In en, this message translates to:
  /// **'Show answer'**
  String get settingsShortcutReveal;

  /// settingsShortcutAgain
  ///
  /// In en, this message translates to:
  /// **'Again'**
  String get settingsShortcutAgain;

  /// settingsShortcutHard
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get settingsShortcutHard;

  /// settingsShortcutGood
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get settingsShortcutGood;

  /// settingsShortcutEasy
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get settingsShortcutEasy;

  /// settingsShortcutUndo
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get settingsShortcutUndo;

  /// settingsShortcutChange
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get settingsShortcutChange;

  /// settingsShortcutConflict
  ///
  /// In en, this message translates to:
  /// **'Shortcut already used by {name}'**
  String settingsShortcutConflict(String name);

  /// settingsShortcutReset
  ///
  /// In en, this message translates to:
  /// **'Reset shortcuts'**
  String get settingsShortcutReset;

  /// settingsDiagnostics
  ///
  /// In en, this message translates to:
  /// **'Diagnostics'**
  String get settingsDiagnostics;

  /// settingsCopyDiagnostics
  ///
  /// In en, this message translates to:
  /// **'Copy diagnostics'**
  String get settingsCopyDiagnostics;

  /// settingsOpenDataFolder
  ///
  /// In en, this message translates to:
  /// **'Open data folder'**
  String get settingsOpenDataFolder;

  /// settingsAboutVersion
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get settingsAboutVersion;

  /// settingsAboutSchema
  ///
  /// In en, this message translates to:
  /// **'Database schema'**
  String get settingsAboutSchema;

  /// settingsAboutDatabase
  ///
  /// In en, this message translates to:
  /// **'Database size'**
  String get settingsAboutDatabase;

  /// settingsAboutFfmpeg
  ///
  /// In en, this message translates to:
  /// **'ffmpeg'**
  String get settingsAboutFfmpeg;

  /// settingsAboutMedia
  ///
  /// In en, this message translates to:
  /// **'Media files'**
  String get settingsAboutMedia;

  /// settingsPrivacy
  ///
  /// In en, this message translates to:
  /// **'Settings are stored locally.'**
  String get settingsPrivacy;

  /// Choose file
  ///
  /// In en, this message translates to:
  /// **'Choose file…'**
  String get libraryChooseFile;

  /// Home navigation
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// Paused dictionary hint
  ///
  /// In en, this message translates to:
  /// **'Paused — hold Shift and hover a word to open the dictionary'**
  String get playerPausedLookupHint;

  /// libraryThumbnail
  ///
  /// In en, this message translates to:
  /// **'Thumbnail'**
  String get libraryThumbnail;

  /// libraryGenerateThumbnail
  ///
  /// In en, this message translates to:
  /// **'Generate thumbnail'**
  String get libraryGenerateThumbnail;

  /// libraryGenerateThumbnails
  ///
  /// In en, this message translates to:
  /// **'Generate all thumbnails'**
  String get libraryGenerateThumbnails;

  /// Embedded subtitle source label
  ///
  /// In en, this message translates to:
  /// **'Embedded subtitles'**
  String get playerSubtitlesEmbedded;

  /// Embedded subtitle extraction failure
  ///
  /// In en, this message translates to:
  /// **'Could not load embedded subtitles: {error}'**
  String playerSubtitlesFailed(String error);

  /// Tooltip for overflow/icon-only action menus
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get commonMoreActions;

  /// Mascot speech bubble in the idle AI tutor state
  ///
  /// In en, this message translates to:
  /// **'I\'m here — pick an action or ask a question.'**
  String get aiMascotIdle;

  /// Mascot speech bubble while the AI is streaming
  ///
  /// In en, this message translates to:
  /// **'Thinking…'**
  String get aiMascotThinking;

  /// Mascot speech bubble when an answer is ready
  ///
  /// In en, this message translates to:
  /// **'Here\'s what I found.'**
  String get aiMascotAnswer;

  /// Mascot speech bubble for a correct quiz answer
  ///
  /// In en, this message translates to:
  /// **'Nice! That\'s correct.'**
  String get aiMascotQuizCorrect;

  /// Mascot speech bubble for an incorrect quiz answer
  ///
  /// In en, this message translates to:
  /// **'Not quite — let\'s see why.'**
  String get aiMascotQuizIncorrect;

  /// Mascot speech bubble for AI tutor errors
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again or check the settings.'**
  String get aiMascotError;

  /// Accessibility settings section title
  ///
  /// In en, this message translates to:
  /// **'Accessibility'**
  String get settingsAccessibility;

  /// Toggle for AI mascot decorations
  ///
  /// In en, this message translates to:
  /// **'Mascot in the AI panel'**
  String get settingsMascot;

  /// Description of the AI mascot toggle
  ///
  /// In en, this message translates to:
  /// **'Show the crocodile and hint bubbles in the AI tutor.'**
  String get settingsMascotDesc;

  /// Toggle for reduced motion
  ///
  /// In en, this message translates to:
  /// **'Reduce motion'**
  String get settingsReducedMotion;

  /// Description of the reduced motion option
  ///
  /// In en, this message translates to:
  /// **'Stop banner rotation and non-essential animations.'**
  String get settingsReducedMotionDesc;

  /// Toggle for high contrast mode
  ///
  /// In en, this message translates to:
  /// **'High contrast'**
  String get settingsHighContrast;

  /// Description of high contrast mode
  ///
  /// In en, this message translates to:
  /// **'Brighten text and borders over banner artwork.'**
  String get settingsHighContrastDesc;

  /// UI text scale slider label
  ///
  /// In en, this message translates to:
  /// **'Text scale: {value}×'**
  String settingsTextScale(String value);

  /// Cloud sync screen title
  ///
  /// In en, this message translates to:
  /// **'Cloud sync'**
  String get syncTitle;

  /// Cloud sync explanation
  ///
  /// In en, this message translates to:
  /// **'Sync a whole-database snapshot through a folder managed by your cloud provider.'**
  String get syncDescription;

  /// Sync folder label
  ///
  /// In en, this message translates to:
  /// **'Sync folder'**
  String get syncFolder;

  /// Choose sync folder button
  ///
  /// In en, this message translates to:
  /// **'Choose folder'**
  String get syncChooseFolder;

  /// No sync folder configured
  ///
  /// In en, this message translates to:
  /// **'No sync folder configured.'**
  String get syncNoFolder;

  /// Upload cloud snapshot button
  ///
  /// In en, this message translates to:
  /// **'Upload snapshot'**
  String get syncUpload;

  /// Restore cloud snapshot button
  ///
  /// In en, this message translates to:
  /// **'Restore from cloud'**
  String get syncRestore;

  /// No cloud snapshot found
  ///
  /// In en, this message translates to:
  /// **'No cloud snapshot found.'**
  String get syncNoRemote;

  /// Last upload time label
  ///
  /// In en, this message translates to:
  /// **'Last upload'**
  String get syncLastUpload;

  /// Local database modified time label
  ///
  /// In en, this message translates to:
  /// **'Local database modified'**
  String get syncLocalModified;

  /// Cloud snapshot modified time label
  ///
  /// In en, this message translates to:
  /// **'Cloud snapshot modified'**
  String get syncRemoteModified;

  /// Upload completed
  ///
  /// In en, this message translates to:
  /// **'Snapshot uploaded'**
  String get syncUploadDone;

  /// Cloud restore staged
  ///
  /// In en, this message translates to:
  /// **'Cloud snapshot staged — restart Andillo to apply'**
  String get syncRestoreStaged;

  /// Cloud restore confirmation
  ///
  /// In en, this message translates to:
  /// **'Replace the local database and media with the cloud snapshot on the next start?'**
  String get syncRestoreConfirm;

  /// Local data newer warning
  ///
  /// In en, this message translates to:
  /// **'Local data is newer than the cloud snapshot.'**
  String get syncLocalNewer;

  /// Cloud data newer warning
  ///
  /// In en, this message translates to:
  /// **'The cloud snapshot is newer than local data.'**
  String get syncRemoteNewer;

  /// Snapshot sync warning
  ///
  /// In en, this message translates to:
  /// **'Snapshot sync replaces the whole database. Close Andillo on other devices before uploading.'**
  String get syncWarning;

  /// Folder sync backend option
  ///
  /// In en, this message translates to:
  /// **'Cloud folder'**
  String get syncBackendFolder;

  /// WebDAV sync backend option
  ///
  /// In en, this message translates to:
  /// **'WebDAV'**
  String get syncBackendWebDav;

  /// WebDAV sync explanation
  ///
  /// In en, this message translates to:
  /// **'Upload a whole-database snapshot to a WebDAV server such as Nextcloud or ownCloud. The password is kept in the system keychain, never in the database.'**
  String get syncDescriptionWebDav;

  /// WebDAV server URL field label
  ///
  /// In en, this message translates to:
  /// **'Server URL'**
  String get syncWebDavServerUrl;

  /// WebDAV server URL field hint
  ///
  /// In en, this message translates to:
  /// **'For example https://cloud.example.com/remote.php/dav/files/me'**
  String get syncWebDavServerUrlHint;

  /// WebDAV remote folder field label
  ///
  /// In en, this message translates to:
  /// **'Remote folder'**
  String get syncWebDavRemotePath;

  /// WebDAV remote folder field hint
  ///
  /// In en, this message translates to:
  /// **'Folder inside the WebDAV account, for example Andillo'**
  String get syncWebDavRemotePathHint;

  /// WebDAV username field label
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get syncWebDavUsername;

  /// WebDAV password field label
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get syncWebDavPassword;

  /// WebDAV password stored indicator
  ///
  /// In en, this message translates to:
  /// **'A password is stored in the system keychain.'**
  String get syncWebDavPasswordStored;

  /// WebDAV password missing indicator
  ///
  /// In en, this message translates to:
  /// **'No password stored yet.'**
  String get syncWebDavPasswordMissing;

  /// Save WebDAV settings button
  ///
  /// In en, this message translates to:
  /// **'Save WebDAV settings'**
  String get syncWebDavSave;

  /// WebDAV settings saved confirmation
  ///
  /// In en, this message translates to:
  /// **'WebDAV settings saved'**
  String get syncWebDavSaved;

  /// Clear stored WebDAV password button
  ///
  /// In en, this message translates to:
  /// **'Clear password'**
  String get syncWebDavClearPassword;

  /// WebDAV password removed confirmation
  ///
  /// In en, this message translates to:
  /// **'Stored WebDAV password removed'**
  String get syncWebDavPasswordCleared;

  /// Test WebDAV connection button
  ///
  /// In en, this message translates to:
  /// **'Test connection'**
  String get syncWebDavTest;

  /// WebDAV test success message
  ///
  /// In en, this message translates to:
  /// **'Connection works and the remote folder exists.'**
  String get syncWebDavTestOk;

  /// WebDAV server reachable but remote folder missing
  ///
  /// In en, this message translates to:
  /// **'Signed in, but the remote folder does not exist. Create it in your cloud app or adjust the path.'**
  String get syncWebDavTestPathMissing;

  /// WebDAV test failure prefix
  ///
  /// In en, this message translates to:
  /// **'Connection failed'**
  String get syncWebDavTestFailed;

  /// WebDAV plain HTTP security warning
  ///
  /// In en, this message translates to:
  /// **'Plain HTTP is only allowed for localhost. Use HTTPS for remote servers.'**
  String get syncWebDavHttpWarning;

  /// WebDAV remote snapshot size label
  ///
  /// In en, this message translates to:
  /// **'Cloud snapshot size'**
  String get syncWebDavRemoteSize;

  /// Mobile export screen title
  ///
  /// In en, this message translates to:
  /// **'Mobile export'**
  String get mobileExportTitle;

  /// Mobile export explanation
  ///
  /// In en, this message translates to:
  /// **'Export a deck as a single HTML file for read-only browsing on a phone.'**
  String get mobileExportDescription;

  /// Deck selection label
  ///
  /// In en, this message translates to:
  /// **'Deck'**
  String get mobileExportChooseDeck;

  /// Export mobile HTML button
  ///
  /// In en, this message translates to:
  /// **'Export HTML'**
  String get mobileExportButton;

  /// Export completed message
  ///
  /// In en, this message translates to:
  /// **'Mobile card browser exported'**
  String get mobileExportDone;

  /// Mobile export limitation note
  ///
  /// In en, this message translates to:
  /// **'This export is read-only and works offline. It is not the native mobile app yet.'**
  String get mobileExportWarning;

  /// Open the phone access screen from the mobile export screen
  ///
  /// In en, this message translates to:
  /// **'Browse on phone'**
  String get mobileBrowseOnPhone;

  /// Settings section for the LAN phone card browser
  ///
  /// In en, this message translates to:
  /// **'Phone access'**
  String get settingsPhone;

  /// Phone access screen title
  ///
  /// In en, this message translates to:
  /// **'Phone access'**
  String get mobileServerTitle;

  /// Phone access screen explanation
  ///
  /// In en, this message translates to:
  /// **'Browse this deck from your phone\'s browser over the local network. The phone can only read cards.'**
  String get mobileServerDescription;

  /// Deck selection label for phone access
  ///
  /// In en, this message translates to:
  /// **'Deck'**
  String get mobileServerChooseDeck;

  /// HTTP port field label
  ///
  /// In en, this message translates to:
  /// **'Port'**
  String get mobileServerPort;

  /// Invalid phone server port warning
  ///
  /// In en, this message translates to:
  /// **'Enter a port between 1 and 65535.'**
  String get mobileServerInvalidPort;

  /// Start the LAN card server
  ///
  /// In en, this message translates to:
  /// **'Start phone server'**
  String get mobileServerStart;

  /// Stop the LAN card server
  ///
  /// In en, this message translates to:
  /// **'Stop server'**
  String get mobileServerStop;

  /// Server startup progress label
  ///
  /// In en, this message translates to:
  /// **'Starting server…'**
  String get mobileServerStarting;

  /// Server running status with the actual port
  ///
  /// In en, this message translates to:
  /// **'Server running on port {port}'**
  String mobileServerRunning(int port);

  /// Server stopped status
  ///
  /// In en, this message translates to:
  /// **'Server stopped'**
  String get mobileServerStopped;

  /// Label for a local network URL
  ///
  /// In en, this message translates to:
  /// **'LAN address'**
  String get mobileServerLanUrl;

  /// Label for the tokenized phone URL
  ///
  /// In en, this message translates to:
  /// **'Phone link (includes access token)'**
  String get mobileServerTokenUrl;

  /// Label for the loopback URL
  ///
  /// In en, this message translates to:
  /// **'This computer'**
  String get mobileServerLocalUrl;

  /// Copy the tokenized phone link
  ///
  /// In en, this message translates to:
  /// **'Copy link'**
  String get mobileServerCopy;

  /// Phone link copied confirmation
  ///
  /// In en, this message translates to:
  /// **'Phone link copied'**
  String get mobileServerCopied;

  /// Phone access empty deck state
  ///
  /// In en, this message translates to:
  /// **'Create or import a deck before starting phone access.'**
  String get mobileServerNoDeck;

  /// Open the decks screen from phone access
  ///
  /// In en, this message translates to:
  /// **'Open decks'**
  String get mobileServerOpenDecks;

  /// No LAN interface warning
  ///
  /// In en, this message translates to:
  /// **'No LAN address was detected. Connect to Wi-Fi or Ethernet, or use this computer\'s local address.'**
  String get mobileServerNoNetwork;

  /// Phone server read-only reminder
  ///
  /// In en, this message translates to:
  /// **'Read-only: grading, editing, mining and settings stay on the desktop.'**
  String get mobileServerReadOnly;

  /// PWA and home-screen shortcut guidance
  ///
  /// In en, this message translates to:
  /// **'On the phone, open the link and choose “Add to Home Screen”. Full offline caching needs HTTPS; over plain LAN HTTP the browser may add a simple shortcut instead.'**
  String get mobileServerPwaHint;

  /// Phone server startup error
  ///
  /// In en, this message translates to:
  /// **'Could not start the phone server: {error}'**
  String mobileServerError(String error);

  /// Label for the LAN interface selector
  ///
  /// In en, this message translates to:
  /// **'Network interface'**
  String get mobileServerInterface;

  /// Helper text under the interface selector
  ///
  /// In en, this message translates to:
  /// **'Pick the Wi-Fi or Ethernet address your phone can reach, or listen on all interfaces.'**
  String get mobileServerInterfaceHint;

  /// Interface selector option that listens on every address
  ///
  /// In en, this message translates to:
  /// **'All interfaces'**
  String get mobileServerInterfaceAny;

  /// Badge on the recommended phone link
  ///
  /// In en, this message translates to:
  /// **'Recommended'**
  String get mobileServerRecommended;

  /// Heading for server diagnostics
  ///
  /// In en, this message translates to:
  /// **'Server diagnostics'**
  String get mobileServerDiagnostics;

  /// Bound address and port
  ///
  /// In en, this message translates to:
  /// **'Listening on {address}:{port}'**
  String mobileServerBindAddress(String address, int port);

  /// Heading for the reachability check
  ///
  /// In en, this message translates to:
  /// **'Phone check'**
  String get mobileServerPhoneCheck;

  /// Explains the public health check URL
  ///
  /// In en, this message translates to:
  /// **'Open this address in the phone browser to confirm it reaches the computer:'**
  String get mobileServerPhoneCheckHint;

  /// Number of requests the server has served
  ///
  /// In en, this message translates to:
  /// **'Requests received: {count}'**
  String mobileServerRequestCount(int count);

  /// Time and IP of the last request
  ///
  /// In en, this message translates to:
  /// **'Last request: {time} · {ip}'**
  String mobileServerLastRequest(String time, String ip);

  /// Shown before the phone has contacted the server
  ///
  /// In en, this message translates to:
  /// **'No request from the phone yet. If the link does not open, check the troubleshooting list.'**
  String get mobileServerNoRequests;

  /// Refreshes request counters
  ///
  /// In en, this message translates to:
  /// **'Refresh diagnostics'**
  String get mobileServerRefreshDiagnostics;

  /// Heading for the UFW firewall helper
  ///
  /// In en, this message translates to:
  /// **'Firewall'**
  String get mobileServerFirewallTitle;

  /// Warning shown when UFW is enabled without an allow rule
  ///
  /// In en, this message translates to:
  /// **'Firewall may be blocking port {port}. The phone cannot connect until the port is allowed.'**
  String mobileServerFirewallWarning(int port);

  /// Warning shown when the UFW rule list is not readable
  ///
  /// In en, this message translates to:
  /// **'UFW is enabled. Andillo cannot read its rule list, so port {port} may be blocked.'**
  String mobileServerFirewallUnreadable(int port);

  /// Shown when UFW already has an allow rule for the port
  ///
  /// In en, this message translates to:
  /// **'UFW is enabled and port {port} is already allowed.'**
  String mobileServerFirewallAllowed(int port);

  /// Reminder when UFW allows the port but no phone request arrived
  ///
  /// In en, this message translates to:
  /// **'Requests from the phone are still at 0. Make sure the phone uses the interface it can reach.'**
  String get mobileServerFirewallZeroRequests;

  /// Button that runs pkexec ufw allow
  ///
  /// In en, this message translates to:
  /// **'Allow port in firewall'**
  String get mobileServerAllowPort;

  /// Progress label while waiting for polkit
  ///
  /// In en, this message translates to:
  /// **'Allowing port {port}…'**
  String mobileServerAllowingPort(int port);

  /// Success message after the firewall rule was added
  ///
  /// In en, this message translates to:
  /// **'Port {port} allowed'**
  String mobileServerPortAllowed(int port);

  /// Shown when the firewall helper runs on another platform
  ///
  /// In en, this message translates to:
  /// **'The firewall helper is only available on Linux.'**
  String get mobileServerFirewallUnsupported;

  /// Error when the ufw executable is missing
  ///
  /// In en, this message translates to:
  /// **'UFW was not found on this computer.'**
  String get mobileServerFirewallUfwMissing;

  /// Error when polkit's pkexec is missing
  ///
  /// In en, this message translates to:
  /// **'pkexec was not found. Run the command below in a terminal instead.'**
  String get mobileServerFirewallPkexecMissing;

  /// Error when the polkit prompt was dismissed
  ///
  /// In en, this message translates to:
  /// **'The firewall change was cancelled. If no password prompt appeared, Cinnamon may not have a polkit agent running — try the password dialog or terminal button below.'**
  String get mobileServerFirewallCancelled;

  /// Error when pkexec reports that no polkit agent is available
  ///
  /// In en, this message translates to:
  /// **'No polkit authentication agent was found. Cinnamon may not be running one; use the password dialog or terminal button below.'**
  String get mobileServerFirewallNoAgent;

  /// Fallback hint shown after a pkexec failure
  ///
  /// In en, this message translates to:
  /// **'If no password prompt appears, Cinnamon may not have a polkit agent running. Try the password dialog or terminal button below.'**
  String get mobileServerFirewallPolkitHint;

  /// Error when no graphical askpass helper is installed
  ///
  /// In en, this message translates to:
  /// **'zenity or kdialog was not found. Run the command below manually.'**
  String get mobileServerFirewallAskpassMissing;

  /// Button that runs sudo -A with a zenity/kdialog askpass helper
  ///
  /// In en, this message translates to:
  /// **'Use password dialog'**
  String get mobileServerUsePasswordDialog;

  /// Progress label while the askpass dialog is open
  ///
  /// In en, this message translates to:
  /// **'Waiting for password…'**
  String get mobileServerUsingPasswordDialog;

  /// Explains the graphical askpass fallback
  ///
  /// In en, this message translates to:
  /// **'Opens a graphical sudo password prompt (zenity or kdialog).'**
  String get mobileServerPasswordDialogHint;

  /// Error when the graphical sudo password prompt was dismissed
  ///
  /// In en, this message translates to:
  /// **'The password dialog was cancelled. The firewall was not changed.'**
  String get mobileServerFirewallPasswordCancelled;

  /// Button that opens a terminal with the sudo ufw command
  ///
  /// In en, this message translates to:
  /// **'Open terminal to allow port'**
  String get mobileServerOpenTerminal;

  /// Progress label while the terminal is starting
  ///
  /// In en, this message translates to:
  /// **'Opening terminal…'**
  String get mobileServerOpeningTerminal;

  /// Confirmation after the terminal fallback was launched
  ///
  /// In en, this message translates to:
  /// **'Terminal opened. Enter your password there to allow the port.'**
  String get mobileServerTerminalOpened;

  /// Error when the terminal fallback could not be launched
  ///
  /// In en, this message translates to:
  /// **'Could not open a terminal. Run the command below manually.'**
  String get mobileServerTerminalError;

  /// Generic firewall error
  ///
  /// In en, this message translates to:
  /// **'Could not allow port {port}: {error}'**
  String mobileServerFirewallError(int port, String error);

  /// Label before the manual sudo ufw command
  ///
  /// In en, this message translates to:
  /// **'Or run this command in a terminal:'**
  String get mobileServerManualCommand;

  /// Copy the manual firewall command
  ///
  /// In en, this message translates to:
  /// **'Copy command'**
  String get mobileServerCopyCommand;

  /// Confirmation after copying the firewall command
  ///
  /// In en, this message translates to:
  /// **'Command copied'**
  String get mobileServerCommandCopied;

  /// Hint when Ethernet and Wi-Fi share a /24 subnet
  ///
  /// In en, this message translates to:
  /// **'Two interfaces share the same subnet. The phone must be on that LAN; use only the address the phone can actually reach.'**
  String get mobileServerSharedSubnetHint;

  /// Troubleshooting section heading
  ///
  /// In en, this message translates to:
  /// **'Phone cannot open the link?'**
  String get mobileServerTroubleshooting;

  /// Troubleshooting tip about choosing the right address
  ///
  /// In en, this message translates to:
  /// **'Use the 192.168.x or 10.x link — never 127.0.0.1 or a 172.x Docker address.'**
  String get mobileServerTipSameNetwork;

  /// Troubleshooting tip about network isolation
  ///
  /// In en, this message translates to:
  /// **'Phone and computer must be on the same Wi-Fi/VLAN; guest networks are often isolated.'**
  String get mobileServerTipSameWifi;

  /// Troubleshooting tip about the firewall
  ///
  /// In en, this message translates to:
  /// **'Allow TCP port {port} in the computer firewall.'**
  String mobileServerTipFirewall(int port);

  /// Troubleshooting tip about VPN/AP isolation
  ///
  /// In en, this message translates to:
  /// **'Turn off VPN or AP isolation, then try the link again.'**
  String get mobileServerTipVpn;

  /// onboardingTitle
  ///
  /// In en, this message translates to:
  /// **'Set up Andillo'**
  String get onboardingTitle;

  /// onboardingSkipSetup
  ///
  /// In en, this message translates to:
  /// **'Skip setup'**
  String get onboardingSkipSetup;

  /// onboardingBack
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get onboardingBack;

  /// onboardingNext
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get onboardingNext;

  /// onboardingSkipStep
  ///
  /// In en, this message translates to:
  /// **'Skip this step'**
  String get onboardingSkipStep;

  /// onboardingFinish
  ///
  /// In en, this message translates to:
  /// **'Start learning'**
  String get onboardingFinish;

  /// onboardingStepOf
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String onboardingStepOf(int current, int total);

  /// onboardingOptional
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get onboardingOptional;

  /// onboardingLoading
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get onboardingLoading;

  /// onboardingWelcomeTitle
  ///
  /// In en, this message translates to:
  /// **'Welcome to Andillo'**
  String get onboardingWelcomeTitle;

  /// onboardingWelcomeBody
  ///
  /// In en, this message translates to:
  /// **'Andillo turns anime you already watch into a steady Japanese study habit. This short setup gets the essentials ready; you can skip anything and come back later from Settings.'**
  String get onboardingWelcomeBody;

  /// onboardingLoopTitle
  ///
  /// In en, this message translates to:
  /// **'The core loop'**
  String get onboardingLoopTitle;

  /// onboardingLoopWatch
  ///
  /// In en, this message translates to:
  /// **'Watch'**
  String get onboardingLoopWatch;

  /// onboardingLoopHover
  ///
  /// In en, this message translates to:
  /// **'Hover a word'**
  String get onboardingLoopHover;

  /// onboardingLoopMine
  ///
  /// In en, this message translates to:
  /// **'Mine a card'**
  String get onboardingLoopMine;

  /// onboardingLoopReview
  ///
  /// In en, this message translates to:
  /// **'Review daily'**
  String get onboardingLoopReview;

  /// onboardingLanguageTitle
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get onboardingLanguageTitle;

  /// onboardingLanguageBody
  ///
  /// In en, this message translates to:
  /// **'The interface and AI explanations use this language. Japanese text, readings and dictionary headwords stay in Japanese.'**
  String get onboardingLanguageBody;

  /// onboardingDictionaryTitle
  ///
  /// In en, this message translates to:
  /// **'Add a dictionary'**
  String get onboardingDictionaryTitle;

  /// onboardingDictionaryBody
  ///
  /// In en, this message translates to:
  /// **'Import a Yomitan dictionary ZIP so hovering subtitles can show definitions. You can import more dictionaries later.'**
  String get onboardingDictionaryBody;

  /// onboardingDictionaryImport
  ///
  /// In en, this message translates to:
  /// **'Import Yomitan ZIP'**
  String get onboardingDictionaryImport;

  /// onboardingOpenDictionary
  ///
  /// In en, this message translates to:
  /// **'Open dictionary'**
  String get onboardingOpenDictionary;

  /// onboardingDictionarySources
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No dictionaries imported yet} =1{1 dictionary ready} other{{count} dictionaries ready}}'**
  String onboardingDictionarySources(int count);

  /// onboardingLibraryTitle
  ///
  /// In en, this message translates to:
  /// **'Bring your media'**
  String get onboardingLibraryTitle;

  /// onboardingLibraryBody
  ///
  /// In en, this message translates to:
  /// **'Import a folder of episodes with Japanese subtitles, or add a show from AniList. You can also do this later from the Library.'**
  String get onboardingLibraryBody;

  /// onboardingLibraryImportFolder
  ///
  /// In en, this message translates to:
  /// **'Import folder'**
  String get onboardingLibraryImportFolder;

  /// onboardingLibraryAddShow
  ///
  /// In en, this message translates to:
  /// **'Add show'**
  String get onboardingLibraryAddShow;

  /// onboardingLibraryShows
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No shows in your library yet} =1{1 show in your library} other{{count} shows in your library}}'**
  String onboardingLibraryShows(int count);

  /// onboardingAiTitle
  ///
  /// In en, this message translates to:
  /// **'Optional AI tutor'**
  String get onboardingAiTitle;

  /// onboardingAiBody
  ///
  /// In en, this message translates to:
  /// **'Connect an OpenAI-compatible provider for explanations, quizzes and note-aware study help. AI is optional, text-only and can be configured later.'**
  String get onboardingAiBody;

  /// onboardingAiNotConfigured
  ///
  /// In en, this message translates to:
  /// **'No AI profile yet. You can skip this step.'**
  String get onboardingAiNotConfigured;

  /// onboardingAiConfigured
  ///
  /// In en, this message translates to:
  /// **'Active profile: {name}'**
  String onboardingAiConfigured(String name);

  /// onboardingAiConfigure
  ///
  /// In en, this message translates to:
  /// **'Configure AI'**
  String get onboardingAiConfigure;

  /// onboardingReadyTitle
  ///
  /// In en, this message translates to:
  /// **'You\'re ready'**
  String get onboardingReadyTitle;

  /// onboardingReadyBody
  ///
  /// In en, this message translates to:
  /// **'Here is the daily loop: watch an episode, hover words you do not know, mine the sentence into a card, then review it with FSRS.'**
  String get onboardingReadyBody;

  /// onboardingReadyData
  ///
  /// In en, this message translates to:
  /// **'Where your data lives'**
  String get onboardingReadyData;

  /// onboardingDataFolder
  ///
  /// In en, this message translates to:
  /// **'Data folder'**
  String get onboardingDataFolder;

  /// onboardingBackupsFolder
  ///
  /// In en, this message translates to:
  /// **'Backups'**
  String get onboardingBackupsFolder;

  /// onboardingSettingsHint
  ///
  /// In en, this message translates to:
  /// **'Language, player, SRS, AI and backups'**
  String get onboardingSettingsHint;

  /// onboardingReadyDataHint
  ///
  /// In en, this message translates to:
  /// **'Everything stays on this device. Create a backup from Settings → Data whenever you want.'**
  String get onboardingReadyDataHint;

  /// settingsSetupGuide
  ///
  /// In en, this message translates to:
  /// **'Setup guide'**
  String get settingsSetupGuide;

  /// homeSetupHint
  ///
  /// In en, this message translates to:
  /// **'New here? Run the setup guide to add a dictionary and your first show.'**
  String get homeSetupHint;

  /// homeSetupAction
  ///
  /// In en, this message translates to:
  /// **'Start setup'**
  String get homeSetupAction;

  /// librarySetupAction
  ///
  /// In en, this message translates to:
  /// **'Open setup guide'**
  String get librarySetupAction;

  /// studyPlanTitle
  ///
  /// In en, this message translates to:
  /// **'Today\'s study plan'**
  String get studyPlanTitle;

  /// studyPlanProgress
  ///
  /// In en, this message translates to:
  /// **'{reviewed} / {goal} today'**
  String studyPlanProgress(int reviewed, int goal);

  /// studyPlanRemaining
  ///
  /// In en, this message translates to:
  /// **'{newCount} new · {dueCount} due'**
  String studyPlanRemaining(int newCount, int dueCount);

  /// studyPlanDone
  ///
  /// In en, this message translates to:
  /// **'Daily goal reached'**
  String get studyPlanDone;

  /// studyPlanStart
  ///
  /// In en, this message translates to:
  /// **'Start review'**
  String get studyPlanStart;

  /// settingsDailyGoal
  ///
  /// In en, this message translates to:
  /// **'Daily goal'**
  String get settingsDailyGoal;

  /// Disables the daily goal
  ///
  /// In en, this message translates to:
  /// **'No goal'**
  String get settingsDailyGoalNone;

  /// Text field for a custom daily goal
  ///
  /// In en, this message translates to:
  /// **'Custom goal'**
  String get settingsDailyGoalCustom;

  /// Explains what the daily goal counts
  ///
  /// In en, this message translates to:
  /// **'Counts new cards and due reviews answered today. Deck new/review limits still apply; the smaller limit wins.'**
  String get settingsDailyGoalExplanation;

  /// Caps the review session at the remaining daily goal
  ///
  /// In en, this message translates to:
  /// **'Stop at daily goal'**
  String get settingsEnforceDailyGoal;

  /// Explains the enforced daily goal behaviour
  ///
  /// In en, this message translates to:
  /// **'When enabled, a session never contains more cards than the remaining goal.'**
  String get settingsEnforceDailyGoalBody;

  /// decksStateAll
  ///
  /// In en, this message translates to:
  /// **'State: all'**
  String get decksStateAll;

  /// decksStateNew
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get decksStateNew;

  /// decksStateLearning
  ///
  /// In en, this message translates to:
  /// **'Learning'**
  String get decksStateLearning;

  /// decksStateReview
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get decksStateReview;

  /// decksMediaAll
  ///
  /// In en, this message translates to:
  /// **'Media: all'**
  String get decksMediaAll;

  /// decksMediaWith
  ///
  /// In en, this message translates to:
  /// **'With media'**
  String get decksMediaWith;

  /// decksMediaWithout
  ///
  /// In en, this message translates to:
  /// **'Without media'**
  String get decksMediaWithout;

  /// decksDueAll
  ///
  /// In en, this message translates to:
  /// **'Due: any'**
  String get decksDueAll;

  /// decksDueToday
  ///
  /// In en, this message translates to:
  /// **'Due today'**
  String get decksDueToday;

  /// decksLeechWarning
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 leech needs attention} other{{count} leeches need attention}}'**
  String decksLeechWarning(int count);

  /// decksLeechBadge
  ///
  /// In en, this message translates to:
  /// **'Leech'**
  String get decksLeechBadge;

  /// decksLeechSelect
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get decksLeechSelect;

  /// decksBulkSelected
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String decksBulkSelected(int count);

  /// decksBulkTags
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get decksBulkTags;

  /// decksBulkMove
  ///
  /// In en, this message translates to:
  /// **'Move to deck…'**
  String get decksBulkMove;

  /// decksMoveTitle
  ///
  /// In en, this message translates to:
  /// **'Move to deck'**
  String get decksMoveTitle;

  /// decksMoveAction
  ///
  /// In en, this message translates to:
  /// **'Move to deck'**
  String get decksMoveAction;

  /// decksMoveCurrent
  ///
  /// In en, this message translates to:
  /// **'Current deck'**
  String get decksMoveCurrent;

  /// decksMoved
  ///
  /// In en, this message translates to:
  /// **'Moved {count} notes to {deck}'**
  String decksMoved(int count, String deck);

  /// decksMoveUndone
  ///
  /// In en, this message translates to:
  /// **'Move undone'**
  String get decksMoveUndone;

  /// decksBulkSuspend
  ///
  /// In en, this message translates to:
  /// **'Suspend'**
  String get decksBulkSuspend;

  /// decksBulkReset
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get decksBulkReset;

  /// decksBulkDelete
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get decksBulkDelete;

  /// decksBulkDeleteConfirm
  ///
  /// In en, this message translates to:
  /// **'Delete {count} notes and their cards?'**
  String decksBulkDeleteConfirm(int count);

  /// decksBulkDone
  ///
  /// In en, this message translates to:
  /// **'Updated {count} notes'**
  String decksBulkDone(int count);

  /// decksTagsLabel
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get decksTagsLabel;

  /// decksTagsHint
  ///
  /// In en, this message translates to:
  /// **'Comma-separated tags, e.g. source::frieren, jlpt::n4'**
  String get decksTagsHint;

  /// decksDuplicates
  ///
  /// In en, this message translates to:
  /// **'Duplicates'**
  String get decksDuplicates;

  /// decksDuplicatesTitle
  ///
  /// In en, this message translates to:
  /// **'Possible duplicates'**
  String get decksDuplicatesTitle;

  /// decksDuplicatesNone
  ///
  /// In en, this message translates to:
  /// **'No exact duplicate notes found.'**
  String get decksDuplicatesNone;

  /// decksDuplicateCopies
  ///
  /// In en, this message translates to:
  /// **'{count} copies'**
  String decksDuplicateCopies(int count);

  /// decksMerge
  ///
  /// In en, this message translates to:
  /// **'Merge'**
  String get decksMerge;

  /// decksMergeConfirm
  ///
  /// In en, this message translates to:
  /// **'Merge {count} duplicates into \"{expression}\"?'**
  String decksMergeConfirm(int count, String expression);

  /// decksMergeDone
  ///
  /// In en, this message translates to:
  /// **'Merged duplicate note.'**
  String get decksMergeDone;

  /// decksNoNotesBody
  ///
  /// In en, this message translates to:
  /// **'Mine a card from the player or open the setup guide.'**
  String get decksNoNotesBody;

  /// srsLeechThreshold
  ///
  /// In en, this message translates to:
  /// **'Leech threshold (lapses)'**
  String get srsLeechThreshold;

  /// cardLeechWarning
  ///
  /// In en, this message translates to:
  /// **'This card lapsed {count} times. Suspend it, reset it, or rewrite the note.'**
  String cardLeechWarning(int count);

  /// cardUnsuspend
  ///
  /// In en, this message translates to:
  /// **'Unsuspend'**
  String get cardUnsuspend;

  /// aiCostPreset
  ///
  /// In en, this message translates to:
  /// **'Cost preset'**
  String get aiCostPreset;

  /// aiCustomInstruction
  ///
  /// In en, this message translates to:
  /// **'Custom instruction'**
  String get aiCustomInstruction;

  /// aiCustomInstructionHint
  ///
  /// In en, this message translates to:
  /// **'Applied to every request for this profile.'**
  String get aiCustomInstructionHint;

  /// aiPromptCost
  ///
  /// In en, this message translates to:
  /// **'Prompt cost / 1k'**
  String get aiPromptCost;

  /// aiCompletionCost
  ///
  /// In en, this message translates to:
  /// **'Completion cost / 1k'**
  String get aiCompletionCost;

  /// aiPricingHint
  ///
  /// In en, this message translates to:
  /// **'Optional. Enter provider prices to estimate request cost.'**
  String get aiPricingHint;

  /// aiPromptPreset
  ///
  /// In en, this message translates to:
  /// **'Preset'**
  String get aiPromptPreset;

  /// aiPromptPresetNone
  ///
  /// In en, this message translates to:
  /// **'No preset'**
  String get aiPromptPresetNone;

  /// aiPromptPresets
  ///
  /// In en, this message translates to:
  /// **'Prompt presets'**
  String get aiPromptPresets;

  /// aiPromptPresetAdd
  ///
  /// In en, this message translates to:
  /// **'Add preset'**
  String get aiPromptPresetAdd;

  /// aiPromptPresetName
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get aiPromptPresetName;

  /// aiPromptPresetInstruction
  ///
  /// In en, this message translates to:
  /// **'Instruction'**
  String get aiPromptPresetInstruction;

  /// aiRelatedNotes
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No local notes used} =1{1 related local note used} other{{count} related local notes used}}'**
  String aiRelatedNotes(int count);

  /// aiDraftAction
  ///
  /// In en, this message translates to:
  /// **'Draft card'**
  String get aiDraftAction;

  /// aiDraftTitle
  ///
  /// In en, this message translates to:
  /// **'Card draft'**
  String get aiDraftTitle;

  /// aiDraftReview
  ///
  /// In en, this message translates to:
  /// **'Review card draft'**
  String get aiDraftReview;

  /// aiDraftHint
  ///
  /// In en, this message translates to:
  /// **'Edit anything before saving. The card will become a normal note.'**
  String get aiDraftHint;

  /// aiDraftDeck
  ///
  /// In en, this message translates to:
  /// **'Deck'**
  String get aiDraftDeck;

  /// aiDraftExpression
  ///
  /// In en, this message translates to:
  /// **'Expression'**
  String get aiDraftExpression;

  /// aiDraftReading
  ///
  /// In en, this message translates to:
  /// **'Reading'**
  String get aiDraftReading;

  /// aiDraftSentence
  ///
  /// In en, this message translates to:
  /// **'Sentence'**
  String get aiDraftSentence;

  /// aiDraftTranslation
  ///
  /// In en, this message translates to:
  /// **'Translation'**
  String get aiDraftTranslation;

  /// aiDraftDefinitions
  ///
  /// In en, this message translates to:
  /// **'Definitions (one per line)'**
  String get aiDraftDefinitions;

  /// aiDraftNotes
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get aiDraftNotes;

  /// aiDraftSave
  ///
  /// In en, this message translates to:
  /// **'Save card'**
  String get aiDraftSave;

  /// aiDraftSaved
  ///
  /// In en, this message translates to:
  /// **'Card saved.'**
  String get aiDraftSaved;

  /// aiDraftOpen
  ///
  /// In en, this message translates to:
  /// **'Review and edit'**
  String get aiDraftOpen;

  /// aiDraftConfirmHint
  ///
  /// In en, this message translates to:
  /// **'Nothing is saved until you confirm.'**
  String get aiDraftConfirmHint;

  /// ankiImport
  ///
  /// In en, this message translates to:
  /// **'Import Anki'**
  String get ankiImport;

  /// ankiExport
  ///
  /// In en, this message translates to:
  /// **'Export Anki'**
  String get ankiExport;

  /// ankiImportTitle
  ///
  /// In en, this message translates to:
  /// **'Import .apkg'**
  String get ankiImportTitle;

  /// ankiImportSelect
  ///
  /// In en, this message translates to:
  /// **'Choose an Anki package'**
  String get ankiImportSelect;

  /// ankiImportPreviewTitle
  ///
  /// In en, this message translates to:
  /// **'Import preview'**
  String get ankiImportPreviewTitle;

  /// No description provided for @ankiImportSummary.
  ///
  /// In en, this message translates to:
  /// **'{notes} notes · {cards} cards · {media} media references'**
  String ankiImportSummary(int notes, int cards, int media);

  /// No description provided for @ankiImportNew.
  ///
  /// In en, this message translates to:
  /// **'{count} new notes'**
  String ankiImportNew(int count);

  /// No description provided for @ankiImportDuplicates.
  ///
  /// In en, this message translates to:
  /// **'{count} notes already exist'**
  String ankiImportDuplicates(int count);

  /// ankiImportDuplicatePolicy
  ///
  /// In en, this message translates to:
  /// **'Existing notes'**
  String get ankiImportDuplicatePolicy;

  /// ankiImportPolicySkip
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get ankiImportPolicySkip;

  /// ankiImportPolicyUpdate
  ///
  /// In en, this message translates to:
  /// **'Update content (keeps scheduling)'**
  String get ankiImportPolicyUpdate;

  /// ankiImportScheduling
  ///
  /// In en, this message translates to:
  /// **'Import scheduling state (best effort)'**
  String get ankiImportScheduling;

  /// ankiImportDecksLabel
  ///
  /// In en, this message translates to:
  /// **'Decks'**
  String get ankiImportDecksLabel;

  /// ankiImportTagsLabel
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get ankiImportTagsLabel;

  /// ankiImportWarnings
  ///
  /// In en, this message translates to:
  /// **'Warnings'**
  String get ankiImportWarnings;

  /// ankiImportUnsupported
  ///
  /// In en, this message translates to:
  /// **'Unsupported notes'**
  String get ankiImportUnsupported;

  /// ankiImportConfirm
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get ankiImportConfirm;

  /// No description provided for @ankiImportDone.
  ///
  /// In en, this message translates to:
  /// **'Imported {imported}, updated {updated}, skipped {skipped}.'**
  String ankiImportDone(int imported, int updated, int skipped);

  /// No description provided for @ankiImportFailed.
  ///
  /// In en, this message translates to:
  /// **'Import failed: {error}'**
  String ankiImportFailed(String error);

  /// ankiExportTitle
  ///
  /// In en, this message translates to:
  /// **'Export .apkg'**
  String get ankiExportTitle;

  /// ankiExportDeckLabel
  ///
  /// In en, this message translates to:
  /// **'Deck / subtree'**
  String get ankiExportDeckLabel;

  /// ankiExportChooseDestination
  ///
  /// In en, this message translates to:
  /// **'Save Anki package'**
  String get ankiExportChooseDestination;

  /// No description provided for @ankiExportDone.
  ///
  /// In en, this message translates to:
  /// **'Exported {notes} notes ({cards} cards), {media} media files.'**
  String ankiExportDone(int notes, int cards, int media);

  /// No description provided for @ankiExportFailed.
  ///
  /// In en, this message translates to:
  /// **'Export failed: {error}'**
  String ankiExportFailed(String error);

  /// ankiExportNoDeck
  ///
  /// In en, this message translates to:
  /// **'Select a deck to export'**
  String get ankiExportNoDeck;

  /// ankiImportMediaNote
  ///
  /// In en, this message translates to:
  /// **'Media from imported notes is copied into the Andillo media store. Audio/image roles are assigned automatically.'**
  String get ankiImportMediaNote;

  /// ankiExportLimitation
  ///
  /// In en, this message translates to:
  /// **'Each Andillo card is exported as an Anki note with a model for its card type. Scheduling and review history are included when enabled.'**
  String get ankiExportLimitation;

  /// settingsCheckIntegrity
  ///
  /// In en, this message translates to:
  /// **'Check database integrity'**
  String get settingsCheckIntegrity;

  /// settingsIntegrityPassed
  ///
  /// In en, this message translates to:
  /// **'Database integrity check passed'**
  String get settingsIntegrityPassed;

  /// No description provided for @settingsIntegrityFailed.
  ///
  /// In en, this message translates to:
  /// **'Database problem: {error}'**
  String settingsIntegrityFailed(String error);

  /// settingsExportDiagnostics
  ///
  /// In en, this message translates to:
  /// **'Export diagnostic bundle'**
  String get settingsExportDiagnostics;

  /// No description provided for @settingsDiagnosticsExported.
  ///
  /// In en, this message translates to:
  /// **'Diagnostic bundle saved: {path}'**
  String settingsDiagnosticsExported(String path);

  /// No description provided for @settingsDiagnosticsFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not export diagnostics: {error}'**
  String settingsDiagnosticsFailed(String error);

  /// settingsCheckUpdates
  ///
  /// In en, this message translates to:
  /// **'Check for updates'**
  String get settingsCheckUpdates;

  /// No description provided for @settingsUpToDate.
  ///
  /// In en, this message translates to:
  /// **'Andillo {version} is up to date'**
  String settingsUpToDate(String version);

  /// No description provided for @settingsUpdateAvailable.
  ///
  /// In en, this message translates to:
  /// **'Andillo {version} is available'**
  String settingsUpdateAvailable(String version);

  /// No description provided for @settingsUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Update check failed: {error}'**
  String settingsUpdateFailed(String error);

  /// settingsOpenRelease
  ///
  /// In en, this message translates to:
  /// **'Open release page'**
  String get settingsOpenRelease;

  /// No description provided for @settingsUpdateCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current version: {version}'**
  String settingsUpdateCurrent(String version);

  /// libraryGenerateSubtitles
  ///
  /// In en, this message translates to:
  /// **'Generate subtitles (ASR)'**
  String get libraryGenerateSubtitles;

  /// asrNotInstalledTitle
  ///
  /// In en, this message translates to:
  /// **'Speech recognition is not ready'**
  String get asrNotInstalledTitle;

  /// No description provided for @asrNotInstalledBody.
  ///
  /// In en, this message translates to:
  /// **'{reason}'**
  String asrNotInstalledBody(String reason);

  /// asrOpenSettings
  ///
  /// In en, this message translates to:
  /// **'Open subtitle settings'**
  String get asrOpenSettings;

  /// asrConfirmTitle
  ///
  /// In en, this message translates to:
  /// **'Generate subtitles'**
  String get asrConfirmTitle;

  /// asrConfirmBody
  ///
  /// In en, this message translates to:
  /// **'Andillo will extract audio and run the configured local Whisper model. This can take several minutes and uses CPU/GPU resources. The source video is never modified.'**
  String get asrConfirmBody;

  /// asrGenerate
  ///
  /// In en, this message translates to:
  /// **'Generate'**
  String get asrGenerate;

  /// asrGenerating
  ///
  /// In en, this message translates to:
  /// **'Generating subtitles…'**
  String get asrGenerating;

  /// asrCancelled
  ///
  /// In en, this message translates to:
  /// **'Subtitle generation cancelled'**
  String get asrCancelled;

  /// No description provided for @asrFailed.
  ///
  /// In en, this message translates to:
  /// **'Subtitle generation failed: {error}'**
  String asrFailed(String error);

  /// No description provided for @asrDone.
  ///
  /// In en, this message translates to:
  /// **'Generated subtitles with {segments} lines'**
  String asrDone(int segments);

  /// asrSettingsTitle
  ///
  /// In en, this message translates to:
  /// **'Local speech recognition'**
  String get asrSettingsTitle;

  /// asrSettingsHint
  ///
  /// In en, this message translates to:
  /// **'Optional: generate Japanese subtitles for media without subtitles using a local whisper.cpp or OpenAI Whisper CLI.'**
  String get asrSettingsHint;

  /// asrWhisperExecutable
  ///
  /// In en, this message translates to:
  /// **'Whisper executable'**
  String get asrWhisperExecutable;

  /// asrWhisperModel
  ///
  /// In en, this message translates to:
  /// **'Whisper model file'**
  String get asrWhisperModel;

  /// asrChooseExecutable
  ///
  /// In en, this message translates to:
  /// **'Choose executable'**
  String get asrChooseExecutable;

  /// asrChooseModel
  ///
  /// In en, this message translates to:
  /// **'Choose model'**
  String get asrChooseModel;

  /// asrDetect
  ///
  /// In en, this message translates to:
  /// **'Check installation'**
  String get asrDetect;

  /// No description provided for @asrReady.
  ///
  /// In en, this message translates to:
  /// **'Ready: {details}'**
  String asrReady(String details);

  /// No description provided for @asrMissing.
  ///
  /// In en, this message translates to:
  /// **'Not ready: {reason}'**
  String asrMissing(String reason);

  /// Player settings action when the video has no usable subtitles
  ///
  /// In en, this message translates to:
  /// **'Generate subtitles with Whisper'**
  String get playerGenerateWhisper;

  /// Explanation next to the Whisper generation action
  ///
  /// In en, this message translates to:
  /// **'No subtitles were found for this video. You can generate them locally with Whisper.'**
  String get playerGenerateWhisperHint;

  /// Progress text while checking ASR availability in player settings
  ///
  /// In en, this message translates to:
  /// **'Checking Whisper installation…'**
  String get playerAsrChecking;

  /// Title of the replace/keep prompt for generated subtitles
  ///
  /// In en, this message translates to:
  /// **'Generated subtitles already exist'**
  String get playerAsrReplaceTitle;

  /// Body of the replace/keep prompt for generated subtitles
  ///
  /// In en, this message translates to:
  /// **'Replace the existing generated subtitle track or keep it?'**
  String get playerAsrReplaceBody;

  /// Replace the existing generated subtitle track
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get playerAsrReplace;

  /// Keep the existing generated subtitle track
  ///
  /// In en, this message translates to:
  /// **'Keep existing'**
  String get playerAsrKeep;

  /// Label for a subtitle track generated by local speech recognition
  ///
  /// In en, this message translates to:
  /// **'Whisper subtitles'**
  String get playerSubtitlesGenerated;

  /// Close dialog
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get commonClose;

  /// Word notes section title
  ///
  /// In en, this message translates to:
  /// **'Word notes'**
  String get wordNotesTitle;

  /// Word note count
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No notes} =1{1 note} other{{count} notes}}'**
  String wordNotesCount(int count);

  /// Add a word note
  ///
  /// In en, this message translates to:
  /// **'Add note'**
  String get wordNotesAdd;

  /// Edit a word note
  ///
  /// In en, this message translates to:
  /// **'Edit note'**
  String get wordNotesEdit;

  /// Delete a word note
  ///
  /// In en, this message translates to:
  /// **'Delete note'**
  String get wordNotesDelete;

  /// Confirm word note deletion
  ///
  /// In en, this message translates to:
  /// **'Delete this word note?'**
  String get wordNotesDeleteConfirm;

  /// Empty word notes state
  ///
  /// In en, this message translates to:
  /// **'No notes for this word yet.'**
  String get wordNotesEmpty;

  /// Word note title field
  ///
  /// In en, this message translates to:
  /// **'Title (optional)'**
  String get wordNotesTitleField;

  /// Word note body field
  ///
  /// In en, this message translates to:
  /// **'Note (Markdown)'**
  String get wordNotesBody;

  /// Show rendered Markdown
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get wordNotesPreview;

  /// Show Markdown editor
  ///
  /// In en, this message translates to:
  /// **'Write'**
  String get wordNotesWrite;

  /// Save word note
  ///
  /// In en, this message translates to:
  /// **'Save note'**
  String get wordNotesSave;

  /// Word note saved confirmation
  ///
  /// In en, this message translates to:
  /// **'Word note saved.'**
  String get wordNotesSaved;

  /// Word note deleted confirmation
  ///
  /// In en, this message translates to:
  /// **'Word note deleted.'**
  String get wordNotesDeleted;

  /// Word note validation error
  ///
  /// In en, this message translates to:
  /// **'Note text is required.'**
  String get wordNotesBodyRequired;

  /// Manual word note badge
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get wordNotesManual;

  /// AI word note badge
  ///
  /// In en, this message translates to:
  /// **'AI'**
  String get wordNotesAi;

  /// Expand a long word note
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get wordNotesShowMore;

  /// Collapse a long word note
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get wordNotesShowLess;

  /// Word notes privacy hint
  ///
  /// In en, this message translates to:
  /// **'Word notes are stored locally and included in backups.'**
  String get wordNotesLocalHint;

  /// Button that opens the AI note generator
  ///
  /// In en, this message translates to:
  /// **'Generate AI note'**
  String get wordNotesGenerateAi;

  /// Title of the AI note generator dialog
  ///
  /// In en, this message translates to:
  /// **'Generate an AI note'**
  String get wordNotesGenerateAiTitle;

  /// Label for the AI action chips in the note generator
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get wordNotesAiCategory;

  /// Label for the custom prompt field in the note generator
  ///
  /// In en, this message translates to:
  /// **'Custom prompt (optional)'**
  String get wordNotesAiCustomPrompt;

  /// Hint for the custom prompt field in the note generator
  ///
  /// In en, this message translates to:
  /// **'For example: add a mnemonic or a pitch accent tip.'**
  String get wordNotesAiCustomPromptHint;

  /// Start AI note generation
  ///
  /// In en, this message translates to:
  /// **'Generate'**
  String get wordNotesAiGenerate;

  /// Insert the generated Markdown into the note body
  ///
  /// In en, this message translates to:
  /// **'Insert into note'**
  String get wordNotesAiInsert;

  /// Shown when the AI note generator has no active profile
  ///
  /// In en, this message translates to:
  /// **'No AI profile is configured. Add one in AI settings to generate notes.'**
  String get wordNotesAiNoProfile;

  /// Link to AI settings from the note generator
  ///
  /// In en, this message translates to:
  /// **'Open AI settings'**
  String get wordNotesAiOpenSettings;

  /// Error shown when AI note generation returns nothing
  ///
  /// In en, this message translates to:
  /// **'The AI returned an empty answer. Try again or adjust the prompt.'**
  String get wordNotesAiEmptyAnswer;

  /// AI note generation failure
  ///
  /// In en, this message translates to:
  /// **'Could not generate the note: {message}'**
  String wordNotesAiFailed(String message);

  /// Keyboard shortcut hint for the Markdown note body
  ///
  /// In en, this message translates to:
  /// **'Markdown: Ctrl+B bold · Ctrl+I italic · Ctrl+Shift+X strikethrough · Ctrl+K link · Ctrl+E code · Ctrl+Shift+1/2/3 heading · Ctrl+Shift+U bullet'**
  String get wordNotesMarkdownHint;

  /// Save the current AI answer as a word note
  ///
  /// In en, this message translates to:
  /// **'Save to word notes'**
  String get wordNotesSaveFromAi;

  /// Dialog title for saving an AI answer
  ///
  /// In en, this message translates to:
  /// **'Save AI answer'**
  String get wordNotesSaveAiTitle;

  /// Shown when no word is selected
  ///
  /// In en, this message translates to:
  /// **'Select a word before saving to word notes.'**
  String get wordNotesNeedWord;

  /// Duplicate AI word note title
  ///
  /// In en, this message translates to:
  /// **'A note already exists'**
  String get wordNotesDuplicateTitle;

  /// Duplicate AI word note explanation
  ///
  /// In en, this message translates to:
  /// **'An AI note for this word and action already exists. Replace it, append the new answer, or cancel.'**
  String get wordNotesDuplicateBody;

  /// Replace an existing word note
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get wordNotesReplace;

  /// Append to an existing word note
  ///
  /// In en, this message translates to:
  /// **'Append'**
  String get wordNotesAppend;

  /// AI answer saved confirmation
  ///
  /// In en, this message translates to:
  /// **'Saved to word notes.'**
  String get wordNotesAiSaved;

  /// AI answer appended confirmation
  ///
  /// In en, this message translates to:
  /// **'Appended to word notes.'**
  String get wordNotesAiAppended;

  /// AI word note replaced confirmation
  ///
  /// In en, this message translates to:
  /// **'Word note replaced.'**
  String get wordNotesAiReplaced;

  /// AI word note metadata
  ///
  /// In en, this message translates to:
  /// **'AI action: {action}'**
  String wordNotesAiContext(String action);

  /// Hint for running the current AI action on a subtitle word
  ///
  /// In en, this message translates to:
  /// **'Shift + right-click a word to run the current AI action.'**
  String get aiShiftRightClickHint;

  /// Second hint in the AI panel empty state about Shift + right-click
  ///
  /// In en, this message translates to:
  /// **'Tip: Shift + right-click (RMB) on a subtitle word runs the currently selected AI action directly.'**
  String get aiShiftRightClickDirectHint;

  /// Keyboard/mouse shortcut help row
  ///
  /// In en, this message translates to:
  /// **'Run current AI action for a word (Shift + right-click)'**
  String get playerShortcutAiWord;

  /// AI draft media section title
  ///
  /// In en, this message translates to:
  /// **'Media'**
  String get aiDraftMedia;

  /// Generate an audio clip
  ///
  /// In en, this message translates to:
  /// **'Audio clip'**
  String get aiDraftMediaAudio;

  /// Generate a still image
  ///
  /// In en, this message translates to:
  /// **'Image'**
  String get aiDraftMediaImage;

  /// Generate a video clip
  ///
  /// In en, this message translates to:
  /// **'Video clip'**
  String get aiDraftMediaVideo;

  /// Explains why AI draft media is disabled
  ///
  /// In en, this message translates to:
  /// **'Media generation needs an active playback source. This draft will be saved as text only.'**
  String get aiDraftMediaUnavailable;

  /// Summary of generated media
  ///
  /// In en, this message translates to:
  /// **'Will generate: {items}'**
  String aiDraftMediaSummary(String items);

  /// No media will be generated
  ///
  /// In en, this message translates to:
  /// **'Text only — no media will be generated.'**
  String get aiDraftMediaNone;

  /// AI draft playback source
  ///
  /// In en, this message translates to:
  /// **'Source: {source}'**
  String aiDraftSource(String source);

  /// AI draft saved with media jobs
  ///
  /// In en, this message translates to:
  /// **'Card saved; media generation queued.'**
  String get aiDraftMediaQueued;

  /// Appearance section title for the background editor
  ///
  /// In en, this message translates to:
  /// **'App background'**
  String get settingsBackgroundTitle;

  /// Explanation for the background editor
  ///
  /// In en, this message translates to:
  /// **'Choose what is painted behind every screen and tune how strongly it shows through.'**
  String get settingsBackgroundDesc;

  /// Background source selector label
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get settingsBackgroundSource;

  /// Default rotating mirrored banner collage background
  ///
  /// In en, this message translates to:
  /// **'Banner collage'**
  String get settingsBackgroundSourceMirror;

  /// Background source: local image file
  ///
  /// In en, this message translates to:
  /// **'Local image'**
  String get settingsBackgroundSourceCustom;

  /// Background source: image downloaded from a URL
  ///
  /// In en, this message translates to:
  /// **'Image URL'**
  String get settingsBackgroundSourceUrl;

  /// Background source: show banner or cover from the library
  ///
  /// In en, this message translates to:
  /// **'From library'**
  String get settingsBackgroundSourceLibrary;

  /// Button to pick a local background image
  ///
  /// In en, this message translates to:
  /// **'Choose image…'**
  String get settingsBackgroundChooseFile;

  /// Text field label for a background image URL
  ///
  /// In en, this message translates to:
  /// **'Image URL'**
  String get settingsBackgroundUrlLabel;

  /// Button to download a background image URL
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get settingsBackgroundDownload;

  /// Background download in progress
  ///
  /// In en, this message translates to:
  /// **'Downloading…'**
  String get settingsBackgroundDownloading;

  /// Background download progress
  ///
  /// In en, this message translates to:
  /// **'Downloading… {percent}%'**
  String settingsBackgroundDownloadProgress(int percent);

  /// Background image downloaded successfully
  ///
  /// In en, this message translates to:
  /// **'Background image saved.'**
  String get settingsBackgroundDownloadDone;

  /// Dropdown label for picking a library show
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get settingsBackgroundLibraryShow;

  /// Shown when no library shows are available
  ///
  /// In en, this message translates to:
  /// **'Your library is empty.'**
  String get settingsBackgroundLibraryEmpty;

  /// Library background resolved from a local banner
  ///
  /// In en, this message translates to:
  /// **'Using the show banner.'**
  String get settingsBackgroundLibraryBanner;

  /// Library background resolved from a local cover
  ///
  /// In en, this message translates to:
  /// **'Using the show cover.'**
  String get settingsBackgroundLibraryCover;

  /// Library background downloaded from AniList
  ///
  /// In en, this message translates to:
  /// **'Using the AniList banner.'**
  String get settingsBackgroundLibraryAnilist;

  /// Library show has no banner or cover
  ///
  /// In en, this message translates to:
  /// **'No image is available for this show.'**
  String get settingsBackgroundLibraryMissing;

  /// No background image configured
  ///
  /// In en, this message translates to:
  /// **'No image selected yet.'**
  String get settingsBackgroundNoImage;

  /// Selected background image file is missing
  ///
  /// In en, this message translates to:
  /// **'The selected image is missing. Showing the default gradient.'**
  String get settingsBackgroundMissingImage;

  /// Background zoom slider label
  ///
  /// In en, this message translates to:
  /// **'Zoom'**
  String get settingsBackgroundZoom;

  /// Background horizontal position slider label
  ///
  /// In en, this message translates to:
  /// **'Horizontal position'**
  String get settingsBackgroundHorizontal;

  /// Background vertical position slider label
  ///
  /// In en, this message translates to:
  /// **'Vertical position'**
  String get settingsBackgroundVertical;

  /// Background dimming slider label
  ///
  /// In en, this message translates to:
  /// **'Dimming'**
  String get settingsBackgroundDim;

  /// Background blur slider label
  ///
  /// In en, this message translates to:
  /// **'Blur'**
  String get settingsBackgroundBlur;

  /// Button restoring default background settings
  ///
  /// In en, this message translates to:
  /// **'Reset background'**
  String get settingsBackgroundReset;

  /// Background settings were reset
  ///
  /// In en, this message translates to:
  /// **'Background settings reset.'**
  String get settingsBackgroundResetDone;

  /// Unsupported background image extension
  ///
  /// In en, this message translates to:
  /// **'Unsupported image format. Choose a JPG, PNG or WebP file.'**
  String get settingsBackgroundUnsupported;

  /// Background image failed magic-byte validation
  ///
  /// In en, this message translates to:
  /// **'This image could not be read. Choose a different file.'**
  String get settingsBackgroundUnreadable;

  /// Background image URL is invalid
  ///
  /// In en, this message translates to:
  /// **'Enter a valid http(s) image URL.'**
  String get settingsBackgroundInvalidUrl;

  /// Background image download failed
  ///
  /// In en, this message translates to:
  /// **'Could not download this image.'**
  String get settingsBackgroundDownloadFailed;

  /// Downloaded background exceeds the size limit
  ///
  /// In en, this message translates to:
  /// **'This image is larger than 20 MB.'**
  String get settingsBackgroundTooLarge;

  /// Local background file is missing
  ///
  /// In en, this message translates to:
  /// **'The selected file no longer exists.'**
  String get settingsBackgroundMissingFile;

  /// Live background preview label
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get settingsBackgroundPreview;

  /// Toggle that mirrors single images into flipped rows
  ///
  /// In en, this message translates to:
  /// **'Mirror effect'**
  String get settingsBackgroundMirror;

  /// Explanation of the mirrored row effect
  ///
  /// In en, this message translates to:
  /// **'Flip alternating rows vertically, like the banner collage.'**
  String get settingsBackgroundMirrorDesc;

  /// Title of the timed background playlist section
  ///
  /// In en, this message translates to:
  /// **'Background playlist'**
  String get settingsBackgroundPlaylistTitle;

  /// Explanation of the background playlist
  ///
  /// In en, this message translates to:
  /// **'Rotate several saved backgrounds automatically while the app is open.'**
  String get settingsBackgroundPlaylistDesc;

  /// Button that adds the selected background to the playlist
  ///
  /// In en, this message translates to:
  /// **'Add current background'**
  String get settingsBackgroundPlaylistAdd;

  /// Shown when the playlist has no items
  ///
  /// In en, this message translates to:
  /// **'No backgrounds in the playlist yet.'**
  String get settingsBackgroundPlaylistEmpty;

  /// Tooltip for removing a playlist item
  ///
  /// In en, this message translates to:
  /// **'Remove from playlist'**
  String get settingsBackgroundPlaylistRemove;

  /// Shown when adding a duplicate playlist item
  ///
  /// In en, this message translates to:
  /// **'This background is already in the playlist.'**
  String get settingsBackgroundPlaylistDuplicate;

  /// Playlist item added confirmation
  ///
  /// In en, this message translates to:
  /// **'Added to the background playlist.'**
  String get settingsBackgroundPlaylistAdded;

  /// Playlist item removed confirmation
  ///
  /// In en, this message translates to:
  /// **'Removed from the background playlist.'**
  String get settingsBackgroundPlaylistRemoved;

  /// Playlist update failed
  ///
  /// In en, this message translates to:
  /// **'Could not update the background playlist.'**
  String get settingsBackgroundPlaylistUpdateFailed;

  /// Playlist add button requires a selected single image
  ///
  /// In en, this message translates to:
  /// **'Set a single background image first.'**
  String get settingsBackgroundPlaylistNeedImage;

  /// Playlist item source: local file
  ///
  /// In en, this message translates to:
  /// **'Local file'**
  String get settingsBackgroundPlaylistSourceCustom;

  /// Playlist item source: downloaded URL
  ///
  /// In en, this message translates to:
  /// **'Image URL'**
  String get settingsBackgroundPlaylistSourceUrl;

  /// Playlist item source: library show
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get settingsBackgroundPlaylistSourceLibrary;

  /// Playlist item source: AniList search
  ///
  /// In en, this message translates to:
  /// **'AniList'**
  String get settingsBackgroundPlaylistSourceAniList;

  /// Toggle automatic background rotation
  ///
  /// In en, this message translates to:
  /// **'Rotate automatically'**
  String get settingsBackgroundPlaylistRotate;

  /// Explanation of automatic background rotation
  ///
  /// In en, this message translates to:
  /// **'Changes the background at the interval below.'**
  String get settingsBackgroundPlaylistRotateDesc;

  /// Rotation needs at least two usable playlist items
  ///
  /// In en, this message translates to:
  /// **'Add at least two available backgrounds to rotate.'**
  String get settingsBackgroundPlaylistNeedTwo;

  /// Rotation interval label
  ///
  /// In en, this message translates to:
  /// **'Change every {interval}'**
  String settingsBackgroundRotationEvery(String interval);

  /// Title of the AniList banner search section
  ///
  /// In en, this message translates to:
  /// **'Search AniList banners'**
  String get settingsBackgroundAniListTitle;

  /// Explanation of AniList banner search
  ///
  /// In en, this message translates to:
  /// **'Find an anime banner by title, then set it or add it to the playlist.'**
  String get settingsBackgroundAniListDesc;

  /// AniList search field label
  ///
  /// In en, this message translates to:
  /// **'Anime title'**
  String get settingsBackgroundAniListQuery;

  /// AniList search button
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get settingsBackgroundAniListSearch;

  /// AniList search returned no results
  ///
  /// In en, this message translates to:
  /// **'No banners found.'**
  String get settingsBackgroundAniListEmpty;

  /// AniList search network error
  ///
  /// In en, this message translates to:
  /// **'AniList search failed. Check your connection and try again.'**
  String get settingsBackgroundAniListFailed;

  /// AniList result without a banner
  ///
  /// In en, this message translates to:
  /// **'This result has no banner image.'**
  String get settingsBackgroundAniListNoBanner;

  /// Apply an AniList banner as the app background
  ///
  /// In en, this message translates to:
  /// **'Set as background'**
  String get settingsBackgroundAniListSet;

  /// Add an AniList banner to the background playlist
  ///
  /// In en, this message translates to:
  /// **'Add to playlist'**
  String get settingsBackgroundAniListAdd;

  /// AniList banner applied confirmation
  ///
  /// In en, this message translates to:
  /// **'AniList banner set as the background.'**
  String get settingsBackgroundAniListSetDone;

  /// AniList banner added to playlist confirmation
  ///
  /// In en, this message translates to:
  /// **'AniList banner added to the playlist.'**
  String get settingsBackgroundAniListAdded;

  /// AniList banner download failed
  ///
  /// In en, this message translates to:
  /// **'Could not download the AniList banner.'**
  String get settingsBackgroundAniListDownloadFailed;

  /// Open the episode script view
  ///
  /// In en, this message translates to:
  /// **'Script'**
  String get libraryScript;

  /// Episode script screen title
  ///
  /// In en, this message translates to:
  /// **'Script'**
  String get scriptTitle;

  /// Empty state title when the episode has no subtitle lines
  ///
  /// In en, this message translates to:
  /// **'No subtitles for this episode'**
  String get scriptNoSubtitlesTitle;

  /// Empty state body explaining how to generate subtitles
  ///
  /// In en, this message translates to:
  /// **'Generate subtitles in the player, then come back here to read the script, mark words and mine cards.'**
  String get scriptNoSubtitlesBody;

  /// Button that opens the player to generate subtitles
  ///
  /// In en, this message translates to:
  /// **'Generate subtitles in the player'**
  String get scriptGenerateSubtitles;

  /// Placeholder label for the script mini player
  ///
  /// In en, this message translates to:
  /// **'Open player'**
  String get scriptOpenPlayer;

  /// Script filter showing every subtitle line
  ///
  /// In en, this message translates to:
  /// **'All lines'**
  String get scriptAllLines;

  /// Script filter showing lines with unknown words
  ///
  /// In en, this message translates to:
  /// **'Unknown words'**
  String get scriptUnknownOnly;

  /// Script filter showing lines with words that have no note yet
  ///
  /// In en, this message translates to:
  /// **'Not mined'**
  String get scriptNotMined;

  /// Progress label while dictionary annotations are computed
  ///
  /// In en, this message translates to:
  /// **'Analyzing words…'**
  String get scriptAnalyzing;

  /// Empty state when the active script filter hides every line
  ///
  /// In en, this message translates to:
  /// **'No lines match this filter.'**
  String get scriptEmptyFilter;

  /// Toggle that keeps the active script line in view
  ///
  /// In en, this message translates to:
  /// **'Auto-scroll'**
  String get scriptAutoScroll;

  /// Mark all unknown words on a script line as known
  ///
  /// In en, this message translates to:
  /// **'Mark words known'**
  String get scriptMarkKnown;

  /// Confirmation after marking a line's words as known
  ///
  /// In en, this message translates to:
  /// **'Marked words as known'**
  String get scriptMarkedKnown;

  /// Add a word from the script line to a deck
  ///
  /// In en, this message translates to:
  /// **'Mine word'**
  String get scriptMineWord;

  /// Copy the subtitle line text
  ///
  /// In en, this message translates to:
  /// **'Copy line'**
  String get scriptCopyLine;

  /// Confirmation after copying a script line
  ///
  /// In en, this message translates to:
  /// **'Line copied'**
  String get scriptCopied;

  /// Navigate to the previous episode script
  ///
  /// In en, this message translates to:
  /// **'Previous episode'**
  String get scriptPreviousEpisode;

  /// Navigate to the next episode script
  ///
  /// In en, this message translates to:
  /// **'Next episode'**
  String get scriptNextEpisode;

  /// Subtitle track selector label in the script view
  ///
  /// In en, this message translates to:
  /// **'Track'**
  String get scriptTrack;

  /// Placeholder when the episode video file is missing
  ///
  /// In en, this message translates to:
  /// **'Video file not found'**
  String get scriptVideoMissing;

  /// Placeholder when the episode has no video stream
  ///
  /// In en, this message translates to:
  /// **'Audio only'**
  String get scriptAudioOnly;

  /// Keyboard shortcut hint under the script player
  ///
  /// In en, this message translates to:
  /// **'Space: play/pause · ↑/↓: previous/next line · Shift+hover: dictionary'**
  String get scriptKeyboardHint;

  /// Indicator that a word on the line already has a note
  ///
  /// In en, this message translates to:
  /// **'Mined'**
  String get scriptMined;

  /// Dialog title for the YouTube import flow
  ///
  /// In en, this message translates to:
  /// **'Import from YouTube'**
  String get youtubeImportTitle;

  /// Heading for the YouTube search section
  ///
  /// In en, this message translates to:
  /// **'Search YouTube'**
  String get youtubeSearchTitle;

  /// Label for the yt-dlp binary path field
  ///
  /// In en, this message translates to:
  /// **'yt-dlp executable'**
  String get youtubeBinaryPath;

  /// Placeholder for automatic yt-dlp detection
  ///
  /// In en, this message translates to:
  /// **'Auto-detect (PATH or ANDILLO_YTDLP)'**
  String get youtubeBinaryHint;

  /// Button to pick the yt-dlp executable
  ///
  /// In en, this message translates to:
  /// **'Choose…'**
  String get youtubeChooseBinary;

  /// Placeholder for the YouTube search field
  ///
  /// In en, this message translates to:
  /// **'Search Japanese videos…'**
  String get youtubeSearchHint;

  /// Button that starts a YouTube search
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get youtubeSearchAction;

  /// Toggle that filters search results to Japanese videos
  ///
  /// In en, this message translates to:
  /// **'Japanese only'**
  String get youtubeJapaneseOnly;

  /// Shown while a YouTube search is running
  ///
  /// In en, this message translates to:
  /// **'Searching YouTube…'**
  String get youtubeSearching;

  /// Empty search result state
  ///
  /// In en, this message translates to:
  /// **'No videos found.'**
  String get youtubeNoResults;

  /// Empty search result state when the Japanese filter removed everything
  ///
  /// In en, this message translates to:
  /// **'No Japanese videos matched. Turn off “Japanese only” to see all results.'**
  String get youtubeNoJapaneseResults;

  /// Label for the URL import fallback
  ///
  /// In en, this message translates to:
  /// **'Paste a YouTube URL'**
  String get youtubePasteUrl;

  /// Placeholder for a YouTube URL
  ///
  /// In en, this message translates to:
  /// **'https://www.youtube.com/watch?v=…'**
  String get youtubeUrlHint;

  /// Button that imports a pasted URL
  ///
  /// In en, this message translates to:
  /// **'Import URL'**
  String get youtubeImportUrl;

  /// Button that imports a selected search result
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get youtubeImport;

  /// Shown while a video is downloading
  ///
  /// In en, this message translates to:
  /// **'Importing…'**
  String get youtubeImporting;

  /// Badge on Japanese search results
  ///
  /// In en, this message translates to:
  /// **'Japanese'**
  String get youtubeJapaneseBadge;

  /// Fallback channel name
  ///
  /// In en, this message translates to:
  /// **'Unknown channel'**
  String get youtubeUnknownChannel;

  /// Title of the missing yt-dlp dialog
  ///
  /// In en, this message translates to:
  /// **'yt-dlp not installed'**
  String get youtubeNotInstalledTitle;

  /// Explains how to fix a missing yt-dlp binary
  ///
  /// In en, this message translates to:
  /// **'{reason}\n\nInstall yt-dlp to search and download YouTube videos.'**
  String youtubeNotInstalledBody(String reason);

  /// YouTube search error message
  ///
  /// In en, this message translates to:
  /// **'Search failed: {error}'**
  String youtubeSearchFailed(String error);

  /// YouTube import error message
  ///
  /// In en, this message translates to:
  /// **'Import failed: {error}'**
  String youtubeImportFailed(String error);

  /// Cancellation confirmation for a YouTube import
  ///
  /// In en, this message translates to:
  /// **'Import cancelled. No partial file was added.'**
  String get youtubeImportCancelled;

  /// Download stage label
  ///
  /// In en, this message translates to:
  /// **'Downloading…'**
  String get youtubeDownloading;

  /// Post-download processing stage label
  ///
  /// In en, this message translates to:
  /// **'Processing download…'**
  String get youtubeProcessing;

  /// Library registration stage label
  ///
  /// In en, this message translates to:
  /// **'Adding to library…'**
  String get youtubeRegistering;

  /// Download progress with a percentage
  ///
  /// In en, this message translates to:
  /// **'Downloading… {percent}%'**
  String youtubeDownloadPercent(String percent);

  /// Success title after importing a YouTube video
  ///
  /// In en, this message translates to:
  /// **'Video imported'**
  String get youtubeImportedTitle;

  /// Success body after importing a YouTube video
  ///
  /// In en, this message translates to:
  /// **'Added to your library.'**
  String get youtubeImportedBody;

  /// Shown when yt-dlp found Japanese captions
  ///
  /// In en, this message translates to:
  /// **'Japanese captions from YouTube were imported.'**
  String get youtubeCaptionsImported;

  /// Shown when the imported video has no Japanese captions
  ///
  /// In en, this message translates to:
  /// **'No Japanese captions were found. Generate them locally with Whisper.'**
  String get youtubeCaptionsMissing;

  /// Button that starts local ASR for the imported video
  ///
  /// In en, this message translates to:
  /// **'Generate Japanese subtitles'**
  String get youtubeGenerateSubtitles;

  /// Dismiss the subtitle generation prompt
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get youtubeNotNow;

  /// Close the import dialog
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get youtubeDone;

  /// Reset the dialog to import another video
  ///
  /// In en, this message translates to:
  /// **'Import another'**
  String get youtubeImportAnother;

  /// Shown while resolving a pasted YouTube URL
  ///
  /// In en, this message translates to:
  /// **'Looking up URL…'**
  String get youtubeUrlLookup;

  /// Title for an invalid YouTube URL
  ///
  /// In en, this message translates to:
  /// **'Invalid URL'**
  String get youtubeInvalidUrlTitle;

  /// Confirmation after local subtitle generation
  ///
  /// In en, this message translates to:
  /// **'Japanese subtitles are ready.'**
  String get youtubeSubtitlesReady;

  /// Navigation label for the gamification progress screen
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get navProgress;

  /// Progress screen title
  ///
  /// In en, this message translates to:
  /// **'Your progress'**
  String get progressTitle;

  /// Achievements tab label
  ///
  /// In en, this message translates to:
  /// **'Achievements'**
  String get progressTabAchievements;

  /// Wallet tab label
  ///
  /// In en, this message translates to:
  /// **'Wallet'**
  String get progressTabWallet;

  /// Mascot gallery tab label
  ///
  /// In en, this message translates to:
  /// **'Mascot gallery'**
  String get progressTabGallery;

  /// Shop tab label
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get progressTabShop;

  /// Coins label
  ///
  /// In en, this message translates to:
  /// **'Coins'**
  String get progressCoinsLabel;

  /// Coin balance with plural forms
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No coins} =1{1 coin} other{{count} coins}}'**
  String progressCoinsBalance(int count);

  /// Achievement unlock summary
  ///
  /// In en, this message translates to:
  /// **'{unlocked} of {total} unlocked'**
  String progressUnlockedCount(int unlocked, int total);

  /// Achievements empty state
  ///
  /// In en, this message translates to:
  /// **'No achievements yet — finish your first review.'**
  String get progressEmptyAchievements;

  /// Locked achievement label
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get progressLocked;

  /// Unlocked achievement label
  ///
  /// In en, this message translates to:
  /// **'Unlocked'**
  String get progressUnlocked;

  /// Achievement progress fraction
  ///
  /// In en, this message translates to:
  /// **'{current} / {target}'**
  String progressAchievementProgress(int current, int target);

  /// Unlock toast title
  ///
  /// In en, this message translates to:
  /// **'Achievement unlocked'**
  String get progressUnlockToastTitle;

  /// Unlock toast body with bonus coins
  ///
  /// In en, this message translates to:
  /// **'{title} · +{coins} coins'**
  String progressUnlockToastBody(String title, int coins);

  /// Recent coin ledger section title
  ///
  /// In en, this message translates to:
  /// **'Recent coins'**
  String get progressWalletRecent;

  /// Wallet empty state
  ///
  /// In en, this message translates to:
  /// **'No coins yet. Reach your daily goal to earn some.'**
  String get progressWalletEmpty;

  /// Coin ledger reason: daily goal
  ///
  /// In en, this message translates to:
  /// **'Daily goal'**
  String get progressWalletReasonDailyGoal;

  /// Coin ledger reason: reviews
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get progressWalletReasonReview;

  /// Coin ledger reason: achievement
  ///
  /// In en, this message translates to:
  /// **'Achievement bonus'**
  String get progressWalletReasonAchievement;

  /// Coin ledger reason: purchase
  ///
  /// In en, this message translates to:
  /// **'Shop purchase'**
  String get progressWalletReasonPurchase;

  /// Coin ledger reason: other bonus
  ///
  /// In en, this message translates to:
  /// **'Bonus'**
  String get progressWalletReasonBonus;

  /// Gallery equipped badge
  ///
  /// In en, this message translates to:
  /// **'Equipped'**
  String get progressGalleryEquipped;

  /// Gallery locked item condition
  ///
  /// In en, this message translates to:
  /// **'Unlock in the shop for {price} coins'**
  String progressGalleryLockedCondition(int price);

  /// Shop buy button
  ///
  /// In en, this message translates to:
  /// **'Buy'**
  String get progressShopBuy;

  /// Shop buy button with price
  ///
  /// In en, this message translates to:
  /// **'Buy for {price} coins'**
  String progressShopBuyFor(int price);

  /// Shop item already owned
  ///
  /// In en, this message translates to:
  /// **'Owned'**
  String get progressShopOwned;

  /// Equip shop item button
  ///
  /// In en, this message translates to:
  /// **'Equip'**
  String get progressShopEquip;

  /// Shop item equipped badge
  ///
  /// In en, this message translates to:
  /// **'Equipped'**
  String get progressShopEquipped;

  /// Shop purchase confirmation title
  ///
  /// In en, this message translates to:
  /// **'Buy this item?'**
  String get progressShopConfirmTitle;

  /// Shop purchase confirmation body
  ///
  /// In en, this message translates to:
  /// **'{title} for {price} coins.'**
  String progressShopConfirmBody(String title, int price);

  /// Shop purchase confirmation button
  ///
  /// In en, this message translates to:
  /// **'Buy'**
  String get progressShopConfirmBuy;

  /// Shop purchase cancel button
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get progressShopCancel;

  /// Shop insufficient coins error
  ///
  /// In en, this message translates to:
  /// **'Not enough coins.'**
  String get progressShopInsufficient;

  /// Shop purchase success
  ///
  /// In en, this message translates to:
  /// **'Purchased and added to your collection.'**
  String get progressShopPurchased;

  /// Shop already owned error
  ///
  /// In en, this message translates to:
  /// **'You already own this item.'**
  String get progressShopAlreadyOwned;

  /// Shop item missing error
  ///
  /// In en, this message translates to:
  /// **'This item is no longer available.'**
  String get progressShopNotFound;

  /// Equip success toast
  ///
  /// In en, this message translates to:
  /// **'Equipped {title}.'**
  String progressShopEquippedToast(String title);

  /// Free shop item price
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get progressShopFree;

  /// Shop item price
  ///
  /// In en, this message translates to:
  /// **'{price} coins'**
  String progressShopPrice(int price);

  /// Shop fairness note
  ///
  /// In en, this message translates to:
  /// **'Coins are earned by studying. Cosmetics only — never pay-to-win.'**
  String get progressShopSupportNote;

  /// Shop item kind: mascot
  ///
  /// In en, this message translates to:
  /// **'Mascot'**
  String get progressKindMascot;

  /// Shop item kind: background
  ///
  /// In en, this message translates to:
  /// **'Background'**
  String get progressKindBackground;

  /// Shop item kind: frame
  ///
  /// In en, this message translates to:
  /// **'Frame'**
  String get progressKindFrame;

  /// Achievement category: start
  ///
  /// In en, this message translates to:
  /// **'First steps'**
  String get progressCategoryStart;

  /// Achievement category: discipline
  ///
  /// In en, this message translates to:
  /// **'Discipline'**
  String get progressCategoryDiscipline;

  /// Achievement category: review
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get progressCategoryReview;

  /// Achievement category: mining
  ///
  /// In en, this message translates to:
  /// **'Mining'**
  String get progressCategoryMining;

  /// Achievement category: lexicon
  ///
  /// In en, this message translates to:
  /// **'Lexicon'**
  String get progressCategoryLexicon;

  /// Achievement category: immersion
  ///
  /// In en, this message translates to:
  /// **'Immersion'**
  String get progressCategoryImmersion;

  /// Achievement category: comeback
  ///
  /// In en, this message translates to:
  /// **'Comeback'**
  String get progressCategoryComeback;

  /// Achievement category: collection
  ///
  /// In en, this message translates to:
  /// **'Collection'**
  String get progressCategoryCollection;

  /// Achievement title: First steps
  ///
  /// In en, this message translates to:
  /// **'First steps'**
  String get achievementFirstStepsTitle;

  /// Achievement description: First steps
  ///
  /// In en, this message translates to:
  /// **'Create your first card and start your journey.'**
  String get achievementFirstStepsDesc;

  /// Achievement title: Daily habit
  ///
  /// In en, this message translates to:
  /// **'Daily habit'**
  String get achievementDailyGoalOneTitle;

  /// Achievement description: Daily habit
  ///
  /// In en, this message translates to:
  /// **'Reach your daily review goal once.'**
  String get achievementDailyGoalOneDesc;

  /// Achievement title: Daily discipline
  ///
  /// In en, this message translates to:
  /// **'Daily discipline'**
  String get achievementDailyGoalSevenTitle;

  /// Achievement description: Daily discipline
  ///
  /// In en, this message translates to:
  /// **'Reach your daily review goal 7 times.'**
  String get achievementDailyGoalSevenDesc;

  /// Achievement title: Unbreakable routine
  ///
  /// In en, this message translates to:
  /// **'Unbreakable routine'**
  String get achievementDailyGoalThirtyTitle;

  /// Achievement description: Unbreakable routine
  ///
  /// In en, this message translates to:
  /// **'Reach your daily review goal 30 times.'**
  String get achievementDailyGoalThirtyDesc;

  /// Achievement title: Week-long streak
  ///
  /// In en, this message translates to:
  /// **'Week-long streak'**
  String get achievementStreakSevenTitle;

  /// Achievement description: Week-long streak
  ///
  /// In en, this message translates to:
  /// **'Study for 7 days in a row.'**
  String get achievementStreakSevenDesc;

  /// Achievement title: Month-long streak
  ///
  /// In en, this message translates to:
  /// **'Month-long streak'**
  String get achievementStreakThirtyTitle;

  /// Achievement description: Month-long streak
  ///
  /// In en, this message translates to:
  /// **'Study for 30 days in a row.'**
  String get achievementStreakThirtyDesc;

  /// Achievement title: Hundred reviews
  ///
  /// In en, this message translates to:
  /// **'Hundred reviews'**
  String get achievementReviewsHundredTitle;

  /// Achievement description: Hundred reviews
  ///
  /// In en, this message translates to:
  /// **'Answer 100 reviews.'**
  String get achievementReviewsHundredDesc;

  /// Achievement title: Thousand reviews
  ///
  /// In en, this message translates to:
  /// **'Thousand reviews'**
  String get achievementReviewsThousandTitle;

  /// Achievement description: Thousand reviews
  ///
  /// In en, this message translates to:
  /// **'Answer 1,000 reviews.'**
  String get achievementReviewsThousandDesc;

  /// Achievement title: Five thousand reviews
  ///
  /// In en, this message translates to:
  /// **'Five thousand reviews'**
  String get achievementReviewsFiveThousandTitle;

  /// Achievement description: Five thousand reviews
  ///
  /// In en, this message translates to:
  /// **'Answer 5,000 reviews.'**
  String get achievementReviewsFiveThousandDesc;

  /// Achievement title: First mine
  ///
  /// In en, this message translates to:
  /// **'First mine'**
  String get achievementMinerOneTitle;

  /// Achievement description: First mine
  ///
  /// In en, this message translates to:
  /// **'Create your first mined card.'**
  String get achievementMinerOneDesc;

  /// Achievement title: Miner
  ///
  /// In en, this message translates to:
  /// **'Miner'**
  String get achievementMinerHundredTitle;

  /// Achievement description: Miner
  ///
  /// In en, this message translates to:
  /// **'Create 100 mined cards.'**
  String get achievementMinerHundredDesc;

  /// Achievement title: Deep miner
  ///
  /// In en, this message translates to:
  /// **'Deep miner'**
  String get achievementMinerFiveHundredTitle;

  /// Achievement description: Deep miner
  ///
  /// In en, this message translates to:
  /// **'Create 500 mined cards.'**
  String get achievementMinerFiveHundredDesc;

  /// Achievement title: Growing lexicon
  ///
  /// In en, this message translates to:
  /// **'Growing lexicon'**
  String get achievementLexiconHundredTitle;

  /// Achievement description: Growing lexicon
  ///
  /// In en, this message translates to:
  /// **'Mark 100 words as known.'**
  String get achievementLexiconHundredDesc;

  /// Achievement title: Word collector
  ///
  /// In en, this message translates to:
  /// **'Word collector'**
  String get achievementLexiconFiveHundredTitle;

  /// Achievement description: Word collector
  ///
  /// In en, this message translates to:
  /// **'Mark 500 words as known.'**
  String get achievementLexiconFiveHundredDesc;

  /// Achievement title: First episode
  ///
  /// In en, this message translates to:
  /// **'First episode'**
  String get achievementImmersionOneTitle;

  /// Achievement description: First episode
  ///
  /// In en, this message translates to:
  /// **'Finish watching your first episode.'**
  String get achievementImmersionOneDesc;

  /// Achievement title: Ten episodes
  ///
  /// In en, this message translates to:
  /// **'Ten episodes'**
  String get achievementImmersionTenTitle;

  /// Achievement description: Ten episodes
  ///
  /// In en, this message translates to:
  /// **'Finish watching 10 episodes.'**
  String get achievementImmersionTenDesc;

  /// Achievement title: Comeback
  ///
  /// In en, this message translates to:
  /// **'Comeback'**
  String get achievementComebackTitle;

  /// Achievement description: Comeback
  ///
  /// In en, this message translates to:
  /// **'Return after a long break.'**
  String get achievementComebackDesc;

  /// Achievement title: Crocodile friend
  ///
  /// In en, this message translates to:
  /// **'Crocodile friend'**
  String get achievementCollectorThreeTitle;

  /// Achievement description: Crocodile friend
  ///
  /// In en, this message translates to:
  /// **'Unlock 3 mascot images.'**
  String get achievementCollectorThreeDesc;

  /// Achievement title: Perfect session
  ///
  /// In en, this message translates to:
  /// **'Perfect session'**
  String get achievementPerfectSessionTitle;

  /// Achievement description: Perfect session
  ///
  /// In en, this message translates to:
  /// **'Finish a review session with at least 90% retention.'**
  String get achievementPerfectSessionDesc;

  /// Shop item title: Croc mascot
  ///
  /// In en, this message translates to:
  /// **'Croc mascot'**
  String get shopItemDefaultMascotTitle;

  /// Shop item description: Croc mascot
  ///
  /// In en, this message translates to:
  /// **'The classic Andillo mascot.'**
  String get shopItemDefaultMascotDesc;

  /// Shop item title: Croc buddy
  ///
  /// In en, this message translates to:
  /// **'Croc buddy'**
  String get shopItemCrocBuddyTitle;

  /// Shop item description: Croc buddy
  ///
  /// In en, this message translates to:
  /// **'A friendly little crocodile companion.'**
  String get shopItemCrocBuddyDesc;

  /// Shop item title: Happy star
  ///
  /// In en, this message translates to:
  /// **'Happy star'**
  String get shopItemHappyStarTitle;

  /// Shop item description: Happy star
  ///
  /// In en, this message translates to:
  /// **'Croc celebrating with sparkles.'**
  String get shopItemHappyStarDesc;

  /// Shop item title: Plush hug
  ///
  /// In en, this message translates to:
  /// **'Plush hug'**
  String get shopItemLovePlushTitle;

  /// Shop item description: Plush hug
  ///
  /// In en, this message translates to:
  /// **'A warm hug for your progress.'**
  String get shopItemLovePlushDesc;

  /// Shop item title: Cool shades
  ///
  /// In en, this message translates to:
  /// **'Cool shades'**
  String get shopItemApprovalShadesTitle;

  /// Shop item description: Cool shades
  ///
  /// In en, this message translates to:
  /// **'Approval with sunglasses and a thumbs up.'**
  String get shopItemApprovalShadesDesc;

  /// Shop item title: Shy peek
  ///
  /// In en, this message translates to:
  /// **'Shy peek'**
  String get shopItemShyPeekTitle;

  /// Shop item description: Shy peek
  ///
  /// In en, this message translates to:
  /// **'A shy crocodile peeking from a hood.'**
  String get shopItemShyPeekDesc;

  /// Shop item title: Sleepy croc
  ///
  /// In en, this message translates to:
  /// **'Sleepy croc'**
  String get shopItemSleepyYawnTitle;

  /// Shop item description: Sleepy croc
  ///
  /// In en, this message translates to:
  /// **'A cozy, yawning mascot for rest days.'**
  String get shopItemSleepyYawnDesc;

  /// Shop item title: Golden frame
  ///
  /// In en, this message translates to:
  /// **'Golden frame'**
  String get shopItemCrocFrameTitle;

  /// Shop item description: Golden frame
  ///
  /// In en, this message translates to:
  /// **'A golden frame for your favourite mascot.'**
  String get shopItemCrocFrameDesc;

  /// JLPT section title
  ///
  /// In en, this message translates to:
  /// **'JLPT'**
  String get jlptTitle;

  /// JLPT screen subtitle
  ///
  /// In en, this message translates to:
  /// **'JLPT vocabulary coverage and exam practice'**
  String get jlptSubtitle;

  /// JLPT scope: whole show
  ///
  /// In en, this message translates to:
  /// **'Whole show'**
  String get jlptShow;

  /// JLPT scope: single episode
  ///
  /// In en, this message translates to:
  /// **'Episode'**
  String get jlptEpisode;

  /// Recompute JLPT stats
  ///
  /// In en, this message translates to:
  /// **'Refresh analysis'**
  String get jlptRefresh;

  /// Progress title while analyzing JLPT vocabulary
  ///
  /// In en, this message translates to:
  /// **'Analyzing vocabulary'**
  String get jlptAnalyzingTitle;

  /// Progress label before analysis starts
  ///
  /// In en, this message translates to:
  /// **'Preparing the dictionary…'**
  String get jlptAnalyzingPreparing;

  /// Progress label while analyzing a line or episode
  ///
  /// In en, this message translates to:
  /// **'Analyzing {label}…'**
  String jlptAnalyzing(String label);

  /// Error title
  ///
  /// In en, this message translates to:
  /// **'JLPT analysis failed'**
  String get jlptErrorTitle;

  /// Empty state title
  ///
  /// In en, this message translates to:
  /// **'No Japanese subtitles'**
  String get jlptNoSubtitlesTitle;

  /// Empty state body
  ///
  /// In en, this message translates to:
  /// **'Generate or import a Japanese subtitle track first, then refresh the analysis.'**
  String get jlptNoSubtitlesBody;

  /// Difficulty label
  ///
  /// In en, this message translates to:
  /// **'Beginner'**
  String get jlptDifficultyBeginner;

  /// Difficulty label
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get jlptDifficultyEasy;

  /// Difficulty label
  ///
  /// In en, this message translates to:
  /// **'Moderate'**
  String get jlptDifficultyModerate;

  /// Difficulty label
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get jlptDifficultyHard;

  /// Difficulty label
  ///
  /// In en, this message translates to:
  /// **'Expert'**
  String get jlptDifficultyExpert;

  /// Known words summary
  ///
  /// In en, this message translates to:
  /// **'{known} of {total} words known'**
  String jlptKnownCoverage(int known, int total);

  /// Metric label
  ///
  /// In en, this message translates to:
  /// **'Unique words'**
  String get jlptUniqueWords;

  /// Metric label
  ///
  /// In en, this message translates to:
  /// **'Occurrences'**
  String get jlptOccurrences;

  /// Metric label
  ///
  /// In en, this message translates to:
  /// **'Episodes analyzed'**
  String get jlptEpisodesAnalyzed;

  /// Section title
  ///
  /// In en, this message translates to:
  /// **'Vocabulary by JLPT level'**
  String get jlptLevelBreakdown;

  /// Per-level known count
  ///
  /// In en, this message translates to:
  /// **'{known}/{total} known'**
  String jlptKnownCount(int known, int total);

  /// Share of vocabulary
  ///
  /// In en, this message translates to:
  /// **'{percent}% of vocabulary'**
  String jlptShare(int percent);

  /// Words without a JLPT tag
  ///
  /// In en, this message translates to:
  /// **'Unclassified'**
  String get jlptUnclassified;

  /// Short badge for unclassified words
  ///
  /// In en, this message translates to:
  /// **'?'**
  String get jlptUnclassifiedShort;

  /// Word list title
  ///
  /// In en, this message translates to:
  /// **'Words'**
  String get jlptWordsTitle;

  /// Filter: all levels
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get jlptFilterAll;

  /// Filter: known words
  ///
  /// In en, this message translates to:
  /// **'Known'**
  String get jlptFilterKnown;

  /// Filter: unknown words
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get jlptFilterUnknown;

  /// Search field hint
  ///
  /// In en, this message translates to:
  /// **'Search words…'**
  String get jlptSearchHint;

  /// Empty word list
  ///
  /// In en, this message translates to:
  /// **'No words match these filters.'**
  String get jlptNoWords;

  /// Open exam setup
  ///
  /// In en, this message translates to:
  /// **'Generate JLPT exam'**
  String get jlptGenerateExam;

  /// Exam setup dialog title
  ///
  /// In en, this message translates to:
  /// **'Generate exam'**
  String get jlptExamSetupTitle;

  /// Exam level selector
  ///
  /// In en, this message translates to:
  /// **'JLPT level'**
  String get jlptExamLevel;

  /// Exam question count selector
  ///
  /// In en, this message translates to:
  /// **'Questions'**
  String get jlptExamCount;

  /// Exam question types
  ///
  /// In en, this message translates to:
  /// **'Question types'**
  String get jlptExamTypes;

  /// Question type
  ///
  /// In en, this message translates to:
  /// **'Meaning'**
  String get jlptExamTypeMeaning;

  /// Question type
  ///
  /// In en, this message translates to:
  /// **'Reading'**
  String get jlptExamTypeReading;

  /// Question type
  ///
  /// In en, this message translates to:
  /// **'Fill the blank'**
  String get jlptExamTypeCloze;

  /// Start exam button
  ///
  /// In en, this message translates to:
  /// **'Start exam'**
  String get jlptExamStart;

  /// Exam screen title
  ///
  /// In en, this message translates to:
  /// **'JLPT {level} exam'**
  String jlptExamTitle(String level);

  /// Exam loading label
  ///
  /// In en, this message translates to:
  /// **'Building exam…'**
  String get jlptExamLoading;

  /// Exam error title
  ///
  /// In en, this message translates to:
  /// **'Not enough vocabulary'**
  String get jlptExamEmptyTitle;

  /// Exam progress
  ///
  /// In en, this message translates to:
  /// **'Question {current} / {total}'**
  String jlptExamQuestionProgress(int current, int total);

  /// Meaning question prompt
  ///
  /// In en, this message translates to:
  /// **'What does this word mean?'**
  String get jlptExamMeaningPrompt;

  /// Reading question prompt
  ///
  /// In en, this message translates to:
  /// **'How do you read this word?'**
  String get jlptExamReadingPrompt;

  /// Cloze question prompt
  ///
  /// In en, this message translates to:
  /// **'Choose the missing word.'**
  String get jlptExamClozePrompt;

  /// Correct answer feedback
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get jlptExamCorrect;

  /// Wrong answer feedback
  ///
  /// In en, this message translates to:
  /// **'Correct answer: {answer}'**
  String jlptExamWrong(String answer);

  /// Next question button
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get jlptExamNext;

  /// Finish exam button
  ///
  /// In en, this message translates to:
  /// **'Show result'**
  String get jlptExamFinish;

  /// Summary title
  ///
  /// In en, this message translates to:
  /// **'Exam summary'**
  String get jlptExamSummary;

  /// Exam score
  ///
  /// In en, this message translates to:
  /// **'{score} / {total}'**
  String jlptExamScore(int score, int total);

  /// Exam score percentage
  ///
  /// In en, this message translates to:
  /// **'{percent}% correct'**
  String jlptExamScorePercent(int percent);

  /// Missed words section
  ///
  /// In en, this message translates to:
  /// **'Words to review'**
  String get jlptExamMissed;

  /// Retry exam button
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get jlptExamRetry;

  /// Close exam button
  ///
  /// In en, this message translates to:
  /// **'Back to JLPT'**
  String get jlptExamClose;

  /// quizTitle
  ///
  /// In en, this message translates to:
  /// **'Clip quiz'**
  String get quizTitle;

  /// quizSubtitle
  ///
  /// In en, this message translates to:
  /// **'Check your understanding of episode scenes with short video clips'**
  String get quizSubtitle;

  /// quizNewTitle
  ///
  /// In en, this message translates to:
  /// **'New quiz'**
  String get quizNewTitle;

  /// quizNewDescription
  ///
  /// In en, this message translates to:
  /// **'Pick JLPT levels, number of questions and task types. Short video clips will be cut from this episode.'**
  String get quizNewDescription;

  /// quizLevelsLabel
  ///
  /// In en, this message translates to:
  /// **'Difficulty levels'**
  String get quizLevelsLabel;

  /// quizLevelsHint
  ///
  /// In en, this message translates to:
  /// **'You can combine several levels, e.g. N5 and N4.'**
  String get quizLevelsHint;

  /// quizLevelsRequired
  ///
  /// In en, this message translates to:
  /// **'Select at least one level.'**
  String get quizLevelsRequired;

  /// quizCountLabel
  ///
  /// In en, this message translates to:
  /// **'Number of questions'**
  String get quizCountLabel;

  /// quizTypesLabel
  ///
  /// In en, this message translates to:
  /// **'Question types'**
  String get quizTypesLabel;

  /// quizTypesRequired
  ///
  /// In en, this message translates to:
  /// **'Select at least one question type.'**
  String get quizTypesRequired;

  /// quizTypesSelectAll
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get quizTypesSelectAll;

  /// quizGenerate
  ///
  /// In en, this message translates to:
  /// **'Generate new quiz'**
  String get quizGenerate;

  /// quizGenerateAgain
  ///
  /// In en, this message translates to:
  /// **'Generate new'**
  String get quizGenerateAgain;

  /// quizGeneratingTitle
  ///
  /// In en, this message translates to:
  /// **'Preparing your quiz…'**
  String get quizGeneratingTitle;

  /// quizGeneratingPreparing
  ///
  /// In en, this message translates to:
  /// **'Loading the episode and subtitles…'**
  String get quizGeneratingPreparing;

  /// quizGeneratingQuestions
  ///
  /// In en, this message translates to:
  /// **'Building questions and answers…'**
  String get quizGeneratingQuestions;

  /// quizGeneratingClips
  ///
  /// In en, this message translates to:
  /// **'Cutting clip {current} of {total}…'**
  String quizGeneratingClips(int current, int total);

  /// quizGeneratingSaving
  ///
  /// In en, this message translates to:
  /// **'Saving the quiz…'**
  String get quizGeneratingSaving;

  /// quizErrorTitle
  ///
  /// In en, this message translates to:
  /// **'Could not generate the quiz'**
  String get quizErrorTitle;

  /// quizErrorInvalidConfig
  ///
  /// In en, this message translates to:
  /// **'The quiz settings are invalid.'**
  String get quizErrorInvalidConfig;

  /// quizErrorEpisodeNotFound
  ///
  /// In en, this message translates to:
  /// **'Episode not found.'**
  String get quizErrorEpisodeNotFound;

  /// quizErrorMissingVideo
  ///
  /// In en, this message translates to:
  /// **'The episode video file is missing. Relink the episode in the library.'**
  String get quizErrorMissingVideo;

  /// quizErrorNoSubtitles
  ///
  /// In en, this message translates to:
  /// **'This episode has no Japanese subtitles. Add subtitles before generating a quiz.'**
  String get quizErrorNoSubtitles;

  /// quizErrorNoDictionary
  ///
  /// In en, this message translates to:
  /// **'Import and enable a dictionary to generate questions.'**
  String get quizErrorNoDictionary;

  /// quizErrorNoMatchingWords
  ///
  /// In en, this message translates to:
  /// **'No words from the selected JLPT levels were found in this episode. Try different levels.'**
  String get quizErrorNoMatchingWords;

  /// quizErrorNoQuestions
  ///
  /// In en, this message translates to:
  /// **'Could not build questions from the available clips. Try more task types or different levels.'**
  String get quizErrorNoQuestions;

  /// quizErrorClipFailed
  ///
  /// In en, this message translates to:
  /// **'Could not cut a video clip. Check ffmpeg and the episode file.'**
  String get quizErrorClipFailed;

  /// quizErrorUnknown
  ///
  /// In en, this message translates to:
  /// **'Unexpected error: {details}'**
  String quizErrorUnknown(String details);

  /// quizTypeMultipleChoice
  ///
  /// In en, this message translates to:
  /// **'ABCD: word meaning'**
  String get quizTypeMultipleChoice;

  /// quizTypeFreeMeaning
  ///
  /// In en, this message translates to:
  /// **'Write what it is about'**
  String get quizTypeFreeMeaning;

  /// quizTypeTranslation
  ///
  /// In en, this message translates to:
  /// **'Give a translation'**
  String get quizTypeTranslation;

  /// quizTypeKanjiMeaning
  ///
  /// In en, this message translates to:
  /// **'What does the kanji mean'**
  String get quizTypeKanjiMeaning;

  /// quizTypeListeningChoice
  ///
  /// In en, this message translates to:
  /// **'What did you hear'**
  String get quizTypeListeningChoice;

  /// quizTypeReadingChoice
  ///
  /// In en, this message translates to:
  /// **'How is it read'**
  String get quizTypeReadingChoice;

  /// quizTypeClozeChoice
  ///
  /// In en, this message translates to:
  /// **'Fill the blank'**
  String get quizTypeClozeChoice;

  /// quizTypeTrueFalse
  ///
  /// In en, this message translates to:
  /// **'True / false'**
  String get quizTypeTrueFalse;

  /// quizHistoryTitle
  ///
  /// In en, this message translates to:
  /// **'Saved quizzes'**
  String get quizHistoryTitle;

  /// quizHistoryLoading
  ///
  /// In en, this message translates to:
  /// **'Loading saved quizzes…'**
  String get quizHistoryLoading;

  /// quizHistoryEmpty
  ///
  /// In en, this message translates to:
  /// **'No saved quizzes for this episode yet.'**
  String get quizHistoryEmpty;

  /// quizHistoryLoadError
  ///
  /// In en, this message translates to:
  /// **'Could not load saved quizzes.'**
  String get quizHistoryLoadError;

  /// quizHistoryAttempts
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No attempts} =1{1 attempt} other{{count} attempts}}'**
  String quizHistoryAttempts(int count);

  /// quizHistoryBest
  ///
  /// In en, this message translates to:
  /// **'Best score: {percent}%'**
  String quizHistoryBest(int percent);

  /// quizHistoryLast
  ///
  /// In en, this message translates to:
  /// **'Last score: {score} / {total}'**
  String quizHistoryLast(int score, int total);

  /// quizHistoryQuestions
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 question} other{{count} questions}}'**
  String quizHistoryQuestions(int count);

  /// quizHistoryReplay
  ///
  /// In en, this message translates to:
  /// **'Solve again'**
  String get quizHistoryReplay;

  /// quizHistoryNew
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get quizHistoryNew;

  /// quizHistoryResults
  ///
  /// In en, this message translates to:
  /// **'Results'**
  String get quizHistoryResults;

  /// quizHistoryDelete
  ///
  /// In en, this message translates to:
  /// **'Delete quiz'**
  String get quizHistoryDelete;

  /// quizHistoryDeleteConfirm
  ///
  /// In en, this message translates to:
  /// **'Delete this quiz together with its clips and saved results?'**
  String get quizHistoryDeleteConfirm;

  /// quizHistoryCreatedAt
  ///
  /// In en, this message translates to:
  /// **'Created {date}'**
  String quizHistoryCreatedAt(String date);

  /// quizHistoryNoAttempts
  ///
  /// In en, this message translates to:
  /// **'No completed attempts'**
  String get quizHistoryNoAttempts;

  /// quizAttemptsTitle
  ///
  /// In en, this message translates to:
  /// **'Quiz results'**
  String get quizAttemptsTitle;

  /// quizAttemptsEmpty
  ///
  /// In en, this message translates to:
  /// **'This quiz has no completed attempts yet.'**
  String get quizAttemptsEmpty;

  /// quizAttemptScore
  ///
  /// In en, this message translates to:
  /// **'{score} / {total} · {percent}%'**
  String quizAttemptScore(int score, int total, int percent);

  /// quizAttemptDuration
  ///
  /// In en, this message translates to:
  /// **'Time: {duration}'**
  String quizAttemptDuration(String duration);

  /// quizSummaryClose
  ///
  /// In en, this message translates to:
  /// **'Back to quizzes'**
  String get quizSummaryClose;

  /// quizSummaryRetry
  ///
  /// In en, this message translates to:
  /// **'Solve again'**
  String get quizSummaryRetry;

  /// quizSummaryNew
  ///
  /// In en, this message translates to:
  /// **'New quiz'**
  String get quizSummaryNew;

  /// quizLoading
  ///
  /// In en, this message translates to:
  /// **'Loading quiz…'**
  String get quizLoading;

  /// quizQuestionProgress
  ///
  /// In en, this message translates to:
  /// **'Question {current} / {total}'**
  String quizQuestionProgress(int current, int total);

  /// quizClipUnavailable
  ///
  /// In en, this message translates to:
  /// **'The video clip is unavailable.'**
  String get quizClipUnavailable;

  /// quizClipError
  ///
  /// In en, this message translates to:
  /// **'Could not play the clip: {details}'**
  String quizClipError(String details);

  /// quizPlayClip
  ///
  /// In en, this message translates to:
  /// **'Play clip'**
  String get quizPlayClip;

  /// quizPauseClip
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get quizPauseClip;

  /// quizReplayClip
  ///
  /// In en, this message translates to:
  /// **'Replay clip'**
  String get quizReplayClip;

  /// quizPromptMultipleChoice
  ///
  /// In en, this message translates to:
  /// **'What does the word「{word}」mean?'**
  String quizPromptMultipleChoice(String word);

  /// quizPromptFreeMeaning
  ///
  /// In en, this message translates to:
  /// **'Explain in your own words what is happening in this scene.'**
  String get quizPromptFreeMeaning;

  /// quizPromptTranslation
  ///
  /// In en, this message translates to:
  /// **'Translate this fragment.'**
  String get quizPromptTranslation;

  /// quizPromptKanjiMeaning
  ///
  /// In en, this message translates to:
  /// **'What does the kanji「{kanji}」mean?'**
  String quizPromptKanjiMeaning(String kanji);

  /// quizPromptListening
  ///
  /// In en, this message translates to:
  /// **'Which word can you hear in this clip?'**
  String get quizPromptListening;

  /// quizPromptReading
  ///
  /// In en, this message translates to:
  /// **'How do you read the word「{word}」?'**
  String quizPromptReading(String word);

  /// quizPromptCloze
  ///
  /// In en, this message translates to:
  /// **'Fill in the missing word.'**
  String get quizPromptCloze;

  /// quizPromptTrueFalse
  ///
  /// In en, this message translates to:
  /// **'Is this statement true?'**
  String get quizPromptTrueFalse;

  /// quizTrue
  ///
  /// In en, this message translates to:
  /// **'True'**
  String get quizTrue;

  /// quizFalse
  ///
  /// In en, this message translates to:
  /// **'False'**
  String get quizFalse;

  /// quizStatementWord
  ///
  /// In en, this message translates to:
  /// **'The word「{word}」appears in this clip.'**
  String quizStatementWord(String word);

  /// quizFreeHint
  ///
  /// In en, this message translates to:
  /// **'Write your answer in Polish, English or Japanese…'**
  String get quizFreeHint;

  /// quizSubmit
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get quizSubmit;

  /// quizDontKnow
  ///
  /// In en, this message translates to:
  /// **'I don\'t know'**
  String get quizDontKnow;

  /// quizYourAnswer
  ///
  /// In en, this message translates to:
  /// **'Your answer'**
  String get quizYourAnswer;

  /// quizReferenceTranslation
  ///
  /// In en, this message translates to:
  /// **'Reference translation'**
  String get quizReferenceTranslation;

  /// quizReferenceMeaning
  ///
  /// In en, this message translates to:
  /// **'Model answer'**
  String get quizReferenceMeaning;

  /// quizKeyWords
  ///
  /// In en, this message translates to:
  /// **'Keywords'**
  String get quizKeyWords;

  /// quizTranscript
  ///
  /// In en, this message translates to:
  /// **'Clip transcript'**
  String get quizTranscript;

  /// quizSelfGradePrompt
  ///
  /// In en, this message translates to:
  /// **'Was your answer a match?'**
  String get quizSelfGradePrompt;

  /// quizSelfGradeCorrect
  ///
  /// In en, this message translates to:
  /// **'Count as correct'**
  String get quizSelfGradeCorrect;

  /// quizSelfGradeWrong
  ///
  /// In en, this message translates to:
  /// **'Do not count'**
  String get quizSelfGradeWrong;

  /// quizFreeSuggestedCorrect
  ///
  /// In en, this message translates to:
  /// **'Your answer contains the key words.'**
  String get quizFreeSuggestedCorrect;

  /// quizFreeSuggestedWrong
  ///
  /// In en, this message translates to:
  /// **'Some key words are missing — compare with the model answer.'**
  String get quizFreeSuggestedWrong;

  /// quizCorrect
  ///
  /// In en, this message translates to:
  /// **'Correct!'**
  String get quizCorrect;

  /// quizIncorrect
  ///
  /// In en, this message translates to:
  /// **'Incorrect'**
  String get quizIncorrect;

  /// quizCorrectAnswer
  ///
  /// In en, this message translates to:
  /// **'Correct answer: {answer}'**
  String quizCorrectAnswer(String answer);

  /// quizExplanation
  ///
  /// In en, this message translates to:
  /// **'Explanation'**
  String get quizExplanation;

  /// quizNext
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get quizNext;

  /// quizFinish
  ///
  /// In en, this message translates to:
  /// **'Show result'**
  String get quizFinish;

  /// quizSummaryTitle
  ///
  /// In en, this message translates to:
  /// **'Quiz result'**
  String get quizSummaryTitle;

  /// quizSummaryScore
  ///
  /// In en, this message translates to:
  /// **'{score} / {total}'**
  String quizSummaryScore(int score, int total);

  /// quizSummaryPercent
  ///
  /// In en, this message translates to:
  /// **'{percent}% correct'**
  String quizSummaryPercent(int percent);

  /// quizSummarySaved
  ///
  /// In en, this message translates to:
  /// **'The quiz and result were saved locally.'**
  String get quizSummarySaved;

  /// quizSummaryMissed
  ///
  /// In en, this message translates to:
  /// **'Questions to review'**
  String get quizSummaryMissed;

  /// quizSummaryByType
  ///
  /// In en, this message translates to:
  /// **'By question type'**
  String get quizSummaryByType;

  /// quizSummarySaveError
  ///
  /// In en, this message translates to:
  /// **'Could not save the result: {details}'**
  String quizSummarySaveError(String details);

  /// quizHistoryDeleteError
  ///
  /// In en, this message translates to:
  /// **'Could not delete the quiz: {details}'**
  String quizHistoryDeleteError(String details);

  /// quizSavingResult
  ///
  /// In en, this message translates to:
  /// **'Saving result…'**
  String get quizSavingResult;

  /// quizReviewTitle
  ///
  /// In en, this message translates to:
  /// **'Questions and clips'**
  String get quizReviewTitle;

  /// quizReferenceFallback
  ///
  /// In en, this message translates to:
  /// **'No translation subtitle — use these meanings:'**
  String get quizReferenceFallback;

  /// quizListeningHint
  ///
  /// In en, this message translates to:
  /// **'You will hear the whole utterance first, then the fragment with the word.'**
  String get quizListeningHint;

  /// quizClipFocus
  ///
  /// In en, this message translates to:
  /// **'Play fragment'**
  String get quizClipFocus;

  /// quizReviewQuestion
  ///
  /// In en, this message translates to:
  /// **'Question {current}'**
  String quizReviewQuestion(int current);

  /// quizGeneratingTranslations
  ///
  /// In en, this message translates to:
  /// **'Translating utterances…'**
  String get quizGeneratingTranslations;

  /// quizSubtitleOffsetLabel
  ///
  /// In en, this message translates to:
  /// **'Subtitle offset (ms)'**
  String get quizSubtitleOffsetLabel;

  /// quizSubtitleOffsetHint
  ///
  /// In en, this message translates to:
  /// **'Use the same offset as in the player. Positive shifts subtitles and clip starts earlier, negative shifts them later.'**
  String get quizSubtitleOffsetHint;

  /// quizSubtitleOffsetReset
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get quizSubtitleOffsetReset;

  /// quizPreviewPlayerTitle
  ///
  /// In en, this message translates to:
  /// **'Subtitle preview'**
  String get quizPreviewPlayerTitle;

  /// quizPreviewPlayerHint
  ///
  /// In en, this message translates to:
  /// **'Check subtitle sync with the selected offset before generating the quiz.'**
  String get quizPreviewPlayerHint;

  /// quizPreviewPlay
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get quizPreviewPlay;

  /// quizPreviewPreviousLine
  ///
  /// In en, this message translates to:
  /// **'Previous subtitle'**
  String get quizPreviewPreviousLine;

  /// quizPreviewNextLine
  ///
  /// In en, this message translates to:
  /// **'Next subtitle'**
  String get quizPreviewNextLine;

  /// quizPreviewNoSubtitle
  ///
  /// In en, this message translates to:
  /// **'No subtitle at this position'**
  String get quizPreviewNoSubtitle;

  /// quizPreviewOffset
  ///
  /// In en, this message translates to:
  /// **'Offset: {offset} ms'**
  String quizPreviewOffset(int offset);

  /// quizPreviewUnavailable
  ///
  /// In en, this message translates to:
  /// **'Video preview is unavailable.'**
  String get quizPreviewUnavailable;

  /// homeContinueRemove
  ///
  /// In en, this message translates to:
  /// **'Remove from continue watching'**
  String get homeContinueRemove;

  /// homeContinueRemoved
  ///
  /// In en, this message translates to:
  /// **'Removed from continue watching'**
  String get homeContinueRemoved;

  /// homeContinueUndo
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get homeContinueUndo;

  /// homeContinuePrevious
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get homeContinuePrevious;

  /// homeContinueNext
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get homeContinueNext;

  /// quizAudioTrackLabel
  ///
  /// In en, this message translates to:
  /// **'Audio language'**
  String get quizAudioTrackLabel;

  /// quizAudioTrackHint
  ///
  /// In en, this message translates to:
  /// **'Choose the audio track used for clips and the preview player.'**
  String get quizAudioTrackHint;

  /// quizAudioDefaultTrack
  ///
  /// In en, this message translates to:
  /// **'Default audio track'**
  String get quizAudioDefaultTrack;

  /// quizAudioDefaultBadge
  ///
  /// In en, this message translates to:
  /// **'default'**
  String get quizAudioDefaultBadge;

  /// quizAudioTrackNumber
  ///
  /// In en, this message translates to:
  /// **'Track {number}'**
  String quizAudioTrackNumber(int number);

  /// quizSubtitleTrackLabel
  ///
  /// In en, this message translates to:
  /// **'Subtitle source'**
  String get quizSubtitleTrackLabel;

  /// quizSubtitleTrackHint
  ///
  /// In en, this message translates to:
  /// **'Choose an existing subtitle file, import another file, or generate subtitles from transcription.'**
  String get quizSubtitleTrackHint;

  /// quizSubtitlePickFile
  ///
  /// In en, this message translates to:
  /// **'Choose file…'**
  String get quizSubtitlePickFile;

  /// quizSubtitleGenerate
  ///
  /// In en, this message translates to:
  /// **'Generate from transcription'**
  String get quizSubtitleGenerate;

  /// quizSubtitleGeneratedBadge
  ///
  /// In en, this message translates to:
  /// **'transcription'**
  String get quizSubtitleGeneratedBadge;

  /// quizSubtitlePrimaryBadge
  ///
  /// In en, this message translates to:
  /// **'primary'**
  String get quizSubtitlePrimaryBadge;

  /// quizNoSubtitleTracks
  ///
  /// In en, this message translates to:
  /// **'No subtitles. Choose a file or generate from transcription.'**
  String get quizNoSubtitleTracks;

  /// quizSubtitleAdded
  ///
  /// In en, this message translates to:
  /// **'Subtitles added'**
  String get quizSubtitleAdded;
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
