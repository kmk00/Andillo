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
  String get playerBoundEpisodeMessage =>
      'This player is bound to the current episode. Return to the library to choose another.';

  @override
  String get playerBoundEpisodeEmptyBody =>
      'This player is bound to a library episode. Return to the library to choose an episode.';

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
  String get playerSettings => 'Player settings';

  @override
  String get playerSubtitlesOff => 'Subtitles off';

  @override
  String get playerSubtitles => 'Subtitles';

  @override
  String get playerSubtitlesExternal => 'External file';

  @override
  String get playerSubtitlesExtracting => 'Extracting embedded subtitles…';

  @override
  String get playerSubtitlesNoEmbedded =>
      'No supported embedded text subtitles found. Bitmap subtitles (PGS/DVD) are not supported by the overlay.';

  @override
  String get playerOpenSubtitles => 'Open subtitles';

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
  String get playerGeneratingCard => 'Generating card…';

  @override
  String get playerFullscreen => 'Fullscreen';

  @override
  String get playerExitFullscreen => 'Exit fullscreen';

  @override
  String get playerShortcuts => 'Player shortcuts';

  @override
  String get playerShortcutPlayPause => 'Play / pause';

  @override
  String get playerShortcutSeekBack15 => 'Seek back 15 s';

  @override
  String get playerShortcutSeekForward15 => 'Seek forward 15 s';

  @override
  String get playerShortcutSeekBack10 => 'Seek back 10 s';

  @override
  String get playerShortcutSeekForward10 => 'Seek forward 10 s';

  @override
  String get playerShortcutPreviousLine => 'Previous subtitle line';

  @override
  String get playerShortcutNextLine => 'Next subtitle line';

  @override
  String get playerShortcutVolumeUpDown => 'Volume up / down';

  @override
  String get playerShortcutMute => 'Mute / unmute';

  @override
  String get playerShortcutToggleFurigana => 'Toggle furigana';

  @override
  String get playerShortcutToggleTranslation =>
      'Show / hide translation subtitles';

  @override
  String get playerFuriganaOn => 'Furigana on';

  @override
  String get playerFuriganaOff => 'Furigana off';

  @override
  String get playerLoopLine => 'Loop current line';

  @override
  String get playerLoopActive => 'Looping line';

  @override
  String get playerLoopOn => 'Looping current line';

  @override
  String get playerLoopOff => 'Line loop off';

  @override
  String get playerHeatmapTitle => 'Unknown words';

  @override
  String playerHeatmapSummary(int unknown, int total) {
    return '$unknown of $total words unknown';
  }

  @override
  String get playerHeatmapLoading => 'Analyzing subtitles…';

  @override
  String get playerHeatmapNoDictionary =>
      'Install a dictionary to see unknown words in this episode.';

  @override
  String get playerHeatmapUnavailable =>
      'No dictionary matches in this subtitle track.';

  @override
  String get playerHeatmapFailed => 'Could not analyze this subtitle track.';

  @override
  String get playerHeatmapIPlusOne => 'i+1 line';

  @override
  String get playerHeatmapLowUnknown => 'Low-unknown line';

  @override
  String get playerHeatmapSuggestionHint =>
      'Jump to a nearby line with one unknown word.';

  @override
  String playerHeatmapBucketTooltip(String time, int unknown, int total) {
    return '$time · $unknown/$total unknown';
  }

  @override
  String get playerTranslationSubtitles => 'Translation subtitles';

  @override
  String get playerTranslationOpen => 'Open translation subtitles';

  @override
  String get playerTranslationClear => 'Clear translation subtitles';

  @override
  String get playerTranslationChooserTitle => 'Translation subtitles';

  @override
  String get playerTranslationExternal => 'External file…';

  @override
  String get playerTranslationNoEmbedded =>
      'No embedded text tracks were found. Bitmap subtitles (PGS/DVD) cannot be rendered by the overlay.';

  @override
  String get playerTranslationPrimaryConflict =>
      'This track is already the primary subtitle track.';

  @override
  String get playerTranslationExtracting => 'Extracting embedded subtitle…';

  @override
  String playerTranslationFailed(String error) {
    return 'Could not load the translation subtitle: $error';
  }

  @override
  String get playerShortcutLoopLine => 'Loop current line';

  @override
  String get playerShortcutSpeedDownUp => 'Speed down / up';

  @override
  String get playerShortcutToggleFullscreen => 'Toggle fullscreen';

  @override
  String get playerShortcutExitFullscreen => 'Exit fullscreen';

  @override
  String get playerShortcutHelp => 'Show this help';

  @override
  String get playerShortcutTutor => 'Explain current line with tutor';

  @override
  String get playerShortcutToggleTutor => 'Open / close tutor panel';

  @override
  String get playerTutorNoLine => 'No active subtitle line to explain.';

  @override
  String get playerShortcutAiNote =>
      'While the AI question field is focused, typing is not intercepted. Ctrl+T opens or closes the tutor panel.';

  @override
  String get hoverSpikeTitle => 'Hover spike';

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
  String get miningReusingDefaults =>
      'Reusing the last deck and tags from this viewing session.';

  @override
  String get miningDefaultsDeckMissing =>
      'The remembered deck no longer exists. Using the default deck instead.';

  @override
  String get cardSentenceRecognition => 'Sentence recognition';

  @override
  String get cardListening => 'Listening';

  @override
  String get cardWordRecognition => 'Word recognition';

  @override
  String get cardCloze => 'Cloze';

  @override
  String get cardStateNew => 'new';

  @override
  String get cardStateLearning => 'learning';

  @override
  String get cardStateRelearning => 'relearning';

  @override
  String get cardStateReview => 'review';

  @override
  String cardTypeSemantics(String type) {
    return 'Card type: $type';
  }

  @override
  String cardStateSemantics(String state) {
    return 'Card state: $state';
  }

  @override
  String cardTagSemantics(String tag) {
    return 'Tag: $tag';
  }

  @override
  String cardMoreTags(int count) {
    return '$count more tags';
  }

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
  String get decksPreview => 'Preview cards';

  @override
  String get decksPreviewTitle => 'Card preview';

  @override
  String get decksPreviewEmpty => 'No cards to preview in this deck.';

  @override
  String get decksPreviewHint => 'Use ← / → to switch cards.';

  @override
  String get decksPreviewPrevious => 'Previous card';

  @override
  String get decksPreviewNext => 'Next card';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonClear => 'Clear';

  @override
  String get commonUndo => 'Undo';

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

  @override
  String get reviewTitle => 'Review';

  @override
  String get reviewAllCaughtUp => 'All caught up';

  @override
  String get reviewAllCaughtUpBody => 'No cards are due right now.';

  @override
  String get reviewShowAnswer => 'Show answer';

  @override
  String get reviewAgain => 'Again';

  @override
  String get reviewHard => 'Hard';

  @override
  String get reviewGood => 'Good';

  @override
  String get reviewEasy => 'Easy';

  @override
  String get reviewUndo => 'Undo';

  @override
  String get reviewSummary => 'Session summary';

  @override
  String get reviewReviewed => 'Reviewed';

  @override
  String get reviewRetention => 'Retention';

  @override
  String get reviewTime => 'Time';

  @override
  String reviewProgress(int current, int total) {
    return '$current / $total';
  }

  @override
  String get reviewListeningHint => 'Listen and recall the sentence.';

  @override
  String get reviewNoMedia => 'No media';

  @override
  String get reviewNoAudio => 'No audio for this card';

  @override
  String get reviewAudioPlaying => 'Playing audio';

  @override
  String reviewDailyGoalRemaining(int count) {
    return '$count left today';
  }

  @override
  String reviewGoalReachedBody(int reviewed, int goal) {
    return 'You answered $reviewed of $goal cards today. Come back after the next day cutover.';
  }

  @override
  String get reviewSuspend => 'Suspend card';

  @override
  String get reviewBury => 'Bury for a day';

  @override
  String get reviewReset => 'Reset card';

  @override
  String get reviewSetDue => 'Set due now';

  @override
  String get reviewSuspended => 'Card suspended';

  @override
  String get reviewBuried => 'Card buried';

  @override
  String get reviewResetDone => 'Card reset';

  @override
  String get reviewSource => 'Source';

  @override
  String get reviewStart => 'Start review';

  @override
  String get reviewBackToDecks => 'Back to decks';

  @override
  String get statsTitle => 'Statistics';

  @override
  String get statsDueNow => 'Due now';

  @override
  String get statsNewCards => 'New cards';

  @override
  String get statsReviewsToday => 'Reviews today';

  @override
  String get statsRetention => 'Retention';

  @override
  String get statsAverageTime => 'Average time';

  @override
  String get statsForecast => 'Next 30 days';

  @override
  String get statsHeatmap => 'Last 30 days';

  @override
  String get statsNoData => 'No reviews yet';

  @override
  String get decksOptions => 'Deck options';

  @override
  String get deckBackgroundTitle => 'Deck background';

  @override
  String get deckBackgroundDesc =>
      'Shown behind this deck\'s notes, preview and reviews. Uses the app background blur, dim and scale settings.';

  @override
  String get deckBackgroundChoose => 'Choose image…';

  @override
  String get deckBackgroundRemove => 'Remove background';

  @override
  String get deckBackgroundNone => 'No background selected';

  @override
  String get srsNewPerDay => 'New cards/day';

  @override
  String get srsReviewsPerDay => 'Reviews/day';

  @override
  String get srsLearningSteps => 'Learning steps';

  @override
  String get srsRelearningSteps => 'Relearning steps';

  @override
  String get srsDesiredRetention => 'Desired retention';

  @override
  String get srsMaximumInterval => 'Maximum interval (days)';

  @override
  String get srsBurySiblings => 'Bury siblings';

  @override
  String get srsNewOrder => 'New card order';

  @override
  String get srsOrderSource => 'Source order';

  @override
  String get srsOrderRandom => 'Random';

  @override
  String get srsOrderCreated => 'Newest first';

  @override
  String get commonDone => 'Done';

  @override
  String get statsCardsTotal => 'Cards total';

  @override
  String get aiTitle => 'AI';

  @override
  String get aiSettings => 'AI settings';

  @override
  String get aiProfiles => 'Profiles';

  @override
  String get aiAddProfile => 'Add profile';

  @override
  String get aiEditProfile => 'Edit profile';

  @override
  String get aiDeleteProfile => 'Delete profile';

  @override
  String get aiSetActive => 'Set active';

  @override
  String get aiActive => 'Active';

  @override
  String get aiProvider => 'Provider';

  @override
  String get aiName => 'Name';

  @override
  String get aiBaseUrl => 'Base URL';

  @override
  String get aiModel => 'Model';

  @override
  String get aiApiKey => 'API key';

  @override
  String get aiApiKeyHint =>
      'Stored in the system keychain, never in the database.';

  @override
  String get aiFetchModels => 'Fetch models';

  @override
  String get aiTestConnection => 'Test connection';

  @override
  String get aiConnectionOk => 'Connection OK';

  @override
  String get aiConnectionFailed => 'Connection failed';

  @override
  String get aiNoProfiles => 'No AI profiles configured.';

  @override
  String get aiConfigure => 'Configure AI';

  @override
  String get aiPanelTitle => 'AI tutor';

  @override
  String get aiExplainLine => 'Explain line';

  @override
  String get aiExplainWord => 'Word';

  @override
  String get aiKanji => 'Kanji';

  @override
  String get aiTranslate => 'Translate';

  @override
  String get aiExamples => 'Examples';

  @override
  String get aiQuiz => 'Quiz';

  @override
  String get aiQuizGenerating => 'Generating a quiz question…';

  @override
  String get aiQuizCorrect => 'Correct!';

  @override
  String get aiQuizIncorrect => 'Not quite.';

  @override
  String get aiQuizExplanation => 'Explanation';

  @override
  String get aiQuizNext => 'Next question';

  @override
  String get aiQuizFallback =>
      'The AI did not return a structured quiz, so the raw answer is shown below.';

  @override
  String get aiAsk => 'Ask AI';

  @override
  String get aiStop => 'Stop';

  @override
  String get aiRegenerate => 'Regenerate';

  @override
  String get aiCopy => 'Copy';

  @override
  String get aiCopied => 'Copied';

  @override
  String get aiClear => 'Clear';

  @override
  String get aiIncludePrevious => 'Include previous lines';

  @override
  String get aiPrivacy =>
      'Only text context is sent. No video, audio or file paths.';

  @override
  String get aiNoKey => 'API key missing';

  @override
  String get aiLoading => 'Thinking…';

  @override
  String get aiNoLine => 'No active subtitle.';

  @override
  String get aiQuestionHint => 'Ask about this line…';

  @override
  String get aiSelectWordHint =>
      'Pause playback, hold Shift and hover a word in the subtitle. Then choose Ask AI in the dictionary.';

  @override
  String get aiSend => 'Send';

  @override
  String get aiCacheHit => 'From cache';

  @override
  String get aiClearHistory => 'Clear history';

  @override
  String get aiClearCache => 'Clear cache';

  @override
  String aiUsage(int prompt, int completion) {
    return 'Tokens: $prompt + $completion';
  }

  @override
  String get dictionaryAskAi => 'Ask AI';

  @override
  String get aiRetry => 'Retry';

  @override
  String get aiModelRequired => 'Model is required';

  @override
  String get aiProfileSaved => 'Profile saved';

  @override
  String aiDeleteConfirm(String name) {
    return 'Delete $name?';
  }

  @override
  String get aiProfileName => 'Profile name';

  @override
  String get aiTemperature => 'Temperature';

  @override
  String get aiThinkingEffort => 'Thinking effort';

  @override
  String get aiThinkingEffortHint =>
      'Default uses the provider setting. OpenCode Go DeepSeek supports low, high and max; unsupported levels may be rejected by the server.';

  @override
  String get aiThinkingDefault => 'Default (provider)';

  @override
  String get aiThinkingNone => 'Off / none';

  @override
  String get aiThinkingLow => 'Low';

  @override
  String get aiThinkingMedium => 'Medium';

  @override
  String get aiThinkingHigh => 'High';

  @override
  String get aiThinkingMax => 'Max';

  @override
  String get aiMaxTokens => 'Max tokens';

  @override
  String get aiMaxTokensHint =>
      'Default: 4096. Increase it if responses get cut off.';

  @override
  String get aiRequestTimeout => 'Request timeout (seconds)';

  @override
  String get aiRequestTimeoutHint =>
      'Blank: 120 s local, 30 s remote. Raise it for slow models.';

  @override
  String get aiLocalHint => 'Ollama and LM Studio run locally.';

  @override
  String get aiSelectModel => 'Select model';

  @override
  String get aiModels => 'Models';

  @override
  String get aiNoModels => 'No models returned.';

  @override
  String get aiThinking => 'AI is thinking…';

  @override
  String get aiHistory => 'History';

  @override
  String get libraryAddShow => 'Add show';

  @override
  String get libraryImportFolder => 'Import folder';

  @override
  String get librarySearch => 'Search library';

  @override
  String get librarySort => 'Sort';

  @override
  String get libraryFilter => 'Filter';

  @override
  String get libraryAll => 'All';

  @override
  String get libraryWatching => 'Watching';

  @override
  String get libraryFinished => 'Finished';

  @override
  String get libraryNotStarted => 'Not started';

  @override
  String get libraryContinue => 'Continue watching';

  @override
  String get libraryEpisodes => 'Episodes';

  @override
  String libraryWatched(int count) {
    return '$count watched';
  }

  @override
  String get libraryNoShows => 'Your library is empty';

  @override
  String get libraryNoShowsBody =>
      'Add a show from AniList or import a folder of episodes.';

  @override
  String get libraryNoEpisodes => 'No episodes yet';

  @override
  String get libraryAddEpisode => 'Add episode';

  @override
  String get libraryEditShow => 'Edit show';

  @override
  String get libraryDeleteShow => 'Delete show';

  @override
  String libraryDeleteShowConfirm(String name) {
    return 'Delete $name and all of its episodes?';
  }

  @override
  String get libraryPlay => 'Play';

  @override
  String get libraryMissing => 'Missing video';

  @override
  String get libraryRelink => 'Locate…';

  @override
  String get libraryRemoveEpisode => 'Remove episode';

  @override
  String get libraryResetProgress => 'Reset progress';

  @override
  String get libraryEpisodeNumber => 'Episode number';

  @override
  String get libraryEpisodeTitle => 'Episode title';

  @override
  String get libraryAdd => 'Add';

  @override
  String get libraryManual => 'Manual';

  @override
  String get librarySearchAniList => 'AniList search';

  @override
  String get librarySearchHint => 'Search AniList…';

  @override
  String get libraryNoResults => 'No results';

  @override
  String get libraryImportFolderTitle => 'Import folder';

  @override
  String get libraryImportPreview => 'Import preview';

  @override
  String get libraryImportShows => 'Shows';

  @override
  String get libraryImportEpisodes => 'Episodes';

  @override
  String get libraryImportSubtitles => 'Subtitles';

  @override
  String get libraryImportSkipped => 'Skipped';

  @override
  String get libraryImportDone => 'Import finished';

  @override
  String get libraryImport => 'Import';

  @override
  String get libraryScanning => 'Scanning…';

  @override
  String get librarySelectFolder => 'Select folder';

  @override
  String get libraryDescription => 'Description';

  @override
  String get libraryGenres => 'Genres';

  @override
  String get libraryYear => 'Year';

  @override
  String get librarySource => 'Source';

  @override
  String get libraryOpenPlayer => 'Open in player';

  @override
  String get libraryEditTitle => 'Title';

  @override
  String get libraryEditNative => 'Native title';

  @override
  String get libraryEditRomaji => 'Romaji title';

  @override
  String get libraryEditYear => 'Year';

  @override
  String get libraryEditEpisodes => 'Total episodes';

  @override
  String get libraryEditCoverUrl => 'Cover image URL';

  @override
  String get libraryEditCoverHint => 'Direct link to a JPG, PNG or WebP image';

  @override
  String get libraryCoverFetchFailed => 'Could not download the cover image';

  @override
  String get libraryCoverLabel => 'Cover image';

  @override
  String get libraryCoverHint => 'Optional. Choose a JPG, PNG or WebP image.';

  @override
  String get libraryChooseCover => 'Choose image';

  @override
  String get libraryClearCover => 'Clear cover';

  @override
  String get libraryCoverPreview => 'Cover preview';

  @override
  String get libraryCoverUnsupported =>
      'Unsupported image format. Choose a JPG, PNG or WebP file.';

  @override
  String get libraryCoverInvalid =>
      'This image could not be read. Choose a different file.';

  @override
  String get libraryCoverSaveFailed => 'Could not save the cover image.';

  @override
  String get libraryContinueEmpty =>
      'Start watching to see continue watching here.';

  @override
  String get librarySubtitles => 'Subs';

  @override
  String get libraryNoSubs => 'No subs';

  @override
  String get libraryDuration => 'Duration';

  @override
  String get homeContinue => 'Continue watching';

  @override
  String get homeLibrary => 'Library';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsPlayer => 'Player';

  @override
  String get settingsSubtitles => 'Subtitles';

  @override
  String get settingsPlayback => 'Playback';

  @override
  String get settingsSrs => 'SRS';

  @override
  String get settingsDictionary => 'Dictionary';

  @override
  String get settingsAi => 'AI';

  @override
  String get settingsLibrary => 'Library';

  @override
  String get settingsData => 'Data';

  @override
  String get settingsShortcuts => 'Shortcuts';

  @override
  String get settingsAbout => 'About';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get settingsThemeDark => 'Crocodile dark';

  @override
  String get settingsShowFurigana => 'Show furigana';

  @override
  String get settingsAutoplayAudio => 'Autoplay audio';

  @override
  String get settingsAutoPauseOnLookup => 'Pause on dictionary lookup';

  @override
  String get settingsAutoPauseOnLookupDesc =>
      'Pause when a lookup opens while the video is playing. Playback does not resume automatically.';

  @override
  String get settingsSubtitleSize => 'Subtitle size';

  @override
  String get settingsSubtitleFont => 'Subtitle font';

  @override
  String get settingsFontBundled => 'Bundled Noto Sans JP';

  @override
  String get settingsImportFont => 'Import font…';

  @override
  String get settingsFontImported => 'Font imported';

  @override
  String get settingsDayCutover => 'Day cutover hour';

  @override
  String get settingsOpenDictionary => 'Manage dictionaries';

  @override
  String get settingsOpenAi => 'Manage AI profiles';

  @override
  String get settingsIncludePrevious => 'Include previous lines in AI context';

  @override
  String get settingsClearAiCache => 'Clear AI cache';

  @override
  String get settingsClearAiHistory => 'Clear AI history';

  @override
  String get settingsOpenLibrary => 'Open library';

  @override
  String get settingsMediaUsage => 'Media usage';

  @override
  String get settingsCollectGarbage => 'Collect media garbage';

  @override
  String get settingsVerifyMedia => 'Verify media';

  @override
  String get settingsVacuum => 'Vacuum database';

  @override
  String get settingsBackup => 'Create backup';

  @override
  String get settingsRestore => 'Restore backup…';

  @override
  String get settingsResetData => 'Reset user data';

  @override
  String get settingsBackupDone => 'Backup created';

  @override
  String get settingsRestoreStaged =>
      'Backup staged — restart Andillo to apply';

  @override
  String get settingsRestoreFailed => 'Restore failed';

  @override
  String get settingsResetConfirm =>
      'Delete library, notes, cards, media, reviews and AI data? This cannot be undone.';

  @override
  String get settingsResetDone => 'User data deleted';

  @override
  String settingsGarbageDone(int count) {
    return 'Removed $count orphan media files';
  }

  @override
  String get settingsVerifyDone => 'All media files are present';

  @override
  String settingsVerifyMissing(int count) {
    return '$count media files are missing';
  }

  @override
  String get settingsShortcutReveal => 'Show answer';

  @override
  String get settingsShortcutAgain => 'Again';

  @override
  String get settingsShortcutHard => 'Hard';

  @override
  String get settingsShortcutGood => 'Good';

  @override
  String get settingsShortcutEasy => 'Easy';

  @override
  String get settingsShortcutUndo => 'Undo';

  @override
  String get settingsShortcutChange => 'Change';

  @override
  String settingsShortcutConflict(String name) {
    return 'Shortcut already used by $name';
  }

  @override
  String get settingsShortcutReset => 'Reset shortcuts';

  @override
  String get settingsDiagnostics => 'Diagnostics';

  @override
  String get settingsCopyDiagnostics => 'Copy diagnostics';

  @override
  String get settingsOpenDataFolder => 'Open data folder';

  @override
  String get settingsAboutVersion => 'Version';

  @override
  String get settingsAboutSchema => 'Database schema';

  @override
  String get settingsAboutDatabase => 'Database size';

  @override
  String get settingsAboutFfmpeg => 'ffmpeg';

  @override
  String get settingsAboutMedia => 'Media files';

  @override
  String get settingsPrivacy => 'Settings are stored locally.';

  @override
  String get libraryChooseFile => 'Choose file…';

  @override
  String get navHome => 'Home';

  @override
  String get playerPausedLookupHint =>
      'Paused — hold Shift and hover a word to open the dictionary';

  @override
  String get libraryThumbnail => 'Thumbnail';

  @override
  String get libraryGenerateThumbnail => 'Generate thumbnail';

  @override
  String get libraryGenerateThumbnails => 'Generate all thumbnails';

  @override
  String get playerSubtitlesEmbedded => 'Embedded subtitles';

  @override
  String playerSubtitlesFailed(String error) {
    return 'Could not load embedded subtitles: $error';
  }

  @override
  String get commonMoreActions => 'More actions';

  @override
  String get aiMascotIdle => 'I\'m here — pick an action or ask a question.';

  @override
  String get aiMascotThinking => 'Thinking…';

  @override
  String get aiMascotAnswer => 'Here\'s what I found.';

  @override
  String get aiMascotQuizCorrect => 'Nice! That\'s correct.';

  @override
  String get aiMascotQuizIncorrect => 'Not quite — let\'s see why.';

  @override
  String get aiMascotError =>
      'Something went wrong. Try again or check the settings.';

  @override
  String get settingsAccessibility => 'Accessibility';

  @override
  String get settingsMascot => 'Mascot in the AI panel';

  @override
  String get settingsMascotDesc =>
      'Show the crocodile and hint bubbles in the AI tutor.';

  @override
  String get settingsReducedMotion => 'Reduce motion';

  @override
  String get settingsReducedMotionDesc =>
      'Stop banner rotation and non-essential animations.';

  @override
  String get settingsHighContrast => 'High contrast';

  @override
  String get settingsHighContrastDesc =>
      'Brighten text and borders over banner artwork.';

  @override
  String settingsTextScale(String value) {
    return 'Text scale: $value×';
  }

  @override
  String get syncTitle => 'Cloud sync';

  @override
  String get syncDescription =>
      'Sync a whole-database snapshot through a folder managed by your cloud provider.';

  @override
  String get syncFolder => 'Sync folder';

  @override
  String get syncChooseFolder => 'Choose folder';

  @override
  String get syncNoFolder => 'No sync folder configured.';

  @override
  String get syncUpload => 'Upload snapshot';

  @override
  String get syncRestore => 'Restore from cloud';

  @override
  String get syncNoRemote => 'No cloud snapshot found.';

  @override
  String get syncLastUpload => 'Last upload';

  @override
  String get syncLocalModified => 'Local database modified';

  @override
  String get syncRemoteModified => 'Cloud snapshot modified';

  @override
  String get syncUploadDone => 'Snapshot uploaded';

  @override
  String get syncRestoreStaged =>
      'Cloud snapshot staged — restart Andillo to apply';

  @override
  String get syncRestoreConfirm =>
      'Replace the local database and media with the cloud snapshot on the next start?';

  @override
  String get syncLocalNewer => 'Local data is newer than the cloud snapshot.';

  @override
  String get syncRemoteNewer => 'The cloud snapshot is newer than local data.';

  @override
  String get syncWarning =>
      'Snapshot sync replaces the whole database. Close Andillo on other devices before uploading.';

  @override
  String get syncBackendFolder => 'Cloud folder';

  @override
  String get syncBackendWebDav => 'WebDAV';

  @override
  String get syncDescriptionWebDav =>
      'Upload a whole-database snapshot to a WebDAV server such as Nextcloud or ownCloud. The password is kept in the system keychain, never in the database.';

  @override
  String get syncWebDavServerUrl => 'Server URL';

  @override
  String get syncWebDavServerUrlHint =>
      'For example https://cloud.example.com/remote.php/dav/files/me';

  @override
  String get syncWebDavRemotePath => 'Remote folder';

  @override
  String get syncWebDavRemotePathHint =>
      'Folder inside the WebDAV account, for example Andillo';

  @override
  String get syncWebDavUsername => 'Username';

  @override
  String get syncWebDavPassword => 'Password';

  @override
  String get syncWebDavPasswordStored =>
      'A password is stored in the system keychain.';

  @override
  String get syncWebDavPasswordMissing => 'No password stored yet.';

  @override
  String get syncWebDavSave => 'Save WebDAV settings';

  @override
  String get syncWebDavSaved => 'WebDAV settings saved';

  @override
  String get syncWebDavClearPassword => 'Clear password';

  @override
  String get syncWebDavPasswordCleared => 'Stored WebDAV password removed';

  @override
  String get syncWebDavTest => 'Test connection';

  @override
  String get syncWebDavTestOk =>
      'Connection works and the remote folder exists.';

  @override
  String get syncWebDavTestPathMissing =>
      'Signed in, but the remote folder does not exist. Create it in your cloud app or adjust the path.';

  @override
  String get syncWebDavTestFailed => 'Connection failed';

  @override
  String get syncWebDavHttpWarning =>
      'Plain HTTP is only allowed for localhost. Use HTTPS for remote servers.';

  @override
  String get syncWebDavRemoteSize => 'Cloud snapshot size';

  @override
  String get mobileExportTitle => 'Mobile export';

  @override
  String get mobileExportDescription =>
      'Export a deck as a single HTML file for read-only browsing on a phone.';

  @override
  String get mobileExportChooseDeck => 'Deck';

  @override
  String get mobileExportButton => 'Export HTML';

  @override
  String get mobileExportDone => 'Mobile card browser exported';

  @override
  String get mobileExportWarning =>
      'This export is read-only and works offline. It is not the native mobile app yet.';

  @override
  String get mobileBrowseOnPhone => 'Browse on phone';

  @override
  String get settingsPhone => 'Phone access';

  @override
  String get mobileServerTitle => 'Phone access';

  @override
  String get mobileServerDescription =>
      'Browse this deck from your phone\'s browser over the local network. The phone can only read cards.';

  @override
  String get mobileServerChooseDeck => 'Deck';

  @override
  String get mobileServerPort => 'Port';

  @override
  String get mobileServerInvalidPort => 'Enter a port between 1 and 65535.';

  @override
  String get mobileServerStart => 'Start phone server';

  @override
  String get mobileServerStop => 'Stop server';

  @override
  String get mobileServerStarting => 'Starting server…';

  @override
  String mobileServerRunning(int port) {
    return 'Server running on port $port';
  }

  @override
  String get mobileServerStopped => 'Server stopped';

  @override
  String get mobileServerLanUrl => 'LAN address';

  @override
  String get mobileServerTokenUrl => 'Phone link (includes access token)';

  @override
  String get mobileServerLocalUrl => 'This computer';

  @override
  String get mobileServerCopy => 'Copy link';

  @override
  String get mobileServerCopied => 'Phone link copied';

  @override
  String get mobileServerNoDeck =>
      'Create or import a deck before starting phone access.';

  @override
  String get mobileServerOpenDecks => 'Open decks';

  @override
  String get mobileServerNoNetwork =>
      'No LAN address was detected. Connect to Wi-Fi or Ethernet, or use this computer\'s local address.';

  @override
  String get mobileServerReadOnly =>
      'Read-only: grading, editing, mining and settings stay on the desktop.';

  @override
  String get mobileServerPwaHint =>
      'On the phone, open the link and choose “Add to Home Screen”. Full offline caching needs HTTPS; over plain LAN HTTP the browser may add a simple shortcut instead.';

  @override
  String mobileServerError(String error) {
    return 'Could not start the phone server: $error';
  }

  @override
  String get mobileServerInterface => 'Network interface';

  @override
  String get mobileServerInterfaceHint =>
      'Pick the Wi-Fi or Ethernet address your phone can reach, or listen on all interfaces.';

  @override
  String get mobileServerInterfaceAny => 'All interfaces';

  @override
  String get mobileServerRecommended => 'Recommended';

  @override
  String get mobileServerDiagnostics => 'Server diagnostics';

  @override
  String mobileServerBindAddress(String address, int port) {
    return 'Listening on $address:$port';
  }

  @override
  String get mobileServerPhoneCheck => 'Phone check';

  @override
  String get mobileServerPhoneCheckHint =>
      'Open this address in the phone browser to confirm it reaches the computer:';

  @override
  String mobileServerRequestCount(int count) {
    return 'Requests received: $count';
  }

  @override
  String mobileServerLastRequest(String time, String ip) {
    return 'Last request: $time · $ip';
  }

  @override
  String get mobileServerNoRequests =>
      'No request from the phone yet. If the link does not open, check the troubleshooting list.';

  @override
  String get mobileServerRefreshDiagnostics => 'Refresh diagnostics';

  @override
  String get mobileServerFirewallTitle => 'Firewall';

  @override
  String mobileServerFirewallWarning(int port) {
    return 'Firewall may be blocking port $port. The phone cannot connect until the port is allowed.';
  }

  @override
  String mobileServerFirewallUnreadable(int port) {
    return 'UFW is enabled. Andillo cannot read its rule list, so port $port may be blocked.';
  }

  @override
  String mobileServerFirewallAllowed(int port) {
    return 'UFW is enabled and port $port is already allowed.';
  }

  @override
  String get mobileServerFirewallZeroRequests =>
      'Requests from the phone are still at 0. Make sure the phone uses the interface it can reach.';

  @override
  String get mobileServerAllowPort => 'Allow port in firewall';

  @override
  String mobileServerAllowingPort(int port) {
    return 'Allowing port $port…';
  }

  @override
  String mobileServerPortAllowed(int port) {
    return 'Port $port allowed';
  }

  @override
  String get mobileServerFirewallUnsupported =>
      'The firewall helper is only available on Linux.';

  @override
  String get mobileServerFirewallUfwMissing =>
      'UFW was not found on this computer.';

  @override
  String get mobileServerFirewallPkexecMissing =>
      'pkexec was not found. Run the command below in a terminal instead.';

  @override
  String get mobileServerFirewallCancelled =>
      'The firewall change was cancelled. If no password prompt appeared, Cinnamon may not have a polkit agent running — try the password dialog or terminal button below.';

  @override
  String get mobileServerFirewallNoAgent =>
      'No polkit authentication agent was found. Cinnamon may not be running one; use the password dialog or terminal button below.';

  @override
  String get mobileServerFirewallPolkitHint =>
      'If no password prompt appears, Cinnamon may not have a polkit agent running. Try the password dialog or terminal button below.';

  @override
  String get mobileServerFirewallAskpassMissing =>
      'zenity or kdialog was not found. Run the command below manually.';

  @override
  String get mobileServerUsePasswordDialog => 'Use password dialog';

  @override
  String get mobileServerUsingPasswordDialog => 'Waiting for password…';

  @override
  String get mobileServerPasswordDialogHint =>
      'Opens a graphical sudo password prompt (zenity or kdialog).';

  @override
  String get mobileServerFirewallPasswordCancelled =>
      'The password dialog was cancelled. The firewall was not changed.';

  @override
  String get mobileServerOpenTerminal => 'Open terminal to allow port';

  @override
  String get mobileServerOpeningTerminal => 'Opening terminal…';

  @override
  String get mobileServerTerminalOpened =>
      'Terminal opened. Enter your password there to allow the port.';

  @override
  String get mobileServerTerminalError =>
      'Could not open a terminal. Run the command below manually.';

  @override
  String mobileServerFirewallError(int port, String error) {
    return 'Could not allow port $port: $error';
  }

  @override
  String get mobileServerManualCommand => 'Or run this command in a terminal:';

  @override
  String get mobileServerCopyCommand => 'Copy command';

  @override
  String get mobileServerCommandCopied => 'Command copied';

  @override
  String get mobileServerSharedSubnetHint =>
      'Two interfaces share the same subnet. The phone must be on that LAN; use only the address the phone can actually reach.';

  @override
  String get mobileServerTroubleshooting => 'Phone cannot open the link?';

  @override
  String get mobileServerTipSameNetwork =>
      'Use the 192.168.x or 10.x link — never 127.0.0.1 or a 172.x Docker address.';

  @override
  String get mobileServerTipSameWifi =>
      'Phone and computer must be on the same Wi-Fi/VLAN; guest networks are often isolated.';

  @override
  String mobileServerTipFirewall(int port) {
    return 'Allow TCP port $port in the computer firewall.';
  }

  @override
  String get mobileServerTipVpn =>
      'Turn off VPN or AP isolation, then try the link again.';

  @override
  String get onboardingTitle => 'Set up Andillo';

  @override
  String get onboardingSkipSetup => 'Skip setup';

  @override
  String get onboardingBack => 'Back';

  @override
  String get onboardingNext => 'Continue';

  @override
  String get onboardingSkipStep => 'Skip this step';

  @override
  String get onboardingFinish => 'Start learning';

  @override
  String onboardingStepOf(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get onboardingOptional => 'Optional';

  @override
  String get onboardingLoading => 'Loading…';

  @override
  String get onboardingWelcomeTitle => 'Welcome to Andillo';

  @override
  String get onboardingWelcomeBody =>
      'Andillo turns anime you already watch into a steady Japanese study habit. This short setup gets the essentials ready; you can skip anything and come back later from Settings.';

  @override
  String get onboardingLoopTitle => 'The core loop';

  @override
  String get onboardingLoopWatch => 'Watch';

  @override
  String get onboardingLoopHover => 'Hover a word';

  @override
  String get onboardingLoopMine => 'Mine a card';

  @override
  String get onboardingLoopReview => 'Review daily';

  @override
  String get onboardingLanguageTitle => 'Choose your language';

  @override
  String get onboardingLanguageBody =>
      'The interface and AI explanations use this language. Japanese text, readings and dictionary headwords stay in Japanese.';

  @override
  String get onboardingDictionaryTitle => 'Add a dictionary';

  @override
  String get onboardingDictionaryBody =>
      'Import a Yomitan dictionary ZIP so hovering subtitles can show definitions. You can import more dictionaries later.';

  @override
  String get onboardingDictionaryImport => 'Import Yomitan ZIP';

  @override
  String get onboardingOpenDictionary => 'Open dictionary';

  @override
  String onboardingDictionarySources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dictionaries ready',
      one: '1 dictionary ready',
      zero: 'No dictionaries imported yet',
    );
    return '$_temp0';
  }

  @override
  String get onboardingLibraryTitle => 'Bring your media';

  @override
  String get onboardingLibraryBody =>
      'Import a folder of episodes with Japanese subtitles, or add a show from AniList. You can also do this later from the Library.';

  @override
  String get onboardingLibraryImportFolder => 'Import folder';

  @override
  String get onboardingLibraryAddShow => 'Add show';

  @override
  String onboardingLibraryShows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count shows in your library',
      one: '1 show in your library',
      zero: 'No shows in your library yet',
    );
    return '$_temp0';
  }

  @override
  String get onboardingAiTitle => 'Optional AI tutor';

  @override
  String get onboardingAiBody =>
      'Connect an OpenAI-compatible provider for explanations, quizzes and note-aware study help. AI is optional, text-only and can be configured later.';

  @override
  String get onboardingAiNotConfigured =>
      'No AI profile yet. You can skip this step.';

  @override
  String onboardingAiConfigured(String name) {
    return 'Active profile: $name';
  }

  @override
  String get onboardingAiConfigure => 'Configure AI';

  @override
  String get onboardingReadyTitle => 'You\'re ready';

  @override
  String get onboardingReadyBody =>
      'Here is the daily loop: watch an episode, hover words you do not know, mine the sentence into a card, then review it with FSRS.';

  @override
  String get onboardingReadyData => 'Where your data lives';

  @override
  String get onboardingDataFolder => 'Data folder';

  @override
  String get onboardingBackupsFolder => 'Backups';

  @override
  String get onboardingSettingsHint => 'Language, player, SRS, AI and backups';

  @override
  String get onboardingReadyDataHint =>
      'Everything stays on this device. Create a backup from Settings → Data whenever you want.';

  @override
  String get settingsSetupGuide => 'Setup guide';

  @override
  String get homeSetupHint =>
      'New here? Run the setup guide to add a dictionary and your first show.';

  @override
  String get homeSetupAction => 'Start setup';

  @override
  String get librarySetupAction => 'Open setup guide';

  @override
  String get studyPlanTitle => 'Today\'s study plan';

  @override
  String studyPlanProgress(int reviewed, int goal) {
    return '$reviewed / $goal today';
  }

  @override
  String studyPlanRemaining(int newCount, int dueCount) {
    return '$newCount new · $dueCount due';
  }

  @override
  String get studyPlanDone => 'Daily goal reached';

  @override
  String get studyPlanStart => 'Start review';

  @override
  String get settingsDailyGoal => 'Daily goal';

  @override
  String get settingsDailyGoalNone => 'No goal';

  @override
  String get settingsDailyGoalCustom => 'Custom goal';

  @override
  String get settingsDailyGoalExplanation =>
      'Counts new cards and due reviews answered today. Deck new/review limits still apply; the smaller limit wins.';

  @override
  String get settingsEnforceDailyGoal => 'Stop at daily goal';

  @override
  String get settingsEnforceDailyGoalBody =>
      'When enabled, a session never contains more cards than the remaining goal.';

  @override
  String get decksStateAll => 'State: all';

  @override
  String get decksStateNew => 'New';

  @override
  String get decksStateLearning => 'Learning';

  @override
  String get decksStateReview => 'Review';

  @override
  String get decksMediaAll => 'Media: all';

  @override
  String get decksMediaWith => 'With media';

  @override
  String get decksMediaWithout => 'Without media';

  @override
  String get decksDueAll => 'Due: any';

  @override
  String get decksDueToday => 'Due today';

  @override
  String decksLeechWarning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count leeches need attention',
      one: '1 leech needs attention',
    );
    return '$_temp0';
  }

  @override
  String get decksLeechBadge => 'Leech';

  @override
  String get decksLeechSelect => 'Select';

  @override
  String decksBulkSelected(int count) {
    return '$count selected';
  }

  @override
  String get decksBulkTags => 'Tags';

  @override
  String get decksBulkMove => 'Move to deck…';

  @override
  String get decksMoveTitle => 'Move to deck';

  @override
  String get decksMoveAction => 'Move to deck';

  @override
  String get decksMoveCurrent => 'Current deck';

  @override
  String decksMoved(int count, String deck) {
    return 'Moved $count notes to $deck';
  }

  @override
  String get decksMoveUndone => 'Move undone';

  @override
  String get decksBulkSuspend => 'Suspend';

  @override
  String get decksBulkReset => 'Reset';

  @override
  String get decksBulkDelete => 'Delete';

  @override
  String decksBulkDeleteConfirm(int count) {
    return 'Delete $count notes and their cards?';
  }

  @override
  String decksBulkDone(int count) {
    return 'Updated $count notes';
  }

  @override
  String get decksTagsLabel => 'Tags';

  @override
  String get decksTagsHint =>
      'Comma-separated tags, e.g. source::frieren, jlpt::n4';

  @override
  String get decksDuplicates => 'Duplicates';

  @override
  String get decksDuplicatesTitle => 'Possible duplicates';

  @override
  String get decksDuplicatesNone => 'No exact duplicate notes found.';

  @override
  String decksDuplicateCopies(int count) {
    return '$count copies';
  }

  @override
  String get decksMerge => 'Merge';

  @override
  String decksMergeConfirm(int count, String expression) {
    return 'Merge $count duplicates into \"$expression\"?';
  }

  @override
  String get decksMergeDone => 'Merged duplicate note.';

  @override
  String get decksNoNotesBody =>
      'Mine a card from the player or open the setup guide.';

  @override
  String get srsLeechThreshold => 'Leech threshold (lapses)';

  @override
  String cardLeechWarning(int count) {
    return 'This card lapsed $count times. Suspend it, reset it, or rewrite the note.';
  }

  @override
  String get cardUnsuspend => 'Unsuspend';

  @override
  String get aiCostPreset => 'Cost preset';

  @override
  String get aiCustomInstruction => 'Custom instruction';

  @override
  String get aiCustomInstructionHint =>
      'Applied to every request for this profile.';

  @override
  String get aiPromptCost => 'Prompt cost / 1k';

  @override
  String get aiCompletionCost => 'Completion cost / 1k';

  @override
  String get aiPricingHint =>
      'Optional. Enter provider prices to estimate request cost.';

  @override
  String get aiPromptPreset => 'Preset';

  @override
  String get aiPromptPresetNone => 'No preset';

  @override
  String get aiPromptPresets => 'Prompt presets';

  @override
  String get aiPromptPresetAdd => 'Add preset';

  @override
  String get aiPromptPresetName => 'Name';

  @override
  String get aiPromptPresetInstruction => 'Instruction';

  @override
  String aiRelatedNotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count related local notes used',
      one: '1 related local note used',
      zero: 'No local notes used',
    );
    return '$_temp0';
  }

  @override
  String get aiDraftAction => 'Draft card';

  @override
  String get aiDraftTitle => 'Card draft';

  @override
  String get aiDraftReview => 'Review card draft';

  @override
  String get aiDraftHint =>
      'Edit anything before saving. The card will become a normal note.';

  @override
  String get aiDraftDeck => 'Deck';

  @override
  String get aiDraftExpression => 'Expression';

  @override
  String get aiDraftReading => 'Reading';

  @override
  String get aiDraftSentence => 'Sentence';

  @override
  String get aiDraftTranslation => 'Translation';

  @override
  String get aiDraftDefinitions => 'Definitions (one per line)';

  @override
  String get aiDraftNotes => 'Notes';

  @override
  String get aiDraftSave => 'Save card';

  @override
  String get aiDraftSaved => 'Card saved.';

  @override
  String get aiDraftOpen => 'Review and edit';

  @override
  String get aiDraftConfirmHint => 'Nothing is saved until you confirm.';

  @override
  String get ankiImport => 'Import Anki';

  @override
  String get ankiExport => 'Export Anki';

  @override
  String get ankiImportTitle => 'Import .apkg';

  @override
  String get ankiImportSelect => 'Choose an Anki package';

  @override
  String get ankiImportPreviewTitle => 'Import preview';

  @override
  String ankiImportSummary(int notes, int cards, int media) {
    return '$notes notes · $cards cards · $media media references';
  }

  @override
  String ankiImportNew(int count) {
    return '$count new notes';
  }

  @override
  String ankiImportDuplicates(int count) {
    return '$count notes already exist';
  }

  @override
  String get ankiImportDuplicatePolicy => 'Existing notes';

  @override
  String get ankiImportPolicySkip => 'Skip';

  @override
  String get ankiImportPolicyUpdate => 'Update content (keeps scheduling)';

  @override
  String get ankiImportScheduling => 'Import scheduling state (best effort)';

  @override
  String get ankiImportDecksLabel => 'Decks';

  @override
  String get ankiImportTagsLabel => 'Tags';

  @override
  String get ankiImportWarnings => 'Warnings';

  @override
  String get ankiImportUnsupported => 'Unsupported notes';

  @override
  String get ankiImportConfirm => 'Import';

  @override
  String ankiImportDone(int imported, int updated, int skipped) {
    return 'Imported $imported, updated $updated, skipped $skipped.';
  }

  @override
  String ankiImportFailed(String error) {
    return 'Import failed: $error';
  }

  @override
  String get ankiExportTitle => 'Export .apkg';

  @override
  String get ankiExportDeckLabel => 'Deck / subtree';

  @override
  String get ankiExportChooseDestination => 'Save Anki package';

  @override
  String ankiExportDone(int notes, int cards, int media) {
    return 'Exported $notes notes ($cards cards), $media media files.';
  }

  @override
  String ankiExportFailed(String error) {
    return 'Export failed: $error';
  }

  @override
  String get ankiExportNoDeck => 'Select a deck to export';

  @override
  String get ankiImportMediaNote =>
      'Media from imported notes is copied into the Andillo media store. Audio/image roles are assigned automatically.';

  @override
  String get ankiExportLimitation =>
      'Each Andillo card is exported as an Anki note with a model for its card type. Scheduling and review history are included when enabled.';

  @override
  String get settingsCheckIntegrity => 'Check database integrity';

  @override
  String get settingsIntegrityPassed => 'Database integrity check passed';

  @override
  String settingsIntegrityFailed(String error) {
    return 'Database problem: $error';
  }

  @override
  String get settingsExportDiagnostics => 'Export diagnostic bundle';

  @override
  String settingsDiagnosticsExported(String path) {
    return 'Diagnostic bundle saved: $path';
  }

  @override
  String settingsDiagnosticsFailed(String error) {
    return 'Could not export diagnostics: $error';
  }

  @override
  String get settingsCheckUpdates => 'Check for updates';

  @override
  String settingsUpToDate(String version) {
    return 'Andillo $version is up to date';
  }

  @override
  String settingsUpdateAvailable(String version) {
    return 'Andillo $version is available';
  }

  @override
  String settingsUpdateFailed(String error) {
    return 'Update check failed: $error';
  }

  @override
  String get settingsOpenRelease => 'Open release page';

  @override
  String settingsUpdateCurrent(String version) {
    return 'Current version: $version';
  }

  @override
  String get libraryGenerateSubtitles => 'Generate subtitles (ASR)';

  @override
  String get asrNotInstalledTitle => 'Speech recognition is not ready';

  @override
  String asrNotInstalledBody(String reason) {
    return '$reason';
  }

  @override
  String get asrOpenSettings => 'Open subtitle settings';

  @override
  String get asrConfirmTitle => 'Generate subtitles';

  @override
  String get asrConfirmBody =>
      'Andillo will extract audio and run the configured local Whisper model. This can take several minutes and uses CPU/GPU resources. The source video is never modified.';

  @override
  String get asrGenerate => 'Generate';

  @override
  String get asrGenerating => 'Generating subtitles…';

  @override
  String get asrCancelled => 'Subtitle generation cancelled';

  @override
  String asrFailed(String error) {
    return 'Subtitle generation failed: $error';
  }

  @override
  String asrDone(int segments) {
    return 'Generated subtitles with $segments lines';
  }

  @override
  String get asrSettingsTitle => 'Local speech recognition';

  @override
  String get asrSettingsHint =>
      'Optional: generate Japanese subtitles for media without subtitles using a local whisper.cpp or OpenAI Whisper CLI.';

  @override
  String get asrWhisperExecutable => 'Whisper executable';

  @override
  String get asrWhisperModel => 'Whisper model file';

  @override
  String get asrChooseExecutable => 'Choose executable';

  @override
  String get asrChooseModel => 'Choose model';

  @override
  String get asrDetect => 'Check installation';

  @override
  String asrReady(String details) {
    return 'Ready: $details';
  }

  @override
  String asrMissing(String reason) {
    return 'Not ready: $reason';
  }

  @override
  String get playerGenerateWhisper => 'Generate subtitles with Whisper';

  @override
  String get playerGenerateWhisperHint =>
      'No subtitles were found for this video. You can generate them locally with Whisper.';

  @override
  String get playerAsrChecking => 'Checking Whisper installation…';

  @override
  String get playerAsrReplaceTitle => 'Generated subtitles already exist';

  @override
  String get playerAsrReplaceBody =>
      'Replace the existing generated subtitle track or keep it?';

  @override
  String get playerAsrReplace => 'Replace';

  @override
  String get playerAsrKeep => 'Keep existing';

  @override
  String get playerSubtitlesGenerated => 'Whisper subtitles';

  @override
  String get commonClose => 'Close';

  @override
  String get wordNotesTitle => 'Word notes';

  @override
  String wordNotesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notes',
      one: '1 note',
      zero: 'No notes',
    );
    return '$_temp0';
  }

  @override
  String get wordNotesAdd => 'Add note';

  @override
  String get wordNotesEdit => 'Edit note';

  @override
  String get wordNotesDelete => 'Delete note';

  @override
  String get wordNotesDeleteConfirm => 'Delete this word note?';

  @override
  String get wordNotesEmpty => 'No notes for this word yet.';

  @override
  String get wordNotesTitleField => 'Title (optional)';

  @override
  String get wordNotesBody => 'Note (Markdown)';

  @override
  String get wordNotesPreview => 'Preview';

  @override
  String get wordNotesWrite => 'Write';

  @override
  String get wordNotesSave => 'Save note';

  @override
  String get wordNotesSaved => 'Word note saved.';

  @override
  String get wordNotesDeleted => 'Word note deleted.';

  @override
  String get wordNotesBodyRequired => 'Note text is required.';

  @override
  String get wordNotesManual => 'Manual';

  @override
  String get wordNotesAi => 'AI';

  @override
  String get wordNotesShowMore => 'Show more';

  @override
  String get wordNotesShowLess => 'Show less';

  @override
  String get wordNotesLocalHint =>
      'Word notes are stored locally and included in backups.';

  @override
  String get wordNotesGenerateAi => 'Generate AI note';

  @override
  String get wordNotesGenerateAiTitle => 'Generate an AI note';

  @override
  String get wordNotesAiCategory => 'Category';

  @override
  String get wordNotesAiCustomPrompt => 'Custom prompt (optional)';

  @override
  String get wordNotesAiCustomPromptHint =>
      'For example: add a mnemonic or a pitch accent tip.';

  @override
  String get wordNotesAiGenerate => 'Generate';

  @override
  String get wordNotesAiInsert => 'Insert into note';

  @override
  String get wordNotesAiNoProfile =>
      'No AI profile is configured. Add one in AI settings to generate notes.';

  @override
  String get wordNotesAiOpenSettings => 'Open AI settings';

  @override
  String get wordNotesAiEmptyAnswer =>
      'The AI returned an empty answer. Try again or adjust the prompt.';

  @override
  String wordNotesAiFailed(String message) {
    return 'Could not generate the note: $message';
  }

  @override
  String get wordNotesMarkdownHint =>
      'Markdown: Ctrl+B bold · Ctrl+I italic · Ctrl+Shift+X strikethrough · Ctrl+K link · Ctrl+E code · Ctrl+Shift+1/2/3 heading · Ctrl+Shift+U bullet';

  @override
  String get wordNotesSaveFromAi => 'Save to word notes';

  @override
  String get wordNotesSaveAiTitle => 'Save AI answer';

  @override
  String get wordNotesNeedWord => 'Select a word before saving to word notes.';

  @override
  String get wordNotesDuplicateTitle => 'A note already exists';

  @override
  String get wordNotesDuplicateBody =>
      'An AI note for this word and action already exists. Replace it, append the new answer, or cancel.';

  @override
  String get wordNotesReplace => 'Replace';

  @override
  String get wordNotesAppend => 'Append';

  @override
  String get wordNotesAiSaved => 'Saved to word notes.';

  @override
  String get wordNotesAiAppended => 'Appended to word notes.';

  @override
  String get wordNotesAiReplaced => 'Word note replaced.';

  @override
  String wordNotesAiContext(String action) {
    return 'AI action: $action';
  }

  @override
  String get aiShiftRightClickHint =>
      'Shift + right-click a word to run the current AI action.';

  @override
  String get aiShiftRightClickDirectHint =>
      'Tip: Shift + right-click (RMB) on a subtitle word runs the currently selected AI action directly.';

  @override
  String get playerShortcutAiWord =>
      'Run current AI action for a word (Shift + right-click)';

  @override
  String get aiDraftMedia => 'Media';

  @override
  String get aiDraftMediaAudio => 'Audio clip';

  @override
  String get aiDraftMediaImage => 'Image';

  @override
  String get aiDraftMediaVideo => 'Video clip';

  @override
  String get aiDraftMediaUnavailable =>
      'Media generation needs an active playback source. This draft will be saved as text only.';

  @override
  String aiDraftMediaSummary(String items) {
    return 'Will generate: $items';
  }

  @override
  String get aiDraftMediaNone => 'Text only — no media will be generated.';

  @override
  String aiDraftSource(String source) {
    return 'Source: $source';
  }

  @override
  String get aiDraftMediaQueued => 'Card saved; media generation queued.';

  @override
  String get settingsBackgroundTitle => 'App background';

  @override
  String get settingsBackgroundDesc =>
      'Choose what is painted behind every screen and tune how strongly it shows through.';

  @override
  String get settingsBackgroundSource => 'Source';

  @override
  String get settingsBackgroundSourceMirror => 'Banner collage';

  @override
  String get settingsBackgroundSourceCustom => 'Local image';

  @override
  String get settingsBackgroundSourceUrl => 'Image URL';

  @override
  String get settingsBackgroundSourceLibrary => 'From library';

  @override
  String get settingsBackgroundChooseFile => 'Choose image…';

  @override
  String get settingsBackgroundUrlLabel => 'Image URL';

  @override
  String get settingsBackgroundDownload => 'Download';

  @override
  String get settingsBackgroundDownloading => 'Downloading…';

  @override
  String settingsBackgroundDownloadProgress(int percent) {
    return 'Downloading… $percent%';
  }

  @override
  String get settingsBackgroundDownloadDone => 'Background image saved.';

  @override
  String get settingsBackgroundLibraryShow => 'Show';

  @override
  String get settingsBackgroundLibraryEmpty => 'Your library is empty.';

  @override
  String get settingsBackgroundLibraryBanner => 'Using the show banner.';

  @override
  String get settingsBackgroundLibraryCover => 'Using the show cover.';

  @override
  String get settingsBackgroundLibraryAnilist => 'Using the AniList banner.';

  @override
  String get settingsBackgroundLibraryMissing =>
      'No image is available for this show.';

  @override
  String get settingsBackgroundNoImage => 'No image selected yet.';

  @override
  String get settingsBackgroundMissingImage =>
      'The selected image is missing. Showing the default gradient.';

  @override
  String get settingsBackgroundZoom => 'Zoom';

  @override
  String get settingsBackgroundHorizontal => 'Horizontal position';

  @override
  String get settingsBackgroundVertical => 'Vertical position';

  @override
  String get settingsBackgroundDim => 'Dimming';

  @override
  String get settingsBackgroundBlur => 'Blur';

  @override
  String get settingsBackgroundReset => 'Reset background';

  @override
  String get settingsBackgroundResetDone => 'Background settings reset.';

  @override
  String get settingsBackgroundUnsupported =>
      'Unsupported image format. Choose a JPG, PNG or WebP file.';

  @override
  String get settingsBackgroundUnreadable =>
      'This image could not be read. Choose a different file.';

  @override
  String get settingsBackgroundInvalidUrl => 'Enter a valid http(s) image URL.';

  @override
  String get settingsBackgroundDownloadFailed =>
      'Could not download this image.';

  @override
  String get settingsBackgroundTooLarge => 'This image is larger than 20 MB.';

  @override
  String get settingsBackgroundMissingFile =>
      'The selected file no longer exists.';

  @override
  String get settingsBackgroundPreview => 'Preview';

  @override
  String get settingsBackgroundMirror => 'Mirror effect';

  @override
  String get settingsBackgroundMirrorDesc =>
      'Flip alternating rows vertically, like the banner collage.';

  @override
  String get settingsBackgroundPlaylistTitle => 'Background playlist';

  @override
  String get settingsBackgroundPlaylistDesc =>
      'Rotate several saved backgrounds automatically while the app is open.';

  @override
  String get settingsBackgroundPlaylistAdd => 'Add current background';

  @override
  String get settingsBackgroundPlaylistEmpty =>
      'No backgrounds in the playlist yet.';

  @override
  String get settingsBackgroundPlaylistRemove => 'Remove from playlist';

  @override
  String get settingsBackgroundPlaylistDuplicate =>
      'This background is already in the playlist.';

  @override
  String get settingsBackgroundPlaylistAdded =>
      'Added to the background playlist.';

  @override
  String get settingsBackgroundPlaylistRemoved =>
      'Removed from the background playlist.';

  @override
  String get settingsBackgroundPlaylistUpdateFailed =>
      'Could not update the background playlist.';

  @override
  String get settingsBackgroundPlaylistNeedImage =>
      'Set a single background image first.';

  @override
  String get settingsBackgroundPlaylistSourceCustom => 'Local file';

  @override
  String get settingsBackgroundPlaylistSourceUrl => 'Image URL';

  @override
  String get settingsBackgroundPlaylistSourceLibrary => 'Library';

  @override
  String get settingsBackgroundPlaylistSourceAniList => 'AniList';

  @override
  String get settingsBackgroundPlaylistRotate => 'Rotate automatically';

  @override
  String get settingsBackgroundPlaylistRotateDesc =>
      'Changes the background at the interval below.';

  @override
  String get settingsBackgroundPlaylistNeedTwo =>
      'Add at least two available backgrounds to rotate.';

  @override
  String settingsBackgroundRotationEvery(String interval) {
    return 'Change every $interval';
  }

  @override
  String get settingsBackgroundAniListTitle => 'Search AniList banners';

  @override
  String get settingsBackgroundAniListDesc =>
      'Find an anime banner by title, then set it or add it to the playlist.';

  @override
  String get settingsBackgroundAniListQuery => 'Anime title';

  @override
  String get settingsBackgroundAniListSearch => 'Search';

  @override
  String get settingsBackgroundAniListEmpty => 'No banners found.';

  @override
  String get settingsBackgroundAniListFailed =>
      'AniList search failed. Check your connection and try again.';

  @override
  String get settingsBackgroundAniListNoBanner =>
      'This result has no banner image.';

  @override
  String get settingsBackgroundAniListSet => 'Set as background';

  @override
  String get settingsBackgroundAniListAdd => 'Add to playlist';

  @override
  String get settingsBackgroundAniListSetDone =>
      'AniList banner set as the background.';

  @override
  String get settingsBackgroundAniListAdded =>
      'AniList banner added to the playlist.';

  @override
  String get settingsBackgroundAniListDownloadFailed =>
      'Could not download the AniList banner.';

  @override
  String get libraryScript => 'Script';

  @override
  String get scriptTitle => 'Script';

  @override
  String get scriptNoSubtitlesTitle => 'No subtitles for this episode';

  @override
  String get scriptNoSubtitlesBody =>
      'Generate subtitles in the player, then come back here to read the script, mark words and mine cards.';

  @override
  String get scriptGenerateSubtitles => 'Generate subtitles in the player';

  @override
  String get scriptOpenPlayer => 'Open player';

  @override
  String get scriptAllLines => 'All lines';

  @override
  String get scriptUnknownOnly => 'Unknown words';

  @override
  String get scriptNotMined => 'Not mined';

  @override
  String get scriptAnalyzing => 'Analyzing words…';

  @override
  String get scriptEmptyFilter => 'No lines match this filter.';

  @override
  String get scriptAutoScroll => 'Auto-scroll';

  @override
  String get scriptMarkKnown => 'Mark words known';

  @override
  String get scriptMarkedKnown => 'Marked words as known';

  @override
  String get scriptMineWord => 'Mine word';

  @override
  String get scriptCopyLine => 'Copy line';

  @override
  String get scriptCopied => 'Line copied';

  @override
  String get scriptPreviousEpisode => 'Previous episode';

  @override
  String get scriptNextEpisode => 'Next episode';

  @override
  String get scriptTrack => 'Track';

  @override
  String get scriptVideoMissing => 'Video file not found';

  @override
  String get scriptAudioOnly => 'Audio only';

  @override
  String get scriptKeyboardHint =>
      'Space: play/pause · ↑/↓: previous/next line · Shift+hover: dictionary';

  @override
  String get scriptMined => 'Mined';

  @override
  String get youtubeImportTitle => 'Import from YouTube';

  @override
  String get youtubeSearchTitle => 'Search YouTube';

  @override
  String get youtubeBinaryPath => 'yt-dlp executable';

  @override
  String get youtubeBinaryHint => 'Auto-detect (PATH or ANDILLO_YTDLP)';

  @override
  String get youtubeChooseBinary => 'Choose…';

  @override
  String get youtubeSearchHint => 'Search Japanese videos…';

  @override
  String get youtubeSearchAction => 'Search';

  @override
  String get youtubeJapaneseOnly => 'Japanese only';

  @override
  String get youtubeSearching => 'Searching YouTube…';

  @override
  String get youtubeNoResults => 'No videos found.';

  @override
  String get youtubeNoJapaneseResults =>
      'No Japanese videos matched. Turn off “Japanese only” to see all results.';

  @override
  String get youtubePasteUrl => 'Paste a YouTube URL';

  @override
  String get youtubeUrlHint => 'https://www.youtube.com/watch?v=…';

  @override
  String get youtubeImportUrl => 'Import URL';

  @override
  String get youtubeImport => 'Import';

  @override
  String get youtubeImporting => 'Importing…';

  @override
  String get youtubeJapaneseBadge => 'Japanese';

  @override
  String get youtubeUnknownChannel => 'Unknown channel';

  @override
  String get youtubeNotInstalledTitle => 'yt-dlp not installed';

  @override
  String youtubeNotInstalledBody(String reason) {
    return '$reason\n\nInstall yt-dlp to search and download YouTube videos.';
  }

  @override
  String youtubeSearchFailed(String error) {
    return 'Search failed: $error';
  }

  @override
  String youtubeImportFailed(String error) {
    return 'Import failed: $error';
  }

  @override
  String get youtubeImportCancelled =>
      'Import cancelled. No partial file was added.';

  @override
  String get youtubeDownloading => 'Downloading…';

  @override
  String get youtubeProcessing => 'Processing download…';

  @override
  String get youtubeRegistering => 'Adding to library…';

  @override
  String youtubeDownloadPercent(String percent) {
    return 'Downloading… $percent%';
  }

  @override
  String get youtubeImportedTitle => 'Video imported';

  @override
  String get youtubeImportedBody => 'Added to your library.';

  @override
  String get youtubeCaptionsImported =>
      'Japanese captions from YouTube were imported.';

  @override
  String get youtubeCaptionsMissing =>
      'No Japanese captions were found. Generate them locally with Whisper.';

  @override
  String get youtubeGenerateSubtitles => 'Generate Japanese subtitles';

  @override
  String get youtubeNotNow => 'Not now';

  @override
  String get youtubeDone => 'Done';

  @override
  String get youtubeImportAnother => 'Import another';

  @override
  String get youtubeUrlLookup => 'Looking up URL…';

  @override
  String get youtubeInvalidUrlTitle => 'Invalid URL';

  @override
  String get youtubeSubtitlesReady => 'Japanese subtitles are ready.';

  @override
  String get navProgress => 'Progress';

  @override
  String get progressTitle => 'Your progress';

  @override
  String get progressTabAchievements => 'Achievements';

  @override
  String get progressTabWallet => 'Wallet';

  @override
  String get progressTabGallery => 'Mascot gallery';

  @override
  String get progressTabShop => 'Shop';

  @override
  String get progressCoinsLabel => 'Coins';

  @override
  String progressCoinsBalance(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count coins',
      one: '1 coin',
      zero: 'No coins',
    );
    return '$_temp0';
  }

  @override
  String progressUnlockedCount(int unlocked, int total) {
    return '$unlocked of $total unlocked';
  }

  @override
  String get progressEmptyAchievements =>
      'No achievements yet — finish your first review.';

  @override
  String get progressLocked => 'Locked';

  @override
  String get progressUnlocked => 'Unlocked';

  @override
  String progressAchievementProgress(int current, int target) {
    return '$current / $target';
  }

  @override
  String get progressUnlockToastTitle => 'Achievement unlocked';

  @override
  String progressUnlockToastBody(String title, int coins) {
    return '$title · +$coins coins';
  }

  @override
  String get progressWalletRecent => 'Recent coins';

  @override
  String get progressWalletEmpty =>
      'No coins yet. Reach your daily goal to earn some.';

  @override
  String get progressWalletReasonDailyGoal => 'Daily goal';

  @override
  String get progressWalletReasonReview => 'Reviews';

  @override
  String get progressWalletReasonAchievement => 'Achievement bonus';

  @override
  String get progressWalletReasonPurchase => 'Shop purchase';

  @override
  String get progressWalletReasonBonus => 'Bonus';

  @override
  String get progressGalleryEquipped => 'Equipped';

  @override
  String progressGalleryLockedCondition(int price) {
    return 'Unlock in the shop for $price coins';
  }

  @override
  String get progressShopBuy => 'Buy';

  @override
  String progressShopBuyFor(int price) {
    return 'Buy for $price coins';
  }

  @override
  String get progressShopOwned => 'Owned';

  @override
  String get progressShopEquip => 'Equip';

  @override
  String get progressShopEquipped => 'Equipped';

  @override
  String get progressShopConfirmTitle => 'Buy this item?';

  @override
  String progressShopConfirmBody(String title, int price) {
    return '$title for $price coins.';
  }

  @override
  String get progressShopConfirmBuy => 'Buy';

  @override
  String get progressShopCancel => 'Cancel';

  @override
  String get progressShopInsufficient => 'Not enough coins.';

  @override
  String get progressShopPurchased => 'Purchased and added to your collection.';

  @override
  String get progressShopAlreadyOwned => 'You already own this item.';

  @override
  String get progressShopNotFound => 'This item is no longer available.';

  @override
  String progressShopEquippedToast(String title) {
    return 'Equipped $title.';
  }

  @override
  String get progressShopFree => 'Free';

  @override
  String progressShopPrice(int price) {
    return '$price coins';
  }

  @override
  String get progressShopSupportNote =>
      'Coins are earned by studying. Cosmetics only — never pay-to-win.';

  @override
  String get progressKindMascot => 'Mascot';

  @override
  String get progressKindBackground => 'Background';

  @override
  String get progressKindFrame => 'Frame';

  @override
  String get progressCategoryStart => 'First steps';

  @override
  String get progressCategoryDiscipline => 'Discipline';

  @override
  String get progressCategoryReview => 'Reviews';

  @override
  String get progressCategoryMining => 'Mining';

  @override
  String get progressCategoryLexicon => 'Lexicon';

  @override
  String get progressCategoryImmersion => 'Immersion';

  @override
  String get progressCategoryComeback => 'Comeback';

  @override
  String get progressCategoryCollection => 'Collection';

  @override
  String get achievementFirstStepsTitle => 'First steps';

  @override
  String get achievementFirstStepsDesc =>
      'Create your first card and start your journey.';

  @override
  String get achievementDailyGoalOneTitle => 'Daily habit';

  @override
  String get achievementDailyGoalOneDesc =>
      'Reach your daily review goal once.';

  @override
  String get achievementDailyGoalSevenTitle => 'Daily discipline';

  @override
  String get achievementDailyGoalSevenDesc =>
      'Reach your daily review goal 7 times.';

  @override
  String get achievementDailyGoalThirtyTitle => 'Unbreakable routine';

  @override
  String get achievementDailyGoalThirtyDesc =>
      'Reach your daily review goal 30 times.';

  @override
  String get achievementStreakSevenTitle => 'Week-long streak';

  @override
  String get achievementStreakSevenDesc => 'Study for 7 days in a row.';

  @override
  String get achievementStreakThirtyTitle => 'Month-long streak';

  @override
  String get achievementStreakThirtyDesc => 'Study for 30 days in a row.';

  @override
  String get achievementReviewsHundredTitle => 'Hundred reviews';

  @override
  String get achievementReviewsHundredDesc => 'Answer 100 reviews.';

  @override
  String get achievementReviewsThousandTitle => 'Thousand reviews';

  @override
  String get achievementReviewsThousandDesc => 'Answer 1,000 reviews.';

  @override
  String get achievementReviewsFiveThousandTitle => 'Five thousand reviews';

  @override
  String get achievementReviewsFiveThousandDesc => 'Answer 5,000 reviews.';

  @override
  String get achievementMinerOneTitle => 'First mine';

  @override
  String get achievementMinerOneDesc => 'Create your first mined card.';

  @override
  String get achievementMinerHundredTitle => 'Miner';

  @override
  String get achievementMinerHundredDesc => 'Create 100 mined cards.';

  @override
  String get achievementMinerFiveHundredTitle => 'Deep miner';

  @override
  String get achievementMinerFiveHundredDesc => 'Create 500 mined cards.';

  @override
  String get achievementLexiconHundredTitle => 'Growing lexicon';

  @override
  String get achievementLexiconHundredDesc => 'Mark 100 words as known.';

  @override
  String get achievementLexiconFiveHundredTitle => 'Word collector';

  @override
  String get achievementLexiconFiveHundredDesc => 'Mark 500 words as known.';

  @override
  String get achievementImmersionOneTitle => 'First episode';

  @override
  String get achievementImmersionOneDesc =>
      'Finish watching your first episode.';

  @override
  String get achievementImmersionTenTitle => 'Ten episodes';

  @override
  String get achievementImmersionTenDesc => 'Finish watching 10 episodes.';

  @override
  String get achievementComebackTitle => 'Comeback';

  @override
  String get achievementComebackDesc => 'Return after a long break.';

  @override
  String get achievementCollectorThreeTitle => 'Crocodile friend';

  @override
  String get achievementCollectorThreeDesc => 'Unlock 3 mascot images.';

  @override
  String get achievementPerfectSessionTitle => 'Perfect session';

  @override
  String get achievementPerfectSessionDesc =>
      'Finish a review session with at least 90% retention.';

  @override
  String get shopItemDefaultMascotTitle => 'Croc mascot';

  @override
  String get shopItemDefaultMascotDesc => 'The classic Andillo mascot.';

  @override
  String get shopItemCrocBuddyTitle => 'Croc buddy';

  @override
  String get shopItemCrocBuddyDesc => 'A friendly little crocodile companion.';

  @override
  String get shopItemHappyStarTitle => 'Happy star';

  @override
  String get shopItemHappyStarDesc => 'Croc celebrating with sparkles.';

  @override
  String get shopItemLovePlushTitle => 'Plush hug';

  @override
  String get shopItemLovePlushDesc => 'A warm hug for your progress.';

  @override
  String get shopItemApprovalShadesTitle => 'Cool shades';

  @override
  String get shopItemApprovalShadesDesc =>
      'Approval with sunglasses and a thumbs up.';

  @override
  String get shopItemShyPeekTitle => 'Shy peek';

  @override
  String get shopItemShyPeekDesc => 'A shy crocodile peeking from a hood.';

  @override
  String get shopItemSleepyYawnTitle => 'Sleepy croc';

  @override
  String get shopItemSleepyYawnDesc => 'A cozy, yawning mascot for rest days.';

  @override
  String get shopItemCrocFrameTitle => 'Golden frame';

  @override
  String get shopItemCrocFrameDesc =>
      'A golden frame for your favourite mascot.';

  @override
  String get jlptTitle => 'JLPT';

  @override
  String get jlptSubtitle => 'JLPT vocabulary coverage and exam practice';

  @override
  String get jlptShow => 'Whole show';

  @override
  String get jlptEpisode => 'Episode';

  @override
  String get jlptRefresh => 'Refresh analysis';

  @override
  String get jlptAnalyzingTitle => 'Analyzing vocabulary';

  @override
  String get jlptAnalyzingPreparing => 'Preparing the dictionary…';

  @override
  String jlptAnalyzing(String label) {
    return 'Analyzing $label…';
  }

  @override
  String get jlptErrorTitle => 'JLPT analysis failed';

  @override
  String get jlptNoSubtitlesTitle => 'No Japanese subtitles';

  @override
  String get jlptNoSubtitlesBody =>
      'Generate or import a Japanese subtitle track first, then refresh the analysis.';

  @override
  String get jlptDifficultyBeginner => 'Beginner';

  @override
  String get jlptDifficultyEasy => 'Easy';

  @override
  String get jlptDifficultyModerate => 'Moderate';

  @override
  String get jlptDifficultyHard => 'Hard';

  @override
  String get jlptDifficultyExpert => 'Expert';

  @override
  String jlptKnownCoverage(int known, int total) {
    return '$known of $total words known';
  }

  @override
  String get jlptUniqueWords => 'Unique words';

  @override
  String get jlptOccurrences => 'Occurrences';

  @override
  String get jlptEpisodesAnalyzed => 'Episodes analyzed';

  @override
  String get jlptLevelBreakdown => 'Vocabulary by JLPT level';

  @override
  String jlptKnownCount(int known, int total) {
    return '$known/$total known';
  }

  @override
  String jlptShare(int percent) {
    return '$percent% of vocabulary';
  }

  @override
  String get jlptUnclassified => 'Unclassified';

  @override
  String get jlptUnclassifiedShort => '?';

  @override
  String get jlptWordsTitle => 'Words';

  @override
  String get jlptFilterAll => 'All';

  @override
  String get jlptFilterKnown => 'Known';

  @override
  String get jlptFilterUnknown => 'Unknown';

  @override
  String get jlptSearchHint => 'Search words…';

  @override
  String get jlptNoWords => 'No words match these filters.';

  @override
  String get jlptGenerateExam => 'Generate JLPT exam';

  @override
  String get jlptExamSetupTitle => 'Generate exam';

  @override
  String get jlptExamLevel => 'JLPT level';

  @override
  String get jlptExamCount => 'Questions';

  @override
  String get jlptExamTypes => 'Question types';

  @override
  String get jlptExamTypeMeaning => 'Meaning';

  @override
  String get jlptExamTypeReading => 'Reading';

  @override
  String get jlptExamTypeCloze => 'Fill the blank';

  @override
  String get jlptExamStart => 'Start exam';

  @override
  String jlptExamTitle(String level) {
    return 'JLPT $level exam';
  }

  @override
  String get jlptExamLoading => 'Building exam…';

  @override
  String get jlptExamEmptyTitle => 'Not enough vocabulary';

  @override
  String jlptExamQuestionProgress(int current, int total) {
    return 'Question $current / $total';
  }

  @override
  String get jlptExamMeaningPrompt => 'What does this word mean?';

  @override
  String get jlptExamReadingPrompt => 'How do you read this word?';

  @override
  String get jlptExamClozePrompt => 'Choose the missing word.';

  @override
  String get jlptExamCorrect => 'Correct';

  @override
  String jlptExamWrong(String answer) {
    return 'Correct answer: $answer';
  }

  @override
  String get jlptExamNext => 'Next';

  @override
  String get jlptExamFinish => 'Show result';

  @override
  String get jlptExamSummary => 'Exam summary';

  @override
  String jlptExamScore(int score, int total) {
    return '$score / $total';
  }

  @override
  String jlptExamScorePercent(int percent) {
    return '$percent% correct';
  }

  @override
  String get jlptExamMissed => 'Words to review';

  @override
  String get jlptExamRetry => 'Try again';

  @override
  String get jlptExamClose => 'Back to JLPT';

  @override
  String get quizTitle => 'Clip quiz';

  @override
  String get quizSubtitle =>
      'Check your understanding of episode scenes with short video clips';

  @override
  String get quizNewTitle => 'New quiz';

  @override
  String get quizNewDescription =>
      'Pick JLPT levels, number of questions and task types. Short video clips will be cut from this episode.';

  @override
  String get quizLevelsLabel => 'Difficulty levels';

  @override
  String get quizLevelsHint =>
      'You can combine several levels, e.g. N5 and N4.';

  @override
  String get quizLevelsRequired => 'Select at least one level.';

  @override
  String get quizCountLabel => 'Number of questions';

  @override
  String get quizTypesLabel => 'Question types';

  @override
  String get quizTypesRequired => 'Select at least one question type.';

  @override
  String get quizTypesSelectAll => 'All';

  @override
  String get quizGenerate => 'Generate new quiz';

  @override
  String get quizGenerateAgain => 'Generate new';

  @override
  String get quizGeneratingTitle => 'Preparing your quiz…';

  @override
  String get quizGeneratingPreparing => 'Loading the episode and subtitles…';

  @override
  String get quizGeneratingQuestions => 'Building questions and answers…';

  @override
  String quizGeneratingClips(int current, int total) {
    return 'Cutting clip $current of $total…';
  }

  @override
  String get quizGeneratingSaving => 'Saving the quiz…';

  @override
  String get quizErrorTitle => 'Could not generate the quiz';

  @override
  String get quizErrorInvalidConfig => 'The quiz settings are invalid.';

  @override
  String get quizErrorEpisodeNotFound => 'Episode not found.';

  @override
  String get quizErrorMissingVideo =>
      'The episode video file is missing. Relink the episode in the library.';

  @override
  String get quizErrorNoSubtitles =>
      'This episode has no Japanese subtitles. Add subtitles before generating a quiz.';

  @override
  String get quizErrorNoDictionary =>
      'Import and enable a dictionary to generate questions.';

  @override
  String get quizErrorNoMatchingWords =>
      'No words from the selected JLPT levels were found in this episode. Try different levels.';

  @override
  String get quizErrorNoQuestions =>
      'Could not build questions from the available clips. Try more task types or different levels.';

  @override
  String get quizErrorClipFailed =>
      'Could not cut a video clip. Check ffmpeg and the episode file.';

  @override
  String quizErrorUnknown(String details) {
    return 'Unexpected error: $details';
  }

  @override
  String get quizTypeMultipleChoice => 'ABCD: word meaning';

  @override
  String get quizTypeFreeMeaning => 'Write what it is about';

  @override
  String get quizTypeTranslation => 'Give a translation';

  @override
  String get quizTypeKanjiMeaning => 'What does the kanji mean';

  @override
  String get quizTypeListeningChoice => 'What did you hear';

  @override
  String get quizTypeReadingChoice => 'How is it read';

  @override
  String get quizTypeClozeChoice => 'Fill the blank';

  @override
  String get quizTypeTrueFalse => 'True / false';

  @override
  String get quizHistoryTitle => 'Saved quizzes';

  @override
  String get quizHistoryLoading => 'Loading saved quizzes…';

  @override
  String get quizHistoryEmpty => 'No saved quizzes for this episode yet.';

  @override
  String get quizHistoryLoadError => 'Could not load saved quizzes.';

  @override
  String quizHistoryAttempts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count attempts',
      one: '1 attempt',
      zero: 'No attempts',
    );
    return '$_temp0';
  }

  @override
  String quizHistoryBest(int percent) {
    return 'Best score: $percent%';
  }

  @override
  String quizHistoryLast(int score, int total) {
    return 'Last score: $score / $total';
  }

  @override
  String quizHistoryQuestions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count questions',
      one: '1 question',
    );
    return '$_temp0';
  }

  @override
  String get quizHistoryReplay => 'Solve again';

  @override
  String get quizHistoryNew => 'New';

  @override
  String get quizHistoryResults => 'Results';

  @override
  String get quizHistoryDelete => 'Delete quiz';

  @override
  String get quizHistoryDeleteConfirm =>
      'Delete this quiz together with its clips and saved results?';

  @override
  String quizHistoryCreatedAt(String date) {
    return 'Created $date';
  }

  @override
  String get quizHistoryNoAttempts => 'No completed attempts';

  @override
  String get quizAttemptsTitle => 'Quiz results';

  @override
  String get quizAttemptsEmpty => 'This quiz has no completed attempts yet.';

  @override
  String quizAttemptScore(int score, int total, int percent) {
    return '$score / $total · $percent%';
  }

  @override
  String quizAttemptDuration(String duration) {
    return 'Time: $duration';
  }

  @override
  String get quizSummaryClose => 'Back to quizzes';

  @override
  String get quizSummaryRetry => 'Solve again';

  @override
  String get quizSummaryNew => 'New quiz';

  @override
  String get quizLoading => 'Loading quiz…';

  @override
  String quizQuestionProgress(int current, int total) {
    return 'Question $current / $total';
  }

  @override
  String get quizClipUnavailable => 'The video clip is unavailable.';

  @override
  String quizClipError(String details) {
    return 'Could not play the clip: $details';
  }

  @override
  String get quizPlayClip => 'Play clip';

  @override
  String get quizPauseClip => 'Pause';

  @override
  String get quizReplayClip => 'Replay clip';

  @override
  String quizPromptMultipleChoice(String word) {
    return 'What does the word「$word」mean?';
  }

  @override
  String get quizPromptFreeMeaning =>
      'Explain in your own words what is happening in this scene.';

  @override
  String get quizPromptTranslation => 'Translate this fragment.';

  @override
  String quizPromptKanjiMeaning(String kanji) {
    return 'What does the kanji「$kanji」mean?';
  }

  @override
  String get quizPromptListening => 'Which word can you hear in this clip?';

  @override
  String quizPromptReading(String word) {
    return 'How do you read the word「$word」?';
  }

  @override
  String get quizPromptCloze => 'Fill in the missing word.';

  @override
  String get quizPromptTrueFalse => 'Is this statement true?';

  @override
  String get quizTrue => 'True';

  @override
  String get quizFalse => 'False';

  @override
  String quizStatementWord(String word) {
    return 'The word「$word」appears in this clip.';
  }

  @override
  String get quizFreeHint =>
      'Write your answer in Polish, English or Japanese…';

  @override
  String get quizSubmit => 'Check';

  @override
  String get quizDontKnow => 'I don\'t know';

  @override
  String get quizYourAnswer => 'Your answer';

  @override
  String get quizReferenceTranslation => 'Reference translation';

  @override
  String get quizReferenceMeaning => 'Model answer';

  @override
  String get quizKeyWords => 'Keywords';

  @override
  String get quizTranscript => 'Clip transcript';

  @override
  String get quizSelfGradePrompt => 'Was your answer a match?';

  @override
  String get quizSelfGradeCorrect => 'Count as correct';

  @override
  String get quizSelfGradeWrong => 'Do not count';

  @override
  String get quizFreeSuggestedCorrect => 'Your answer contains the key words.';

  @override
  String get quizFreeSuggestedWrong =>
      'Some key words are missing — compare with the model answer.';

  @override
  String get quizCorrect => 'Correct!';

  @override
  String get quizIncorrect => 'Incorrect';

  @override
  String quizCorrectAnswer(String answer) {
    return 'Correct answer: $answer';
  }

  @override
  String get quizExplanation => 'Explanation';

  @override
  String get quizNext => 'Next';

  @override
  String get quizFinish => 'Show result';

  @override
  String get quizSummaryTitle => 'Quiz result';

  @override
  String quizSummaryScore(int score, int total) {
    return '$score / $total';
  }

  @override
  String quizSummaryPercent(int percent) {
    return '$percent% correct';
  }

  @override
  String get quizSummarySaved => 'The quiz and result were saved locally.';

  @override
  String get quizSummaryMissed => 'Questions to review';

  @override
  String get quizSummaryByType => 'By question type';

  @override
  String quizSummarySaveError(String details) {
    return 'Could not save the result: $details';
  }

  @override
  String quizHistoryDeleteError(String details) {
    return 'Could not delete the quiz: $details';
  }

  @override
  String get quizSavingResult => 'Saving result…';

  @override
  String get quizReviewTitle => 'Questions and clips';

  @override
  String get quizReferenceFallback =>
      'No translation subtitle — use these meanings:';

  @override
  String get quizListeningHint =>
      'You will hear the whole utterance first, then the fragment with the word.';

  @override
  String get quizClipFocus => 'Play fragment';

  @override
  String quizReviewQuestion(int current) {
    return 'Question $current';
  }

  @override
  String get quizGeneratingTranslations => 'Translating utterances…';

  @override
  String get quizSubtitleOffsetLabel => 'Subtitle offset (ms)';

  @override
  String get quizSubtitleOffsetHint =>
      'Use the same offset as in the player. Positive shifts subtitles and clip starts earlier, negative shifts them later.';

  @override
  String get quizSubtitleOffsetReset => 'Reset';

  @override
  String get quizPreviewPlayerTitle => 'Subtitle preview';

  @override
  String get quizPreviewPlayerHint =>
      'Check subtitle sync with the selected offset before generating the quiz.';

  @override
  String get quizPreviewPlay => 'Play';

  @override
  String get quizPreviewPreviousLine => 'Previous subtitle';

  @override
  String get quizPreviewNextLine => 'Next subtitle';

  @override
  String get quizPreviewNoSubtitle => 'No subtitle at this position';

  @override
  String quizPreviewOffset(int offset) {
    return 'Offset: $offset ms';
  }

  @override
  String get quizPreviewUnavailable => 'Video preview is unavailable.';

  @override
  String get homeContinueRemove => 'Remove from continue watching';

  @override
  String get homeContinueRemoved => 'Removed from continue watching';

  @override
  String get homeContinueUndo => 'Undo';

  @override
  String get homeContinuePrevious => 'Previous';

  @override
  String get homeContinueNext => 'Next';

  @override
  String get quizAudioTrackLabel => 'Audio language';

  @override
  String get quizAudioTrackHint =>
      'Choose the audio track used for clips and the preview player.';

  @override
  String get quizAudioDefaultTrack => 'Default audio track';

  @override
  String get quizAudioDefaultBadge => 'default';

  @override
  String quizAudioTrackNumber(int number) {
    return 'Track $number';
  }

  @override
  String get quizSubtitleTrackLabel => 'Subtitle source';

  @override
  String get quizSubtitleTrackHint =>
      'Choose an existing subtitle file, import another file, or generate subtitles from transcription.';

  @override
  String get quizSubtitlePickFile => 'Choose file…';

  @override
  String get quizSubtitleGenerate => 'Generate from transcription';

  @override
  String get quizSubtitleGeneratedBadge => 'transcription';

  @override
  String get quizSubtitlePrimaryBadge => 'primary';

  @override
  String get quizNoSubtitleTracks =>
      'No subtitles. Choose a file or generate from transcription.';

  @override
  String get quizSubtitleAdded => 'Subtitles added';
}
