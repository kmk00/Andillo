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

  @override
  String get playerSpikeTitle => 'Player spike';

  @override
  String get playerSpikeLabel => 'Player spike';

  @override
  String get playerOpenVideo => 'Open video';

  @override
  String get playerNoVideoTitle => 'No video loaded';

  @override
  String get playerNoVideoBody =>
      'Pick a local MKV/MP4 to test media_kit playback, audio tracks and hwdec.';

  @override
  String get playerPlay => 'Play';

  @override
  String get playerPause => 'Pause';

  @override
  String get playerBack10 => 'Back 10s';

  @override
  String get playerForward10 => 'Forward 10s';

  @override
  String get playerVolume => 'Volume';

  @override
  String get playerSpeed => 'Speed';

  @override
  String get playerAudioTrack => 'Audio track';

  @override
  String get playerSubtitlesOff => 'Subtitles off';

  @override
  String get playerOpenSubtitles => 'Open subtitles';

  @override
  String get playerNextSubtitles => 'Next subtitles';

  @override
  String get playerSubtitlesEarlier => 'Subtitles earlier';

  @override
  String get playerSubtitlesLater => 'Subtitles later';

  @override
  String get playerDiagnostics => 'Diagnostics';

  @override
  String get playerNoAudioTracks => 'No audio tracks';

  @override
  String get playerError => 'Playback error';

  @override
  String get hoverSpikeTitle => 'Hover spike';

  @override
  String get hoverSpikeLabel => 'Hover spike';

  @override
  String get hoverSpikeHint =>
      'Hover a token to measure popup latency and frame timings.';

  @override
  String get hoverSpikeDummyNote =>
      'Dummy dictionary entries — real lookup comes in P2.';

  @override
  String get hoverSpikeHoverLatency => 'Hover latency';

  @override
  String get hoverSpikeFrameStats => 'Frame stats';

  @override
  String get hoverSpikeReset => 'Reset stats';

  @override
  String get hoverSpikeVariantWidget => 'WidgetSpan';

  @override
  String get hoverSpikeVariantRich => 'RichText + hit-test';

  @override
  String get dictionaryTitle => 'Dictionary';

  @override
  String get dictionaryImport => 'Import Yomitan ZIP';

  @override
  String get dictionaryImporting => 'Importing…';

  @override
  String get dictionarySources => 'Sources';

  @override
  String get dictionaryNoSources => 'No dictionaries installed';

  @override
  String get dictionaryNoSourcesBody =>
      'Import a Yomitan ZIP such as Jitendex, JMdict or KANJIDIC.';

  @override
  String dictionaryTerms(int count) {
    return '$count terms';
  }

  @override
  String dictionaryKanjiCount(int count) {
    return '$count kanji';
  }

  @override
  String get dictionaryEnabled => 'Enabled';

  @override
  String get dictionaryPriorityUp => 'Increase priority';

  @override
  String get dictionaryPriorityDown => 'Decrease priority';

  @override
  String get dictionaryDelete => 'Delete dictionary';

  @override
  String get dictionaryPreview => 'Preview';

  @override
  String get dictionaryPreviewHint => 'Hover a word to open the dictionary.';

  @override
  String get dictionaryMarkKnown => 'Mark known';

  @override
  String get dictionaryKnown => 'Known';

  @override
  String get dictionaryCopy => 'Copy';

  @override
  String get dictionaryClose => 'Close';

  @override
  String get dictionaryDeinflection => 'Deinflection';

  @override
  String get dictionaryFrequency => 'Frequency';

  @override
  String get dictionaryPitch => 'Pitch';

  @override
  String get dictionaryKanji => 'Kanji';

  @override
  String get dictionaryAddToDeck => 'Add to deck';

  @override
  String get dictionaryMarkUnknown => 'Mark unknown';

  @override
  String get dictionaryCopied => 'Copied to clipboard';

  @override
  String get dictionaryNoDefinition => 'No definition available';

  @override
  String dictionaryStrokes(int count) {
    return 'Strokes $count';
  }

  @override
  String dictionaryGrade(String grade) {
    return 'Grade $grade';
  }

  @override
  String dictionaryImportSuccess(String name) {
    return 'Imported $name';
  }

  @override
  String get dictionaryImportFailed => 'Import failed';

  @override
  String get dictionaryImportHint =>
      'Select a Yomitan v3 ZIP (Jitendex, JMdict or KANJIDIC).';

  @override
  String get dictionaryDeleteConfirmTitle => 'Delete dictionary?';

  @override
  String dictionaryDeleteConfirmBody(String name) {
    return 'This removes $name and all of its entries.';
  }

  @override
  String get dictionaryCancel => 'Cancel';

  @override
  String get dictionaryDeleteAction => 'Delete';

  @override
  String get dictionaryImportProgress => 'Importing dictionary…';

  @override
  String get dictionaryPriority => 'Priority';

  @override
  String dictionaryPriorityValue(int value) {
    return 'Priority $value';
  }

  @override
  String dictionaryImportedAt(String date) {
    return 'Imported $date';
  }

  @override
  String get dictionaryEmptyPreview =>
      'Import a dictionary to test hover lookups.';

  @override
  String get dictionarySearch => 'Lookup';

  @override
  String get dictionarySearchHint => 'Type Japanese to test the dictionary';

  @override
  String dictionaryResultsEmpty(String query) {
    return 'No matches for \"$query\"';
  }

  @override
  String get dictionaryKnownHint =>
      'Known words are dimmed in subtitles and popups.';

  @override
  String get miningComposeTitle => 'New card';

  @override
  String get miningComposeHint => 'Edit the card before saving.';

  @override
  String get miningExpression => 'Word';

  @override
  String get miningReading => 'Reading';

  @override
  String get miningSentence => 'Sentence';

  @override
  String get miningTranslation => 'Translation';

  @override
  String get miningDefinition => 'Definition';

  @override
  String get miningNotes => 'Notes';

  @override
  String get miningDeck => 'Deck';

  @override
  String get miningTags => 'Tags';

  @override
  String get miningTagsHint => 'Comma-separated tags';

  @override
  String get miningCardTypes => 'Card types';

  @override
  String get miningMedia => 'Media';

  @override
  String get miningAudio => 'Audio';

  @override
  String get miningImage => 'Image';

  @override
  String get miningVideo => 'Video';

  @override
  String get miningVideoHeight => 'Video height';

  @override
  String get miningSave => 'Save card';

  @override
  String get miningSaved => 'Card saved';

  @override
  String get miningSaveError => 'Could not save the card';

  @override
  String get miningRequired => 'Word and sentence are required';

  @override
  String get miningNoDecks => 'Create a deck first';

  @override
  String get miningCreateDeck => 'Create deck';

  @override
  String get miningPreview => 'Preview';

  @override
  String get miningSource => 'Source';

  @override
  String get miningMediaQueued => 'Media generation queued';

  @override
  String get miningAudioAlways => 'Audio is generated by default.';

  @override
  String get miningAddToDeck => 'Add to deck';

  @override
  String get miningTagSuggestions => 'Existing tags';

  @override
  String get miningNoDefinitions => 'No dictionary definition attached.';

  @override
  String get miningMediaUnavailable =>
      'Open the player to generate audio, image and video clips.';

  @override
  String get cardSentenceRecognition => 'Sentence recognition';

  @override
  String get cardListening => 'Listening';

  @override
  String get cardWordRecognition => 'Word recognition';

  @override
  String get cardCloze => 'Cloze';

  @override
  String get decksCreateTitle => 'New deck';

  @override
  String get decksName => 'Deck name';

  @override
  String get decksParent => 'Parent deck';

  @override
  String get decksNoNotes => 'No cards in this deck yet.';

  @override
  String get decksSearchHint => 'Search word or sentence';

  @override
  String get decksAllNotes => 'All notes';

  @override
  String decksNewCount(int count) {
    return '$count new';
  }

  @override
  String decksDueCount(int count) {
    return '$count due';
  }

  @override
  String get decksNoDecks => 'No decks yet';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonCreate => 'Create';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonSave => 'Save';

  @override
  String decksDeleteConfirm(String name) {
    return 'Delete $name and all its notes?';
  }

  @override
  String get commonRename => 'Rename';

  @override
  String get decksRenameTitle => 'Rename deck';

  @override
  String get decksDeleteNote => 'Delete note';

  @override
  String get decksDeleteNoteConfirm => 'Delete this note and its cards?';

  @override
  String get decksAllTags => 'All tags';

  @override
  String decksCardsCount(int count) {
    return '$count cards';
  }

  @override
  String get decksSaveFilter => 'Save filter';

  @override
  String get decksFilterName => 'Filter name';

  @override
  String get decksFilters => 'Saved filters';

  @override
  String get noteMedia => 'Card media';

  @override
  String get noteMediaEmpty => 'No media generated yet.';

  @override
  String get mediaRegenerate => 'Regenerate';

  @override
  String get mediaDelete => 'Delete media';

  @override
  String get mediaMissing => 'File missing';

  @override
  String get mediaNoSource => 'Source video is no longer available.';

  @override
  String get mediaPending => 'Pending';

  @override
  String get mediaRunning => 'Generating';

  @override
  String get mediaDone => 'Ready';

  @override
  String get mediaError => 'Error';

  @override
  String get mediaCancelled => 'Cancelled';

  @override
  String get decksDeleteTitle => 'Delete deck';
}
