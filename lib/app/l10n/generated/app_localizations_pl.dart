// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Polish (`pl`).
class AppLocalizationsPl extends AppLocalizations {
  AppLocalizationsPl([String locale = 'pl']) : super(locale);

  @override
  String get appTitle => 'Andillo';

  @override
  String get appTagline => 'Immersja. Karty. Powtórki.';

  @override
  String get homeImmerseTitle => 'Oglądaj';

  @override
  String get homeImmerseSubtitle => 'Anime z japońskimi napisami';

  @override
  String get homeStudyTitle => 'Nauka';

  @override
  String get homeStudySubtitle => 'Powtarzaj karty z immersji';

  @override
  String homeDueLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count karty na dziś',
      many: '$count kart na dziś',
      few: '$count karty na dziś',
      one: '1 karta na dziś',
      zero: 'Brak kart na dziś',
    );
    return '$_temp0';
  }

  @override
  String homeNewLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nowe karty',
      many: '$count nowych kart',
      few: '$count nowe karty',
      one: '1 nowa karta',
      zero: 'Brak nowych kart',
    );
    return '$_temp0';
  }

  @override
  String get homeFooter => 'Lokalnie. Domyślnie offline.';

  @override
  String get homeLanguageLabel => 'Język';

  @override
  String get navLibrary => 'Biblioteka';

  @override
  String get navDecks => 'Talie';

  @override
  String get navPlayer => 'Odtwarzacz';

  @override
  String get navSettings => 'Ustawienia';

  @override
  String get navStats => 'Statystyki';

  @override
  String get navReview => 'Powtórki';

  @override
  String get navOnboarding => 'Wprowadzenie';

  @override
  String get commonBack => 'Wstecz';

  @override
  String get languageEnglish => 'English';

  @override
  String get languagePolish => 'Polski';

  @override
  String get placeholderBody => 'Ten ekran pojawi się w kolejnym kroku.';

  @override
  String playerEpisodeLabel(String id) {
    return 'Odcinek $id';
  }

  @override
  String get playerSpikeTitle => 'Test odtwarzacza';

  @override
  String get playerSpikeLabel => 'Test odtwarzacza';

  @override
  String get playerOpenVideo => 'Otwórz wideo';

  @override
  String get playerBoundEpisodeMessage =>
      'Ten odtwarzacz jest powiązany z bieżącym odcinkiem. Wróć do biblioteki, aby wybrać inny.';

  @override
  String get playerBoundEpisodeEmptyBody =>
      'Ten odtwarzacz jest powiązany z odcinkiem biblioteki. Wróć do biblioteki, aby wybrać odcinek.';

  @override
  String get playerNoVideoTitle => 'Brak wideo';

  @override
  String get playerNoVideoBody =>
      'Wybierz lokalny MKV/MP4, aby przetestować media_kit, ścieżki audio i hwdec.';

  @override
  String get playerPlay => 'Odtwórz';

  @override
  String get playerPause => 'Pauza';

  @override
  String get playerBack10 => 'Cofnij 10 s';

  @override
  String get playerForward10 => 'Przewiń 10 s';

  @override
  String get playerVolume => 'Głośność';

  @override
  String get playerSpeed => 'Prędkość';

  @override
  String get playerAudioTrack => 'Ścieżka audio';

  @override
  String get playerSettings => 'Ustawienia odtwarzacza';

  @override
  String get playerSubtitlesOff => 'Napisy wyłączone';

  @override
  String get playerSubtitles => 'Napisy';

  @override
  String get playerSubtitlesExternal => 'Plik zewnętrzny';

  @override
  String get playerSubtitlesExtracting => 'Wyodrębnianie wbudowanych napisów…';

  @override
  String get playerSubtitlesNoEmbedded =>
      'Nie znaleziono obsługiwanych wbudowanych napisów tekstowych. Napisy bitmapowe (PGS/DVD) nie są obsługiwane przez overlay.';

  @override
  String get playerOpenSubtitles => 'Otwórz napisy';

  @override
  String get playerSubtitlesEarlier => 'Napisy wcześniej';

  @override
  String get playerSubtitlesLater => 'Napisy później';

  @override
  String get playerDiagnostics => 'Diagnostyka';

  @override
  String get playerNoAudioTracks => 'Brak ścieżek audio';

  @override
  String get playerError => 'Błąd odtwarzania';

  @override
  String get playerGeneratingCard => 'Generowanie karty…';

  @override
  String get playerFullscreen => 'Pełny ekran';

  @override
  String get playerExitFullscreen => 'Wyjdź z pełnego ekranu';

  @override
  String get playerShortcuts => 'Skróty odtwarzacza';

  @override
  String get playerShortcutPlayPause => 'Odtwarzanie / pauza';

  @override
  String get playerShortcutSeekBack15 => 'Cofnij 15 s';

  @override
  String get playerShortcutSeekForward15 => 'Przewiń 15 s';

  @override
  String get playerShortcutSeekBack10 => 'Cofnij 10 s';

  @override
  String get playerShortcutSeekForward10 => 'Przewiń 10 s';

  @override
  String get playerShortcutPreviousLine => 'Poprzednia kwestia napisów';

  @override
  String get playerShortcutNextLine => 'Następna kwestia napisów';

  @override
  String get playerShortcutVolumeUpDown => 'Głośniej / ciszej';

  @override
  String get playerShortcutMute => 'Wycisz / włącz dźwięk';

  @override
  String get playerShortcutToggleFurigana => 'Pokaż / ukryj furiganę';

  @override
  String get playerShortcutToggleTranslation =>
      'Pokaż / ukryj napisy tłumaczenia';

  @override
  String get playerFuriganaOn => 'Furigana włączona';

  @override
  String get playerFuriganaOff => 'Furigana wyłączona';

  @override
  String get playerLoopLine => 'Zapętl bieżącą kwestię';

  @override
  String get playerLoopActive => 'Pętla kwestii';

  @override
  String get playerLoopOn => 'Zapętlono bieżącą kwestię';

  @override
  String get playerLoopOff => 'Pętla kwestii wyłączona';

  @override
  String get playerHeatmapTitle => 'Nieznane słowa';

  @override
  String playerHeatmapSummary(int unknown, int total) {
    return '$unknown z $total słów nieznanych';
  }

  @override
  String get playerHeatmapLoading => 'Analizowanie napisów…';

  @override
  String get playerHeatmapNoDictionary =>
      'Zainstaluj słownik, aby zobaczyć nieznane słowa w tym odcinku.';

  @override
  String get playerHeatmapUnavailable =>
      'Brak dopasowań słownika w tych napisach.';

  @override
  String get playerHeatmapFailed =>
      'Nie udało się przeanalizować tych napisów.';

  @override
  String get playerHeatmapIPlusOne => 'kwestia i+1';

  @override
  String get playerHeatmapLowUnknown => 'Kwestia z małą liczbą nieznanych';

  @override
  String get playerHeatmapSuggestionHint =>
      'Przejdź do pobliskiej kwestii z jednym nieznanym słowem.';

  @override
  String playerHeatmapBucketTooltip(String time, int unknown, int total) {
    return '$time · $unknown/$total nieznanych';
  }

  @override
  String get playerTranslationSubtitles => 'Napisy tłumaczenia';

  @override
  String get playerTranslationOpen => 'Otwórz napisy tłumaczenia';

  @override
  String get playerTranslationClear => 'Wyłącz napisy tłumaczenia';

  @override
  String get playerTranslationChooserTitle => 'Napisy tłumaczenia';

  @override
  String get playerTranslationExternal => 'Plik zewnętrzny…';

  @override
  String get playerTranslationNoEmbedded =>
      'Nie znaleziono wbudowanych napisów tekstowych. Napisy bitmapowe (PGS/DVD) nie mogą być wyświetlone przez overlay.';

  @override
  String get playerTranslationPrimaryConflict =>
      'Ta ścieżka jest już głównymi napisami.';

  @override
  String get playerTranslationExtracting =>
      'Wyodrębnianie wbudowanych napisów…';

  @override
  String playerTranslationFailed(String error) {
    return 'Nie udało się wczytać napisów tłumaczenia: $error';
  }

  @override
  String get playerShortcutLoopLine => 'Zapętl bieżącą kwestię';

  @override
  String get playerShortcutSpeedDownUp => 'Zwolnij / przyspiesz';

  @override
  String get playerShortcutToggleFullscreen => 'Przełącz pełny ekran';

  @override
  String get playerShortcutExitFullscreen => 'Wyjdź z pełnego ekranu';

  @override
  String get playerShortcutHelp => 'Pokaż tę pomoc';

  @override
  String get playerShortcutTutor => 'Wyjaśnij bieżącą kwestię z tutorem';

  @override
  String get playerShortcutToggleTutor => 'Otwórz / zamknij panel korepetytora';

  @override
  String get playerTutorNoLine =>
      'Brak aktywnej kwestii napisów do wyjaśnienia.';

  @override
  String get playerShortcutAiNote =>
      'Gdy aktywne jest pole pytania w panelu AI, wpisywanie tekstu nie jest przechwytywane. Ctrl+T otwiera i zamyka panel korepetytora.';

  @override
  String get hoverSpikeTitle => 'Test hovera';

  @override
  String get hoverSpikeHint =>
      'Najedź na token, aby zmierzyć opóźnienie popupu i czasy klatek.';

  @override
  String get hoverSpikeDummyNote =>
      'Testowe wpisy słownika — prawdziwy lookup w P2.';

  @override
  String get hoverSpikeHoverLatency => 'Opóźnienie hovera';

  @override
  String get hoverSpikeFrameStats => 'Statystyki klatek';

  @override
  String get hoverSpikeReset => 'Reset statystyk';

  @override
  String get hoverSpikeVariantWidget => 'WidgetSpan';

  @override
  String get hoverSpikeVariantRich => 'RichText + hit-test';

  @override
  String get dictionaryTitle => 'Słownik';

  @override
  String get dictionaryImport => 'Importuj ZIP Yomitan';

  @override
  String get dictionaryImporting => 'Importowanie…';

  @override
  String get dictionarySources => 'Źródła';

  @override
  String get dictionaryNoSources => 'Brak zainstalowanych słowników';

  @override
  String get dictionaryNoSourcesBody =>
      'Zaimportuj ZIP Yomitan, np. Jitendex, JMdict lub KANJIDIC.';

  @override
  String dictionaryTerms(int count) {
    return '$count terminów';
  }

  @override
  String dictionaryKanjiCount(int count) {
    return '$count kanji';
  }

  @override
  String get dictionaryEnabled => 'Włączony';

  @override
  String get dictionaryPriorityUp => 'Zwiększ priorytet';

  @override
  String get dictionaryPriorityDown => 'Zmniejsz priorytet';

  @override
  String get dictionaryDelete => 'Usuń słownik';

  @override
  String get dictionaryPreview => 'Podgląd';

  @override
  String get dictionaryPreviewHint => 'Najedź na słowo, aby otworzyć słownik.';

  @override
  String get dictionaryMarkKnown => 'Oznacz jako znane';

  @override
  String get dictionaryKnown => 'Znane';

  @override
  String get dictionaryCopy => 'Kopiuj';

  @override
  String get dictionaryClose => 'Zamknij';

  @override
  String get dictionaryDeinflection => 'Deinfleksja';

  @override
  String get dictionaryFrequency => 'Częstotliwość';

  @override
  String get dictionaryPitch => 'Akcent';

  @override
  String get dictionaryKanji => 'Kanji';

  @override
  String get dictionaryAddToDeck => 'Dodaj do talii';

  @override
  String get dictionaryMarkUnknown => 'Oznacz jako nieznane';

  @override
  String get dictionaryCopied => 'Skopiowano do schowka';

  @override
  String get dictionaryNoDefinition => 'Brak dostępnej definicji';

  @override
  String dictionaryStrokes(int count) {
    return 'Kreski: $count';
  }

  @override
  String dictionaryGrade(String grade) {
    return 'Klasa $grade';
  }

  @override
  String dictionaryImportSuccess(String name) {
    return 'Zaimportowano $name';
  }

  @override
  String get dictionaryImportFailed => 'Import nie powiódł się';

  @override
  String get dictionaryImportHint =>
      'Wybierz ZIP Yomitan v3 (Jitendex, JMdict lub KANJIDIC).';

  @override
  String get dictionaryDeleteConfirmTitle => 'Usunąć słownik?';

  @override
  String dictionaryDeleteConfirmBody(String name) {
    return 'Spowoduje to usunięcie $name i wszystkich jego wpisów.';
  }

  @override
  String get dictionaryCancel => 'Anuluj';

  @override
  String get dictionaryDeleteAction => 'Usuń';

  @override
  String get dictionaryImportProgress => 'Importowanie słownika…';

  @override
  String get dictionaryPriority => 'Priorytet';

  @override
  String dictionaryPriorityValue(int value) {
    return 'Priorytet $value';
  }

  @override
  String dictionaryImportedAt(String date) {
    return 'Zaimportowano $date';
  }

  @override
  String get dictionaryEmptyPreview =>
      'Zaimportuj słownik, aby przetestować podgląd.';

  @override
  String get dictionarySearch => 'Wyszukiwanie';

  @override
  String get dictionarySearchHint =>
      'Wpisz japoński tekst, aby przetestować słownik';

  @override
  String dictionaryResultsEmpty(String query) {
    return 'Brak wyników dla „$query”';
  }

  @override
  String get dictionaryKnownHint =>
      'Znane słowa są przygaszone w napisach i podglądzie.';

  @override
  String get miningComposeTitle => 'Nowa karta';

  @override
  String get miningComposeHint => 'Edytuj kartę przed zapisaniem.';

  @override
  String get miningExpression => 'Słowo';

  @override
  String get miningReading => 'Czytanie';

  @override
  String get miningSentence => 'Zdanie';

  @override
  String get miningTranslation => 'Tłumaczenie';

  @override
  String get miningDefinition => 'Definicja';

  @override
  String get miningNotes => 'Notatki';

  @override
  String get miningDeck => 'Talia';

  @override
  String get miningTags => 'Tagi';

  @override
  String get miningTagsHint => 'Tagi oddzielone przecinkami';

  @override
  String get miningCardTypes => 'Typy kart';

  @override
  String get miningMedia => 'Media';

  @override
  String get miningAudio => 'Audio';

  @override
  String get miningImage => 'Obrazek';

  @override
  String get miningVideo => 'Wideo';

  @override
  String get miningVideoHeight => 'Wysokość wideo';

  @override
  String get miningSave => 'Zapisz kartę';

  @override
  String get miningSaved => 'Karta zapisana';

  @override
  String get miningSaveError => 'Nie udało się zapisać karty';

  @override
  String get miningRequired => 'Słowo i zdanie są wymagane';

  @override
  String get miningNoDecks => 'Najpierw utwórz talię';

  @override
  String get miningCreateDeck => 'Utwórz talię';

  @override
  String get miningPreview => 'Podgląd';

  @override
  String get miningSource => 'Źródło';

  @override
  String get miningMediaQueued => 'Generowanie mediów w kolejce';

  @override
  String get miningAudioAlways => 'Audio jest generowane domyślnie.';

  @override
  String get miningAddToDeck => 'Dodaj do talii';

  @override
  String get miningTagSuggestions => 'Istniejące tagi';

  @override
  String get miningNoDefinitions => 'Brak dołączonej definicji słownikowej.';

  @override
  String get miningMediaUnavailable =>
      'Otwórz odtwarzacz, aby wygenerować audio, obrazek i wideo.';

  @override
  String get miningReusingDefaults =>
      'Ponownie używamy ostatniej talii i tagów z tej sesji oglądania.';

  @override
  String get miningDefaultsDeckMissing =>
      'Zapamiętana talia już nie istnieje. Używamy domyślnej talii.';

  @override
  String get cardSentenceRecognition => 'Rozpoznawanie zdania';

  @override
  String get cardListening => 'Słuchanie';

  @override
  String get cardWordRecognition => 'Rozpoznawanie słowa';

  @override
  String get cardCloze => 'Cloze';

  @override
  String get cardStateNew => 'nowa';

  @override
  String get cardStateLearning => 'w nauce';

  @override
  String get cardStateRelearning => 'ponowna nauka';

  @override
  String get cardStateReview => 'powtórka';

  @override
  String cardTypeSemantics(String type) {
    return 'Typ karty: $type';
  }

  @override
  String cardStateSemantics(String state) {
    return 'Stan karty: $state';
  }

  @override
  String cardTagSemantics(String tag) {
    return 'Tag: $tag';
  }

  @override
  String cardMoreTags(int count) {
    return 'Jeszcze $count tagów';
  }

  @override
  String get decksCreateTitle => 'Nowa talia';

  @override
  String get decksName => 'Nazwa talii';

  @override
  String get decksParent => 'Talia nadrzędna';

  @override
  String get decksNoNotes => 'Brak kart w tej talii.';

  @override
  String get decksSearchHint => 'Szukaj słowa lub zdania';

  @override
  String get decksAllNotes => 'Wszystkie notatki';

  @override
  String decksNewCount(int count) {
    return '$count nowych';
  }

  @override
  String decksDueCount(int count) {
    return '$count do powtórki';
  }

  @override
  String get decksNoDecks => 'Brak talii';

  @override
  String get decksPreview => 'Podgląd kart';

  @override
  String get decksPreviewTitle => 'Podgląd kart';

  @override
  String get decksPreviewEmpty => 'Brak kart do podglądu w tej talii.';

  @override
  String get decksPreviewHint => 'Używaj ← / →, aby przełączać karty.';

  @override
  String get decksPreviewPrevious => 'Poprzednia karta';

  @override
  String get decksPreviewNext => 'Następna karta';

  @override
  String get commonCancel => 'Anuluj';

  @override
  String get commonClear => 'Wyczyść';

  @override
  String get commonUndo => 'Cofnij';

  @override
  String get commonCreate => 'Utwórz';

  @override
  String get commonDelete => 'Usuń';

  @override
  String get commonSave => 'Zapisz';

  @override
  String decksDeleteConfirm(String name) {
    return 'Usunąć $name i wszystkie jej notatki?';
  }

  @override
  String get commonRename => 'Zmień nazwę';

  @override
  String get decksRenameTitle => 'Zmień nazwę talii';

  @override
  String get decksDeleteNote => 'Usuń notatkę';

  @override
  String get decksDeleteNoteConfirm => 'Usunąć tę notatkę i jej karty?';

  @override
  String get decksAllTags => 'Wszystkie tagi';

  @override
  String decksCardsCount(int count) {
    return '$count kart';
  }

  @override
  String get decksSaveFilter => 'Zapisz filtr';

  @override
  String get decksFilterName => 'Nazwa filtra';

  @override
  String get decksFilters => 'Zapisane filtry';

  @override
  String get noteMedia => 'Media karty';

  @override
  String get noteMediaEmpty => 'Nie wygenerowano jeszcze mediów.';

  @override
  String get mediaRegenerate => 'Wygeneruj ponownie';

  @override
  String get mediaDelete => 'Usuń medium';

  @override
  String get mediaMissing => 'Brak pliku';

  @override
  String get mediaNoSource => 'Źródłowe wideo nie jest już dostępne.';

  @override
  String get mediaPending => 'Oczekuje';

  @override
  String get mediaRunning => 'Generowanie';

  @override
  String get mediaDone => 'Gotowe';

  @override
  String get mediaError => 'Błąd';

  @override
  String get mediaCancelled => 'Anulowano';

  @override
  String get decksDeleteTitle => 'Usuń talię';

  @override
  String get reviewTitle => 'Powtórki';

  @override
  String get reviewAllCaughtUp => 'Wszystko na dziś';

  @override
  String get reviewAllCaughtUpBody => 'Brak kart do powtórki.';

  @override
  String get reviewShowAnswer => 'Pokaż odpowiedź';

  @override
  String get reviewAgain => 'Again';

  @override
  String get reviewHard => 'Hard';

  @override
  String get reviewGood => 'Good';

  @override
  String get reviewEasy => 'Easy';

  @override
  String get reviewUndo => 'Cofnij';

  @override
  String get reviewSummary => 'Podsumowanie sesji';

  @override
  String get reviewReviewed => 'Powtórzone';

  @override
  String get reviewRetention => 'Retencja';

  @override
  String get reviewTime => 'Czas';

  @override
  String reviewProgress(int current, int total) {
    return '$current / $total';
  }

  @override
  String get reviewListeningHint => 'Posłuchaj i przypomnij zdanie.';

  @override
  String get reviewNoMedia => 'Brak mediów';

  @override
  String get reviewNoAudio => 'Brak audio dla tej karty';

  @override
  String get reviewAudioPlaying => 'Odtwarzanie audio';

  @override
  String reviewDailyGoalRemaining(int count) {
    return 'Pozostało dziś: $count';
  }

  @override
  String reviewGoalReachedBody(int reviewed, int goal) {
    return 'Odpowiedziałeś dziś na $reviewed z $goal kart. Wróć po najbliższym przełączeniu dnia.';
  }

  @override
  String get reviewSuspend => 'Zawieś kartę';

  @override
  String get reviewBury => 'Odłóż na dzień';

  @override
  String get reviewReset => 'Resetuj kartę';

  @override
  String get reviewSetDue => 'Ustaw na teraz';

  @override
  String get reviewSuspended => 'Karta zawieszona';

  @override
  String get reviewBuried => 'Karta odłożona';

  @override
  String get reviewResetDone => 'Karta zresetowana';

  @override
  String get reviewSource => 'Źródło';

  @override
  String get reviewStart => 'Rozpocznij powtórkę';

  @override
  String get reviewBackToDecks => 'Wróć do talii';

  @override
  String get statsTitle => 'Statystyki';

  @override
  String get statsDueNow => 'Do powtórki';

  @override
  String get statsNewCards => 'Nowe karty';

  @override
  String get statsReviewsToday => 'Powtórki dziś';

  @override
  String get statsRetention => 'Retencja';

  @override
  String get statsAverageTime => 'Średni czas';

  @override
  String get statsForecast => 'Najbliższe 30 dni';

  @override
  String get statsHeatmap => 'Ostatnie 30 dni';

  @override
  String get statsNoData => 'Brak powtórek';

  @override
  String get decksOptions => 'Opcje talii';

  @override
  String get deckBackgroundTitle => 'Tło talii';

  @override
  String get deckBackgroundDesc =>
      'Wyświetlane za notatkami, podglądem i powtórkami tej talii. Używa ustawień rozmycia, przyciemnienia i skali tła aplikacji.';

  @override
  String get deckBackgroundChoose => 'Wybierz obraz…';

  @override
  String get deckBackgroundRemove => 'Usuń tło';

  @override
  String get deckBackgroundNone => 'Nie wybrano tła';

  @override
  String get srsNewPerDay => 'Nowe karty/dzień';

  @override
  String get srsReviewsPerDay => 'Powtórki/dzień';

  @override
  String get srsLearningSteps => 'Kroki nauki';

  @override
  String get srsRelearningSteps => 'Kroki powtórki';

  @override
  String get srsDesiredRetention => 'Pożądana retencja';

  @override
  String get srsMaximumInterval => 'Maksymalny interwał (dni)';

  @override
  String get srsBurySiblings => 'Odłóż rodzeństwo';

  @override
  String get srsNewOrder => 'Kolejność nowych';

  @override
  String get srsOrderSource => 'Kolejność źródła';

  @override
  String get srsOrderRandom => 'Losowo';

  @override
  String get srsOrderCreated => 'Najnowsze najpierw';

  @override
  String get commonDone => 'Gotowe';

  @override
  String get statsCardsTotal => 'Karty razem';

  @override
  String get aiTitle => 'AI';

  @override
  String get aiSettings => 'Ustawienia AI';

  @override
  String get aiProfiles => 'Profile';

  @override
  String get aiAddProfile => 'Dodaj profil';

  @override
  String get aiEditProfile => 'Edytuj profil';

  @override
  String get aiDeleteProfile => 'Usuń profil';

  @override
  String get aiSetActive => 'Ustaw aktywny';

  @override
  String get aiActive => 'Aktywny';

  @override
  String get aiProvider => 'Provider';

  @override
  String get aiName => 'Nazwa';

  @override
  String get aiBaseUrl => 'Base URL';

  @override
  String get aiModel => 'Model';

  @override
  String get aiApiKey => 'Klucz API';

  @override
  String get aiApiKeyHint =>
      'Przechowywany w keychain systemowym, nigdy w bazie.';

  @override
  String get aiFetchModels => 'Pobierz modele';

  @override
  String get aiTestConnection => 'Testuj połączenie';

  @override
  String get aiConnectionOk => 'Połączenie OK';

  @override
  String get aiConnectionFailed => 'Połączenie nieudane';

  @override
  String get aiNoProfiles => 'Brak skonfigurowanych profili AI.';

  @override
  String get aiConfigure => 'Skonfiguruj AI';

  @override
  String get aiPanelTitle => 'Korepetytor AI';

  @override
  String get aiExplainLine => 'Wyjaśnij kwestię';

  @override
  String get aiExplainWord => 'Słowo';

  @override
  String get aiKanji => 'Kanji';

  @override
  String get aiTranslate => 'Tłumacz';

  @override
  String get aiExamples => 'Przykłady';

  @override
  String get aiQuiz => 'Quiz';

  @override
  String get aiQuizGenerating => 'Generowanie pytania quizu…';

  @override
  String get aiQuizCorrect => 'Dobrze!';

  @override
  String get aiQuizIncorrect => 'Nie tym razem.';

  @override
  String get aiQuizExplanation => 'Wyjaśnienie';

  @override
  String get aiQuizNext => 'Następne pytanie';

  @override
  String get aiQuizFallback =>
      'AI nie zwróciło strukturalnego quizu, więc poniżej pokazano surową odpowiedź.';

  @override
  String get aiAsk => 'Zapytaj AI';

  @override
  String get aiStop => 'Stop';

  @override
  String get aiRegenerate => 'Wygeneruj ponownie';

  @override
  String get aiCopy => 'Kopiuj';

  @override
  String get aiCopied => 'Skopiowano';

  @override
  String get aiClear => 'Wyczyść';

  @override
  String get aiIncludePrevious => 'Dołącz poprzednie kwestie';

  @override
  String get aiPrivacy =>
      'Wysyłany jest tylko kontekst tekstowy. Bez wideo, audio i ścieżek plików.';

  @override
  String get aiNoKey => 'Brak klucza API';

  @override
  String get aiLoading => 'Myślę…';

  @override
  String get aiNoLine => 'Brak aktywnej kwestii.';

  @override
  String get aiQuestionHint => 'Zapytaj o tę kwestię…';

  @override
  String get aiSelectWordHint =>
      'Zatrzymaj odtwarzanie, przytrzymaj Shift i najedź na słowo w napisach. Następnie wybierz „Zapytaj AI” w słowniku.';

  @override
  String get aiSend => 'Wyślij';

  @override
  String get aiCacheHit => 'Z cache';

  @override
  String get aiClearHistory => 'Wyczyść historię';

  @override
  String get aiClearCache => 'Wyczyść cache';

  @override
  String aiUsage(int prompt, int completion) {
    return 'Tokeny: $prompt + $completion';
  }

  @override
  String get dictionaryAskAi => 'Zapytaj AI';

  @override
  String get aiRetry => 'Ponów';

  @override
  String get aiModelRequired => 'Model jest wymagany';

  @override
  String get aiProfileSaved => 'Profil zapisany';

  @override
  String aiDeleteConfirm(String name) {
    return 'Usunąć $name?';
  }

  @override
  String get aiProfileName => 'Nazwa profilu';

  @override
  String get aiTemperature => 'Temperatura';

  @override
  String get aiThinkingEffort => 'Poziom myślenia';

  @override
  String get aiThinkingEffortHint =>
      'Domyślnie używane jest ustawienie providera. OpenCode Go DeepSeek obsługuje low, high i max; nieobsługiwany poziom może zostać odrzucony przez serwer.';

  @override
  String get aiThinkingDefault => 'Domyślny (provider)';

  @override
  String get aiThinkingNone => 'Wyłączone / none';

  @override
  String get aiThinkingLow => 'Niski';

  @override
  String get aiThinkingMedium => 'Średni';

  @override
  String get aiThinkingHigh => 'Wysoki';

  @override
  String get aiThinkingMax => 'Maksymalny';

  @override
  String get aiMaxTokens => 'Maks. tokenów';

  @override
  String get aiMaxTokensHint =>
      'Domyślnie 4096. Zwiększ, jeśli odpowiedzi się urywają.';

  @override
  String get aiRequestTimeout => 'Limit czasu żądania (s)';

  @override
  String get aiRequestTimeoutHint =>
      'Puste: 120 s lokalnie, 30 s zdalnie. Zwiększ dla wolnych modeli.';

  @override
  String get aiLocalHint => 'Ollama i LM Studio działają lokalnie.';

  @override
  String get aiSelectModel => 'Wybierz model';

  @override
  String get aiModels => 'Modele';

  @override
  String get aiNoModels => 'Brak zwróconych modeli.';

  @override
  String get aiThinking => 'AI myśli…';

  @override
  String get aiHistory => 'Historia';

  @override
  String get libraryAddShow => 'Dodaj serial';

  @override
  String get libraryImportFolder => 'Importuj folder';

  @override
  String get librarySearch => 'Szukaj w bibliotece';

  @override
  String get librarySort => 'Sortuj';

  @override
  String get libraryFilter => 'Filtr';

  @override
  String get libraryAll => 'Wszystko';

  @override
  String get libraryWatching => 'Oglądane';

  @override
  String get libraryFinished => 'Ukończone';

  @override
  String get libraryNotStarted => 'Nierozpoczęte';

  @override
  String get libraryContinue => 'Kontynuuj oglądanie';

  @override
  String get libraryEpisodes => 'Odcinki';

  @override
  String libraryWatched(int count) {
    return '$count obejrzanych';
  }

  @override
  String get libraryNoShows => 'Biblioteka jest pusta';

  @override
  String get libraryNoShowsBody =>
      'Dodaj serial z AniList lub zaimportuj folder odcinków.';

  @override
  String get libraryNoEpisodes => 'Brak odcinków';

  @override
  String get libraryAddEpisode => 'Dodaj odcinek';

  @override
  String get libraryEditShow => 'Edytuj serial';

  @override
  String get libraryDeleteShow => 'Usuń serial';

  @override
  String libraryDeleteShowConfirm(String name) {
    return 'Usunąć $name i wszystkie odcinki?';
  }

  @override
  String get libraryPlay => 'Odtwórz';

  @override
  String get libraryMissing => 'Brak wideo';

  @override
  String get libraryRelink => 'Wskaż plik…';

  @override
  String get libraryRemoveEpisode => 'Usuń odcinek';

  @override
  String get libraryResetProgress => 'Resetuj postęp';

  @override
  String get libraryEpisodeNumber => 'Numer odcinka';

  @override
  String get libraryEpisodeTitle => 'Tytuł odcinka';

  @override
  String get libraryAdd => 'Dodaj';

  @override
  String get libraryManual => 'Ręcznie';

  @override
  String get librarySearchAniList => 'Szukaj AniList';

  @override
  String get librarySearchHint => 'Szukaj w AniList…';

  @override
  String get libraryNoResults => 'Brak wyników';

  @override
  String get libraryImportFolderTitle => 'Import folderu';

  @override
  String get libraryImportPreview => 'Podgląd importu';

  @override
  String get libraryImportShows => 'Seriale';

  @override
  String get libraryImportEpisodes => 'Odcinki';

  @override
  String get libraryImportSubtitles => 'Napisy';

  @override
  String get libraryImportSkipped => 'Pominięte';

  @override
  String get libraryImportDone => 'Import zakończony';

  @override
  String get libraryImport => 'Importuj';

  @override
  String get libraryScanning => 'Skanowanie…';

  @override
  String get librarySelectFolder => 'Wybierz folder';

  @override
  String get libraryDescription => 'Opis';

  @override
  String get libraryGenres => 'Gatunki';

  @override
  String get libraryYear => 'Rok';

  @override
  String get librarySource => 'Źródło';

  @override
  String get libraryOpenPlayer => 'Otwórz w odtwarzaczu';

  @override
  String get libraryEditTitle => 'Tytuł';

  @override
  String get libraryEditNative => 'Tytuł natywny';

  @override
  String get libraryEditRomaji => 'Tytuł romaji';

  @override
  String get libraryEditYear => 'Rok';

  @override
  String get libraryEditEpisodes => 'Liczba odcinków';

  @override
  String get libraryEditCoverUrl => 'URL okładki';

  @override
  String get libraryEditCoverHint =>
      'Bezpośredni link do obrazu JPG, PNG lub WebP';

  @override
  String get libraryCoverFetchFailed => 'Nie udało się pobrać okładki';

  @override
  String get libraryCoverLabel => 'Okładka';

  @override
  String get libraryCoverHint => 'Opcjonalna. Wybierz obraz JPG, PNG lub WebP.';

  @override
  String get libraryChooseCover => 'Wybierz obraz';

  @override
  String get libraryClearCover => 'Wyczyść okładkę';

  @override
  String get libraryCoverPreview => 'Podgląd okładki';

  @override
  String get libraryCoverUnsupported =>
      'Nieobsługiwany format obrazu. Wybierz plik JPG, PNG lub WebP.';

  @override
  String get libraryCoverInvalid =>
      'Nie udało się odczytać tego obrazu. Wybierz inny plik.';

  @override
  String get libraryCoverSaveFailed => 'Nie udało się zapisać okładki.';

  @override
  String get libraryContinueEmpty =>
      'Zacznij oglądać, aby zobaczyć tu kontynuację.';

  @override
  String get librarySubtitles => 'Napisy';

  @override
  String get libraryNoSubs => 'Brak napisów';

  @override
  String get libraryDuration => 'Czas';

  @override
  String get homeContinue => 'Kontynuuj oglądanie';

  @override
  String get homeLibrary => 'Biblioteka';

  @override
  String get settingsTitle => 'Ustawienia';

  @override
  String get settingsAppearance => 'Wygląd';

  @override
  String get settingsPlayer => 'Odtwarzacz';

  @override
  String get settingsSubtitles => 'Napisy';

  @override
  String get settingsPlayback => 'Odtwarzanie';

  @override
  String get settingsSrs => 'SRS';

  @override
  String get settingsDictionary => 'Słownik';

  @override
  String get settingsAi => 'AI';

  @override
  String get settingsLibrary => 'Biblioteka';

  @override
  String get settingsData => 'Dane';

  @override
  String get settingsShortcuts => 'Skróty';

  @override
  String get settingsAbout => 'O programie';

  @override
  String get settingsLanguage => 'Język';

  @override
  String get settingsTheme => 'Motyw';

  @override
  String get settingsThemeDark => 'Krokodyl ciemny';

  @override
  String get settingsShowFurigana => 'Pokaż furiganę';

  @override
  String get settingsAutoplayAudio => 'Autoodtwarzanie audio';

  @override
  String get settingsAutoPauseOnLookup => 'Pauza przy sprawdzaniu słowa';

  @override
  String get settingsAutoPauseOnLookupDesc =>
      'Wstrzymaj odtwarzanie, gdy w trakcie odtwarzania otworzy się słownik. Odtwarzanie nie wznawia się automatycznie.';

  @override
  String get settingsSubtitleSize => 'Rozmiar napisów';

  @override
  String get settingsSubtitleFont => 'Font napisów';

  @override
  String get settingsFontBundled => 'Wbudowany Noto Sans JP';

  @override
  String get settingsImportFont => 'Importuj font…';

  @override
  String get settingsFontImported => 'Font zaimportowany';

  @override
  String get settingsDayCutover => 'Godzina zmiany dnia';

  @override
  String get settingsOpenDictionary => 'Zarządzaj słownikami';

  @override
  String get settingsOpenAi => 'Zarządzaj profilami AI';

  @override
  String get settingsIncludePrevious =>
      'Dołącz poprzednie kwestie do kontekstu AI';

  @override
  String get settingsClearAiCache => 'Wyczyść cache AI';

  @override
  String get settingsClearAiHistory => 'Wyczyść historię AI';

  @override
  String get settingsOpenLibrary => 'Otwórz bibliotekę';

  @override
  String get settingsMediaUsage => 'Użycie mediów';

  @override
  String get settingsCollectGarbage => 'Usuń osierocone media';

  @override
  String get settingsVerifyMedia => 'Sprawdź media';

  @override
  String get settingsVacuum => 'VACUUM bazy';

  @override
  String get settingsBackup => 'Utwórz backup';

  @override
  String get settingsRestore => 'Przywróć backup…';

  @override
  String get settingsResetData => 'Resetuj dane użytkownika';

  @override
  String get settingsBackupDone => 'Backup utworzony';

  @override
  String get settingsRestoreStaged =>
      'Backup przygotowany — uruchom Andillo ponownie';

  @override
  String get settingsRestoreFailed => 'Przywracanie nieudane';

  @override
  String get settingsResetConfirm =>
      'Usunąć bibliotekę, notatki, karty, media, powtórki i dane AI? Nie można cofnąć.';

  @override
  String get settingsResetDone => 'Dane użytkownika usunięte';

  @override
  String settingsGarbageDone(int count) {
    return 'Usunięto $count osieroconych plików';
  }

  @override
  String get settingsVerifyDone => 'Wszystkie pliki mediów istnieją';

  @override
  String settingsVerifyMissing(int count) {
    return 'Brakuje $count plików mediów';
  }

  @override
  String get settingsShortcutReveal => 'Pokaż odpowiedź';

  @override
  String get settingsShortcutAgain => 'Again';

  @override
  String get settingsShortcutHard => 'Hard';

  @override
  String get settingsShortcutGood => 'Good';

  @override
  String get settingsShortcutEasy => 'Easy';

  @override
  String get settingsShortcutUndo => 'Cofnij';

  @override
  String get settingsShortcutChange => 'Zmień';

  @override
  String settingsShortcutConflict(String name) {
    return 'Skrót już używany przez $name';
  }

  @override
  String get settingsShortcutReset => 'Resetuj skróty';

  @override
  String get settingsDiagnostics => 'Diagnostyka';

  @override
  String get settingsCopyDiagnostics => 'Kopiuj diagnostykę';

  @override
  String get settingsOpenDataFolder => 'Otwórz folder danych';

  @override
  String get settingsAboutVersion => 'Wersja';

  @override
  String get settingsAboutSchema => 'Schemat bazy';

  @override
  String get settingsAboutDatabase => 'Rozmiar bazy';

  @override
  String get settingsAboutFfmpeg => 'ffmpeg';

  @override
  String get settingsAboutMedia => 'Pliki mediów';

  @override
  String get settingsPrivacy => 'Ustawienia są przechowywane lokalnie.';

  @override
  String get libraryChooseFile => 'Wybierz plik…';

  @override
  String get navHome => 'Start';

  @override
  String get playerPausedLookupHint =>
      'Pauza — przytrzymaj Shift i najedź na słowo, aby otworzyć słownik';

  @override
  String get libraryThumbnail => 'Miniatura';

  @override
  String get libraryGenerateThumbnail => 'Wygeneruj miniaturę';

  @override
  String get libraryGenerateThumbnails => 'Wygeneruj wszystkie miniatury';

  @override
  String get playerSubtitlesEmbedded => 'Napisy w pliku';

  @override
  String playerSubtitlesFailed(String error) {
    return 'Nie udało się wczytać napisów z pliku: $error';
  }

  @override
  String get commonMoreActions => 'Więcej akcji';

  @override
  String get aiMascotIdle => 'Jestem tutaj — wybierz akcję albo zadaj pytanie.';

  @override
  String get aiMascotThinking => 'Myślę…';

  @override
  String get aiMascotAnswer => 'Oto, co znalazłem.';

  @override
  String get aiMascotQuizCorrect => 'Świetnie! To poprawna odpowiedź.';

  @override
  String get aiMascotQuizIncorrect => 'Nie do końca — zobaczmy dlaczego.';

  @override
  String get aiMascotError =>
      'Coś poszło nie tak. Spróbuj ponownie albo sprawdź ustawienia.';

  @override
  String get settingsAccessibility => 'Dostępność';

  @override
  String get settingsMascot => 'Maskotka w panelu AI';

  @override
  String get settingsMascotDesc =>
      'Pokazuj krokodylka i dymki podpowiedzi w tutorze AI.';

  @override
  String get settingsReducedMotion => 'Ogranicz animacje';

  @override
  String get settingsReducedMotionDesc =>
      'Zatrzymaj obrót banerów i nieistotne animacje.';

  @override
  String get settingsHighContrast => 'Wysoki kontrast';

  @override
  String get settingsHighContrastDesc =>
      'Rozjaśnij tekst i obramowania nad banerami.';

  @override
  String settingsTextScale(String value) {
    return 'Skala tekstu: $value×';
  }

  @override
  String get syncTitle => 'Synchronizacja w chmurze';

  @override
  String get syncDescription =>
      'Synchronizuj snapshot całej bazy przez folder zarządzany przez Twojego dostawcę chmury.';

  @override
  String get syncFolder => 'Folder synchronizacji';

  @override
  String get syncChooseFolder => 'Wybierz folder';

  @override
  String get syncNoFolder => 'Nie skonfigurowano folderu synchronizacji.';

  @override
  String get syncUpload => 'Wyślij snapshot';

  @override
  String get syncRestore => 'Przywróć z chmury';

  @override
  String get syncNoRemote => 'Nie znaleziono snapshotu w chmurze.';

  @override
  String get syncLastUpload => 'Ostatnie wysłanie';

  @override
  String get syncLocalModified => 'Lokalna baza zmodyfikowana';

  @override
  String get syncRemoteModified => 'Snapshot w chmurze zmodyfikowany';

  @override
  String get syncUploadDone => 'Snapshot wysłany';

  @override
  String get syncRestoreStaged =>
      'Snapshot z chmury przygotowany — uruchom Andillo ponownie';

  @override
  String get syncRestoreConfirm =>
      'Zastąpić lokalną bazę i media snapshotem z chmury przy następnym uruchomieniu?';

  @override
  String get syncLocalNewer => 'Lokalne dane są nowsze niż snapshot w chmurze.';

  @override
  String get syncRemoteNewer =>
      'Snapshot w chmurze jest nowszy niż lokalne dane.';

  @override
  String get syncWarning =>
      'Synchronizacja snapshotów zastępuje całą bazę. Zamknij Andillo na innych urządzeniach przed wysłaniem.';

  @override
  String get syncBackendFolder => 'Folder w chmurze';

  @override
  String get syncBackendWebDav => 'WebDAV';

  @override
  String get syncDescriptionWebDav =>
      'Wyślij snapshot całej bazy na serwer WebDAV, np. Nextcloud lub ownCloud. Hasło jest przechowywane w systemowym pęku kluczy, nigdy w bazie danych.';

  @override
  String get syncWebDavServerUrl => 'Adres serwera';

  @override
  String get syncWebDavServerUrlHint =>
      'Na przykład https://cloud.example.com/remote.php/dav/files/me';

  @override
  String get syncWebDavRemotePath => 'Folder zdalny';

  @override
  String get syncWebDavRemotePathHint =>
      'Folder w koncie WebDAV, na przykład Andillo';

  @override
  String get syncWebDavUsername => 'Nazwa użytkownika';

  @override
  String get syncWebDavPassword => 'Hasło';

  @override
  String get syncWebDavPasswordStored =>
      'Hasło jest zapisane w systemowym pęku kluczy.';

  @override
  String get syncWebDavPasswordMissing => 'Hasło nie zostało jeszcze zapisane.';

  @override
  String get syncWebDavSave => 'Zapisz ustawienia WebDAV';

  @override
  String get syncWebDavSaved => 'Ustawienia WebDAV zapisane';

  @override
  String get syncWebDavClearPassword => 'Usuń hasło';

  @override
  String get syncWebDavPasswordCleared =>
      'Zapisane hasło WebDAV zostało usunięte';

  @override
  String get syncWebDavTest => 'Testuj połączenie';

  @override
  String get syncWebDavTestOk => 'Połączenie działa, a folder zdalny istnieje.';

  @override
  String get syncWebDavTestPathMissing =>
      'Zalogowano, ale folder zdalny nie istnieje. Utwórz go w swojej chmurze lub popraw ścieżkę.';

  @override
  String get syncWebDavTestFailed => 'Połączenie nie powiodło się';

  @override
  String get syncWebDavHttpWarning =>
      'Zwykły HTTP jest dozwolony tylko dla localhost. Dla zdalnych serwerów używaj HTTPS.';

  @override
  String get syncWebDavRemoteSize => 'Rozmiar snapshotu w chmurze';

  @override
  String get mobileExportTitle => 'Eksport mobilny';

  @override
  String get mobileExportDescription =>
      'Wyeksportuj talię jako jeden plik HTML do przeglądania na telefonie w trybie tylko do odczytu.';

  @override
  String get mobileExportChooseDeck => 'Talia';

  @override
  String get mobileExportButton => 'Eksportuj HTML';

  @override
  String get mobileExportDone => 'Mobilna przeglądarka kart wyeksportowana';

  @override
  String get mobileExportWarning =>
      'Eksport jest tylko do odczytu i działa offline. To jeszcze nie jest natywna aplikacja mobilna.';

  @override
  String get mobileBrowseOnPhone => 'Przeglądaj na telefonie';

  @override
  String get settingsPhone => 'Dostęp z telefonu';

  @override
  String get mobileServerTitle => 'Dostęp z telefonu';

  @override
  String get mobileServerDescription =>
      'Przeglądaj tę talię w przeglądarce telefonu w sieci lokalnej. Telefon może tylko czytać karty.';

  @override
  String get mobileServerChooseDeck => 'Talia';

  @override
  String get mobileServerPort => 'Port';

  @override
  String get mobileServerInvalidPort => 'Podaj port od 1 do 65535.';

  @override
  String get mobileServerStart => 'Uruchom serwer telefonu';

  @override
  String get mobileServerStop => 'Zatrzymaj serwer';

  @override
  String get mobileServerStarting => 'Uruchamianie serwera…';

  @override
  String mobileServerRunning(int port) {
    return 'Serwer działa na porcie $port';
  }

  @override
  String get mobileServerStopped => 'Serwer zatrzymany';

  @override
  String get mobileServerLanUrl => 'Adres LAN';

  @override
  String get mobileServerTokenUrl => 'Link telefonu (zawiera token dostępu)';

  @override
  String get mobileServerLocalUrl => 'Ten komputer';

  @override
  String get mobileServerCopy => 'Kopiuj link';

  @override
  String get mobileServerCopied => 'Skopiowano link telefonu';

  @override
  String get mobileServerNoDeck =>
      'Utwórz lub zaimportuj talię przed uruchomieniem dostępu z telefonu.';

  @override
  String get mobileServerOpenDecks => 'Otwórz talie';

  @override
  String get mobileServerNoNetwork =>
      'Nie wykryto adresu LAN. Połącz się z Wi-Fi lub siecią Ethernet albo użyj lokalnego adresu tego komputera.';

  @override
  String get mobileServerReadOnly =>
      'Tylko do odczytu: ocenianie, edycja, tworzenie kart i ustawienia pozostają na komputerze.';

  @override
  String get mobileServerPwaHint =>
      'Na telefonie otwórz link i wybierz „Dodaj do ekranu głównego”. Pełne działanie offline wymaga HTTPS; przez zwykłe HTTP w sieci LAN przeglądarka może dodać tylko zwykły skrót.';

  @override
  String mobileServerError(String error) {
    return 'Nie udało się uruchomić serwera telefonu: $error';
  }

  @override
  String get mobileServerInterface => 'Interfejs sieciowy';

  @override
  String get mobileServerInterfaceHint =>
      'Wybierz adres Wi-Fi lub Ethernet, który telefon może osiągnąć, albo nasłuchuj na wszystkich interfejsach.';

  @override
  String get mobileServerInterfaceAny => 'Wszystkie interfejsy';

  @override
  String get mobileServerRecommended => 'Zalecany';

  @override
  String get mobileServerDiagnostics => 'Diagnostyka serwera';

  @override
  String mobileServerBindAddress(String address, int port) {
    return 'Nasłuchiwanie na $address:$port';
  }

  @override
  String get mobileServerPhoneCheck => 'Test z telefonu';

  @override
  String get mobileServerPhoneCheckHint =>
      'Otwórz ten adres w przeglądarce telefonu, aby sprawdzić, czy dociera do komputera:';

  @override
  String mobileServerRequestCount(int count) {
    return 'Otrzymane żądania: $count';
  }

  @override
  String mobileServerLastRequest(String time, String ip) {
    return 'Ostatnie żądanie: $time · $ip';
  }

  @override
  String get mobileServerNoRequests =>
      'Telefon nie połączył się jeszcze z serwerem. Jeśli link się nie otwiera, sprawdź listę poniżej.';

  @override
  String get mobileServerRefreshDiagnostics => 'Odśwież diagnostykę';

  @override
  String get mobileServerFirewallTitle => 'Zapora ogniowa';

  @override
  String mobileServerFirewallWarning(int port) {
    return 'Zapora może blokować port $port. Telefon nie połączy się, dopóki port nie zostanie dozwolony.';
  }

  @override
  String mobileServerFirewallUnreadable(int port) {
    return 'UFW jest włączony. Andillo nie może odczytać listy reguł, więc port $port może być zablokowany.';
  }

  @override
  String mobileServerFirewallAllowed(int port) {
    return 'UFW jest włączony, a port $port jest już dozwolony.';
  }

  @override
  String get mobileServerFirewallZeroRequests =>
      'Liczba żądań z telefonu nadal wynosi 0. Upewnij się, że telefon używa interfejsu, do którego faktycznie dociera.';

  @override
  String get mobileServerAllowPort => 'Dozwól port w zaporze';

  @override
  String mobileServerAllowingPort(int port) {
    return 'Dozwalanie portu $port…';
  }

  @override
  String mobileServerPortAllowed(int port) {
    return 'Port $port dozwolony';
  }

  @override
  String get mobileServerFirewallUnsupported =>
      'Pomocnik zapory jest dostępny tylko w systemie Linux.';

  @override
  String get mobileServerFirewallUfwMissing =>
      'Nie znaleziono UFW na tym komputerze.';

  @override
  String get mobileServerFirewallPkexecMissing =>
      'Nie znaleziono pkexec. Uruchom poniższe polecenie w terminalu.';

  @override
  String get mobileServerFirewallCancelled =>
      'Zmiana w zaporze została anulowana. Jeśli nie pojawiło się okno hasła, Cinnamon może nie mieć uruchomionego agenta polkit — użyj okna hasła lub przycisku terminala poniżej.';

  @override
  String get mobileServerFirewallNoAgent =>
      'Nie znaleziono agenta uwierzytelniania polkit. Cinnamon może go nie uruchamiać; użyj okna hasła lub przycisku terminala poniżej.';

  @override
  String get mobileServerFirewallPolkitHint =>
      'Jeśli nie pojawia się okno hasła, Cinnamon może nie mieć uruchomionego agenta polkit. Spróbuj okna hasła lub przycisku terminala poniżej.';

  @override
  String get mobileServerFirewallAskpassMissing =>
      'Nie znaleziono zenity ani kdialog. Uruchom poniższe polecenie ręcznie.';

  @override
  String get mobileServerUsePasswordDialog => 'Użyj okna hasła';

  @override
  String get mobileServerUsingPasswordDialog => 'Oczekiwanie na hasło…';

  @override
  String get mobileServerPasswordDialogHint =>
      'Otwiera graficzne okno hasła sudo (zenity lub kdialog).';

  @override
  String get mobileServerFirewallPasswordCancelled =>
      'Okno hasła zostało anulowane. Zapora nie została zmieniona.';

  @override
  String get mobileServerOpenTerminal => 'Otwórz terminal, aby dozwolić port';

  @override
  String get mobileServerOpeningTerminal => 'Otwieranie terminala…';

  @override
  String get mobileServerTerminalOpened =>
      'Terminal otwarty. Wpisz tam hasło, aby dozwolić port.';

  @override
  String get mobileServerTerminalError =>
      'Nie udało się otworzyć terminala. Uruchom poniższe polecenie ręcznie.';

  @override
  String mobileServerFirewallError(int port, String error) {
    return 'Nie udało się dozwolić portu $port: $error';
  }

  @override
  String get mobileServerManualCommand =>
      'Możesz też uruchomić to polecenie w terminalu:';

  @override
  String get mobileServerCopyCommand => 'Kopiuj polecenie';

  @override
  String get mobileServerCommandCopied => 'Skopiowano polecenie';

  @override
  String get mobileServerSharedSubnetHint =>
      'Dwa interfejsy są w tej samej podsieci. Telefon musi być w tej sieci LAN; używaj tylko adresu, do którego telefon faktycznie dociera.';

  @override
  String get mobileServerTroubleshooting => 'Telefon nie otwiera linku?';

  @override
  String get mobileServerTipSameNetwork =>
      'Użyj linku 192.168.x lub 10.x — nigdy 127.0.0.1 ani adresu Dockera 172.x.';

  @override
  String get mobileServerTipSameWifi =>
      'Telefon i komputer muszą być w tej samej sieci Wi-Fi/VLAN; sieci gości są często odizolowane.';

  @override
  String mobileServerTipFirewall(int port) {
    return 'Zezwól na port TCP $port w zaporze ogniowej komputera.';
  }

  @override
  String get mobileServerTipVpn =>
      'Wyłącz VPN lub izolację AP i spróbuj ponownie otworzyć link.';

  @override
  String get onboardingTitle => 'Skonfiguruj Andillo';

  @override
  String get onboardingSkipSetup => 'Pomiń konfigurację';

  @override
  String get onboardingBack => 'Wstecz';

  @override
  String get onboardingNext => 'Dalej';

  @override
  String get onboardingSkipStep => 'Pomiń ten krok';

  @override
  String get onboardingFinish => 'Zacznij naukę';

  @override
  String onboardingStepOf(int current, int total) {
    return 'Krok $current z $total';
  }

  @override
  String get onboardingOptional => 'Opcjonalne';

  @override
  String get onboardingLoading => 'Ładowanie…';

  @override
  String get onboardingWelcomeTitle => 'Witaj w Andillo';

  @override
  String get onboardingWelcomeBody =>
      'Andillo zamienia anime, które już oglądasz, w regularną naukę japońskiego. Ten krótki przewodnik przygotuje najważniejsze elementy. Każdy krok możesz pominąć i wrócić do niego później w Ustawieniach.';

  @override
  String get onboardingLoopTitle => 'Podstawowy cykl';

  @override
  String get onboardingLoopWatch => 'Oglądaj';

  @override
  String get onboardingLoopHover => 'Najedź na słowo';

  @override
  String get onboardingLoopMine => 'Twórz kartę';

  @override
  String get onboardingLoopReview => 'Powtarzaj';

  @override
  String get onboardingLanguageTitle => 'Wybierz język';

  @override
  String get onboardingLanguageBody =>
      'Interfejs i wyjaśnienia AI będą w tym języku. Japoński tekst, czytania i hasła słownikowe pozostaną po japońsku.';

  @override
  String get onboardingDictionaryTitle => 'Dodaj słownik';

  @override
  String get onboardingDictionaryBody =>
      'Zaimportuj słownik Yomitan w formacie ZIP, aby definicje pojawiały się po najechaniu na napisy. Kolejne słowniki możesz dodać później.';

  @override
  String get onboardingDictionaryImport => 'Importuj ZIP Yomitan';

  @override
  String get onboardingOpenDictionary => 'Otwórz słowniki';

  @override
  String onboardingDictionarySources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count słownika gotowe',
      many: '$count słowników gotowych',
      few: '$count słowniki gotowe',
      one: '1 słownik gotowy',
      zero: 'Nie zaimportowano jeszcze słowników',
    );
    return '$_temp0';
  }

  @override
  String get onboardingLibraryTitle => 'Dodaj swoje media';

  @override
  String get onboardingLibraryBody =>
      'Zaimportuj folder z odcinkami i japońskimi napisami albo dodaj serial z AniList. Możesz też zrobić to później w Bibliotece.';

  @override
  String get onboardingLibraryImportFolder => 'Importuj folder';

  @override
  String get onboardingLibraryAddShow => 'Dodaj serial';

  @override
  String onboardingLibraryShows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count serialu w bibliotece',
      many: '$count seriali w bibliotece',
      few: '$count seriale w bibliotece',
      one: '1 serial w bibliotece',
      zero: 'Brak seriali w bibliotece',
    );
    return '$_temp0';
  }

  @override
  String get onboardingAiTitle => 'Opcjonalny tutor AI';

  @override
  String get onboardingAiBody =>
      'Podłącz dostawcę zgodnego z OpenAI, aby otrzymywać wyjaśnienia, quizy i pomoc opartą na Twoich notatkach. AI jest opcjonalne, wysyła tylko tekst i można je skonfigurować później.';

  @override
  String get onboardingAiNotConfigured =>
      'Nie masz jeszcze profilu AI. Możesz pominąć ten krok.';

  @override
  String onboardingAiConfigured(String name) {
    return 'Aktywny profil: $name';
  }

  @override
  String get onboardingAiConfigure => 'Skonfiguruj AI';

  @override
  String get onboardingReadyTitle => 'Wszystko gotowe';

  @override
  String get onboardingReadyBody =>
      'Codzienny cykl wygląda tak: obejrzyj odcinek, najedź na nieznane słowa, dodaj zdanie jako kartę, a potem powtarzaj ją z FSRS.';

  @override
  String get onboardingReadyData => 'Gdzie są Twoje dane';

  @override
  String get onboardingDataFolder => 'Folder danych';

  @override
  String get onboardingBackupsFolder => 'Kopie zapasowe';

  @override
  String get onboardingSettingsHint =>
      'Język, odtwarzacz, SRS, AI i kopie zapasowe';

  @override
  String get onboardingReadyDataHint =>
      'Wszystko zostaje na tym urządzeniu. Kopię zapasową możesz utworzyć w Ustawienia → Dane.';

  @override
  String get settingsSetupGuide => 'Przewodnik konfiguracji';

  @override
  String get homeSetupHint =>
      'Pierwszy raz tutaj? Uruchom przewodnik, aby dodać słownik i pierwszy serial.';

  @override
  String get homeSetupAction => 'Rozpocznij konfigurację';

  @override
  String get librarySetupAction => 'Otwórz przewodnik';

  @override
  String get studyPlanTitle => 'Plan nauki na dziś';

  @override
  String studyPlanProgress(int reviewed, int goal) {
    return '$reviewed / $goal dziś';
  }

  @override
  String studyPlanRemaining(int newCount, int dueCount) {
    return '$newCount nowych · $dueCount do powtórki';
  }

  @override
  String get studyPlanDone => 'Cel dzienny osiągnięty';

  @override
  String get studyPlanStart => 'Rozpocznij powtórki';

  @override
  String get settingsDailyGoal => 'Cel dzienny';

  @override
  String get settingsDailyGoalNone => 'Bez celu';

  @override
  String get settingsDailyGoalCustom => 'Własny cel';

  @override
  String get settingsDailyGoalExplanation =>
      'Liczy nowe karty i powtórki odpowiedziane dziś. Limity tali nadal obowiązują; wygrywa mniejszy limit.';

  @override
  String get settingsEnforceDailyGoal => 'Zatrzymaj na celu dziennym';

  @override
  String get settingsEnforceDailyGoalBody =>
      'Po włączeniu sesja nie będzie zawierać więcej kart niż pozostały cel.';

  @override
  String get decksStateAll => 'Stan: wszystkie';

  @override
  String get decksStateNew => 'Nowe';

  @override
  String get decksStateLearning => 'W nauce';

  @override
  String get decksStateReview => 'Powtórki';

  @override
  String get decksMediaAll => 'Media: wszystkie';

  @override
  String get decksMediaWith => 'Z mediami';

  @override
  String get decksMediaWithout => 'Bez mediów';

  @override
  String get decksDueAll => 'Termin: dowolny';

  @override
  String get decksDueToday => 'Na dziś';

  @override
  String decksLeechWarning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trudnej karty wymaga uwagi',
      many: '$count trudnych kart wymaga uwagi',
      few: '$count trudne karty wymagają uwagi',
      one: '1 trudna karta wymaga uwagi',
    );
    return '$_temp0';
  }

  @override
  String get decksLeechBadge => 'Trudna';

  @override
  String get decksLeechSelect => 'Wybierz';

  @override
  String decksBulkSelected(int count) {
    return 'Wybrano: $count';
  }

  @override
  String get decksBulkTags => 'Tagi';

  @override
  String get decksBulkMove => 'Przenieś do talii…';

  @override
  String get decksMoveTitle => 'Przenieś do talii';

  @override
  String get decksMoveAction => 'Przenieś do talii';

  @override
  String get decksMoveCurrent => 'Bieżąca talia';

  @override
  String decksMoved(int count, String deck) {
    return 'Przeniesiono notatki: $count do $deck';
  }

  @override
  String get decksMoveUndone => 'Przenoszenie cofnięte';

  @override
  String get decksBulkSuspend => 'Wstrzymaj';

  @override
  String get decksBulkReset => 'Resetuj';

  @override
  String get decksBulkDelete => 'Usuń';

  @override
  String decksBulkDeleteConfirm(int count) {
    return 'Usunąć $count notatek i ich karty?';
  }

  @override
  String decksBulkDone(int count) {
    return 'Zaktualizowano notatki: $count';
  }

  @override
  String get decksTagsLabel => 'Tagi';

  @override
  String get decksTagsHint =>
      'Tagi oddzielone przecinkami, np. source::frieren, jlpt::n4';

  @override
  String get decksDuplicates => 'Duplikaty';

  @override
  String get decksDuplicatesTitle => 'Możliwe duplikaty';

  @override
  String get decksDuplicatesNone => 'Nie znaleziono dokładnych duplikatów.';

  @override
  String decksDuplicateCopies(int count) {
    return 'Kopie: $count';
  }

  @override
  String get decksMerge => 'Połącz';

  @override
  String decksMergeConfirm(int count, String expression) {
    return 'Połączyć $count duplikatów w notatkę „$expression”?';
  }

  @override
  String get decksMergeDone => 'Połączono duplikat.';

  @override
  String get decksNoNotesBody =>
      'Dodaj kartę z odtwarzacza albo otwórz przewodnik konfiguracji.';

  @override
  String get srsLeechThreshold => 'Próg trudnych kart (potknięcia)';

  @override
  String cardLeechWarning(int count) {
    return 'Ta karta została oblana $count razy. Wstrzymaj ją, zresetuj albo popraw notatkę.';
  }

  @override
  String get cardUnsuspend => 'Wznów';

  @override
  String get aiCostPreset => 'Preset kosztów';

  @override
  String get aiCustomInstruction => 'Własna instrukcja';

  @override
  String get aiCustomInstructionHint =>
      'Stosowana do każdego zapytania w tym profilu.';

  @override
  String get aiPromptCost => 'Koszt promptu / 1k';

  @override
  String get aiCompletionCost => 'Koszt odpowiedzi / 1k';

  @override
  String get aiPricingHint =>
      'Opcjonalne. Podaj ceny dostawcy, aby szacować koszt zapytania.';

  @override
  String get aiPromptPreset => 'Preset';

  @override
  String get aiPromptPresetNone => 'Bez presetu';

  @override
  String get aiPromptPresets => 'Presety promptów';

  @override
  String get aiPromptPresetAdd => 'Dodaj preset';

  @override
  String get aiPromptPresetName => 'Nazwa';

  @override
  String get aiPromptPresetInstruction => 'Instrukcja';

  @override
  String aiRelatedNotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count powiązanej notatki',
      many: '$count powiązanych notatek',
      few: '$count powiązane notatki',
      one: 'Użyto 1 powiązanej notatki',
      zero: 'Nie użyto lokalnych notatek',
    );
    return '$_temp0';
  }

  @override
  String get aiDraftAction => 'Szkic karty';

  @override
  String get aiDraftTitle => 'Szkic karty';

  @override
  String get aiDraftReview => 'Sprawdź szkic karty';

  @override
  String get aiDraftHint =>
      'Edytuj dowolne pole przed zapisem. Karta stanie się zwykłą notatką.';

  @override
  String get aiDraftDeck => 'Talia';

  @override
  String get aiDraftExpression => 'Wyrażenie';

  @override
  String get aiDraftReading => 'Czytanie';

  @override
  String get aiDraftSentence => 'Zdanie';

  @override
  String get aiDraftTranslation => 'Tłumaczenie';

  @override
  String get aiDraftDefinitions => 'Definicje (jedna na linię)';

  @override
  String get aiDraftNotes => 'Notatki';

  @override
  String get aiDraftSave => 'Zapisz kartę';

  @override
  String get aiDraftSaved => 'Karta zapisana.';

  @override
  String get aiDraftOpen => 'Sprawdź i edytuj';

  @override
  String get aiDraftConfirmHint =>
      'Nic nie zostanie zapisane przed potwierdzeniem.';

  @override
  String get ankiImport => 'Import Anki';

  @override
  String get ankiExport => 'Eksport Anki';

  @override
  String get ankiImportTitle => 'Importuj .apkg';

  @override
  String get ankiImportSelect => 'Wybierz paczkę Anki';

  @override
  String get ankiImportPreviewTitle => 'Podgląd importu';

  @override
  String ankiImportSummary(int notes, int cards, int media) {
    return '$notes notatek · $cards kart · $media odwołań do mediów';
  }

  @override
  String ankiImportNew(int count) {
    return 'Nowe notatki: $count';
  }

  @override
  String ankiImportDuplicates(int count) {
    return 'Istniejące notatki: $count';
  }

  @override
  String get ankiImportDuplicatePolicy => 'Istniejące notatki';

  @override
  String get ankiImportPolicySkip => 'Pomiń';

  @override
  String get ankiImportPolicyUpdate =>
      'Aktualizuj treść (zachowaj harmonogram)';

  @override
  String get ankiImportScheduling => 'Importuj stan harmonogramu (best effort)';

  @override
  String get ankiImportDecksLabel => 'Talie';

  @override
  String get ankiImportTagsLabel => 'Tagi';

  @override
  String get ankiImportWarnings => 'Ostrzeżenia';

  @override
  String get ankiImportUnsupported => 'Nieobsługiwane notatki';

  @override
  String get ankiImportConfirm => 'Importuj';

  @override
  String ankiImportDone(int imported, int updated, int skipped) {
    return 'Zaimportowano $imported, zaktualizowano $updated, pominięto $skipped.';
  }

  @override
  String ankiImportFailed(String error) {
    return 'Import nie powiódł się: $error';
  }

  @override
  String get ankiExportTitle => 'Eksportuj .apkg';

  @override
  String get ankiExportDeckLabel => 'Talia / poddrzewo';

  @override
  String get ankiExportChooseDestination => 'Zapisz paczkę Anki';

  @override
  String ankiExportDone(int notes, int cards, int media) {
    return 'Wyeksportowano $notes notatek ($cards kart), plików mediów: $media.';
  }

  @override
  String ankiExportFailed(String error) {
    return 'Eksport nie powiódł się: $error';
  }

  @override
  String get ankiExportNoDeck => 'Wybierz talię do eksportu';

  @override
  String get ankiImportMediaNote =>
      'Media z importowanych notatek są kopiowane do magazynu Andillo. Role audio/obraz są przypisywane automatycznie.';

  @override
  String get ankiExportLimitation =>
      'Każda karta Andillo jest eksportowana jako notatka Anki z modelem dla swojego typu. Harmonogram i historia powtórek są dołączane, gdy włączone.';

  @override
  String get settingsCheckIntegrity => 'Sprawdź integralność bazy';

  @override
  String get settingsIntegrityPassed => 'Baza danych jest poprawna';

  @override
  String settingsIntegrityFailed(String error) {
    return 'Problem z bazą: $error';
  }

  @override
  String get settingsExportDiagnostics => 'Eksportuj paczkę diagnostyczną';

  @override
  String settingsDiagnosticsExported(String path) {
    return 'Zapisano diagnostykę: $path';
  }

  @override
  String settingsDiagnosticsFailed(String error) {
    return 'Nie udało się wyeksportować diagnostyki: $error';
  }

  @override
  String get settingsCheckUpdates => 'Sprawdź aktualizacje';

  @override
  String settingsUpToDate(String version) {
    return 'Andillo $version jest aktualne';
  }

  @override
  String settingsUpdateAvailable(String version) {
    return 'Dostępne jest Andillo $version';
  }

  @override
  String settingsUpdateFailed(String error) {
    return 'Nie udało się sprawdzić aktualizacji: $error';
  }

  @override
  String get settingsOpenRelease => 'Otwórz stronę wydania';

  @override
  String settingsUpdateCurrent(String version) {
    return 'Bieżąca wersja: $version';
  }

  @override
  String get libraryGenerateSubtitles => 'Wygeneruj napisy (ASR)';

  @override
  String get asrNotInstalledTitle => 'Rozpoznawanie mowy nie jest gotowe';

  @override
  String asrNotInstalledBody(String reason) {
    return '$reason';
  }

  @override
  String get asrOpenSettings => 'Otwórz ustawienia napisów';

  @override
  String get asrConfirmTitle => 'Generuj napisy';

  @override
  String get asrConfirmBody =>
      'Andillo wyodrębni dźwięk i uruchomi lokalny model Whisper. Może to potrwać kilka minut i używać CPU/GPU. Plik wideo nie jest modyfikowany.';

  @override
  String get asrGenerate => 'Generuj';

  @override
  String get asrGenerating => 'Generowanie napisów…';

  @override
  String get asrCancelled => 'Generowanie napisów anulowane';

  @override
  String asrFailed(String error) {
    return 'Generowanie napisów nie powiodło się: $error';
  }

  @override
  String asrDone(int segments) {
    return 'Wygenerowano napisy: $segments linii';
  }

  @override
  String get asrSettingsTitle => 'Lokalne rozpoznawanie mowy';

  @override
  String get asrSettingsHint =>
      'Opcjonalnie: generuj japońskie napisy dla mediów bez napisów lokalnym whisper.cpp lub CLI OpenAI Whisper.';

  @override
  String get asrWhisperExecutable => 'Plik wykonywalny Whisper';

  @override
  String get asrWhisperModel => 'Plik modelu Whisper';

  @override
  String get asrChooseExecutable => 'Wybierz program';

  @override
  String get asrChooseModel => 'Wybierz model';

  @override
  String get asrDetect => 'Sprawdź instalację';

  @override
  String asrReady(String details) {
    return 'Gotowe: $details';
  }

  @override
  String asrMissing(String reason) {
    return 'Nie gotowe: $reason';
  }

  @override
  String get playerGenerateWhisper => 'Generuj napisy z Whisper';

  @override
  String get playerGenerateWhisperHint =>
      'Nie znaleziono napisów dla tego wideo. Możesz wygenerować je lokalnie za pomocą Whisper.';

  @override
  String get playerAsrChecking => 'Sprawdzanie instalacji Whisper…';

  @override
  String get playerAsrReplaceTitle => 'Wygenerowane napisy już istnieją';

  @override
  String get playerAsrReplaceBody =>
      'Zastąpić istniejącą wygenerowaną ścieżkę napisów czy ją zachować?';

  @override
  String get playerAsrReplace => 'Zastąp';

  @override
  String get playerAsrKeep => 'Zachowaj istniejące';

  @override
  String get playerSubtitlesGenerated => 'Napisy Whisper';

  @override
  String get commonClose => 'Zamknij';

  @override
  String get wordNotesTitle => 'Notatki do słowa';

  @override
  String wordNotesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notatki',
      one: '1 notatka',
      zero: 'Brak notatek',
    );
    return '$_temp0';
  }

  @override
  String get wordNotesAdd => 'Dodaj notatkę';

  @override
  String get wordNotesEdit => 'Edytuj notatkę';

  @override
  String get wordNotesDelete => 'Usuń notatkę';

  @override
  String get wordNotesDeleteConfirm => 'Usunąć tę notatkę do słowa?';

  @override
  String get wordNotesEmpty => 'Nie ma jeszcze notatek do tego słowa.';

  @override
  String get wordNotesTitleField => 'Tytuł (opcjonalnie)';

  @override
  String get wordNotesBody => 'Notatka (Markdown)';

  @override
  String get wordNotesPreview => 'Podgląd';

  @override
  String get wordNotesWrite => 'Pisz';

  @override
  String get wordNotesSave => 'Zapisz notatkę';

  @override
  String get wordNotesSaved => 'Notatka zapisana.';

  @override
  String get wordNotesDeleted => 'Notatka usunięta.';

  @override
  String get wordNotesBodyRequired => 'Treść notatki jest wymagana.';

  @override
  String get wordNotesManual => 'Ręczna';

  @override
  String get wordNotesAi => 'AI';

  @override
  String get wordNotesShowMore => 'Pokaż więcej';

  @override
  String get wordNotesShowLess => 'Pokaż mniej';

  @override
  String get wordNotesLocalHint =>
      'Notatki do słów są przechowywane lokalnie i trafiają do kopii zapasowych.';

  @override
  String get wordNotesGenerateAi => 'Wygeneruj notatkę AI';

  @override
  String get wordNotesGenerateAiTitle => 'Wygeneruj notatkę AI';

  @override
  String get wordNotesAiCategory => 'Kategoria';

  @override
  String get wordNotesAiCustomPrompt => 'Własne polecenie (opcjonalne)';

  @override
  String get wordNotesAiCustomPromptHint =>
      'Na przykład: dodaj skojarzenie lub wskazówkę dotyczącą akcentu.';

  @override
  String get wordNotesAiGenerate => 'Generuj';

  @override
  String get wordNotesAiInsert => 'Wstaw do notatki';

  @override
  String get wordNotesAiNoProfile =>
      'Nie skonfigurowano profilu AI. Dodaj profil w ustawieniach AI, aby generować notatki.';

  @override
  String get wordNotesAiOpenSettings => 'Otwórz ustawienia AI';

  @override
  String get wordNotesAiEmptyAnswer =>
      'AI zwróciło pustą odpowiedź. Spróbuj ponownie lub zmień polecenie.';

  @override
  String wordNotesAiFailed(String message) {
    return 'Nie udało się wygenerować notatki: $message';
  }

  @override
  String get wordNotesMarkdownHint =>
      'Markdown: Ctrl+B pogrubienie · Ctrl+I kursywa · Ctrl+Shift+X przekreślenie · Ctrl+K link · Ctrl+E kod · Ctrl+Shift+1/2/3 nagłówek · Ctrl+Shift+U lista';

  @override
  String get wordNotesSaveFromAi => 'Zapisz w notatkach do słowa';

  @override
  String get wordNotesSaveAiTitle => 'Zapisz odpowiedź AI';

  @override
  String get wordNotesNeedWord => 'Wybierz słowo przed zapisaniem notatki.';

  @override
  String get wordNotesDuplicateTitle => 'Notatka już istnieje';

  @override
  String get wordNotesDuplicateBody =>
      'Notatka AI dla tego słowa i akcji już istnieje. Zastąp ją, dopisz nową odpowiedź albo anuluj.';

  @override
  String get wordNotesReplace => 'Zastąp';

  @override
  String get wordNotesAppend => 'Dopisz';

  @override
  String get wordNotesAiSaved => 'Zapisano w notatkach do słowa.';

  @override
  String get wordNotesAiAppended => 'Dopisano do notatek do słowa.';

  @override
  String get wordNotesAiReplaced => 'Notatka do słowa zastąpiona.';

  @override
  String wordNotesAiContext(String action) {
    return 'Akcja AI: $action';
  }

  @override
  String get aiShiftRightClickHint =>
      'Shift + prawy przycisk myszy na słowie uruchamia bieżącą akcję AI.';

  @override
  String get aiShiftRightClickDirectHint =>
      'Wskazówka: Shift + prawy przycisk myszy (PPM) na słowie w napisach uruchamia bezpośrednio aktualnie wybraną akcję AI.';

  @override
  String get playerShortcutAiWord =>
      'Uruchom bieżącą akcję AI dla słowa (Shift + prawy przycisk)';

  @override
  String get aiDraftMedia => 'Media';

  @override
  String get aiDraftMediaAudio => 'Klip audio';

  @override
  String get aiDraftMediaImage => 'Obraz';

  @override
  String get aiDraftMediaVideo => 'Klip wideo';

  @override
  String get aiDraftMediaUnavailable =>
      'Generowanie mediów wymaga aktywnego źródła odtwarzania. Szkic zostanie zapisany tylko jako tekst.';

  @override
  String aiDraftMediaSummary(String items) {
    return 'Zostanie wygenerowane: $items';
  }

  @override
  String get aiDraftMediaNone =>
      'Tylko tekst — media nie zostaną wygenerowane.';

  @override
  String aiDraftSource(String source) {
    return 'Źródło: $source';
  }

  @override
  String get aiDraftMediaQueued =>
      'Karta zapisana; generowanie mediów w kolejce.';

  @override
  String get settingsBackgroundTitle => 'Tło aplikacji';

  @override
  String get settingsBackgroundDesc =>
      'Wybierz, co jest rysowane za każdym ekranem, i dostosuj, jak mocno je widać.';

  @override
  String get settingsBackgroundSource => 'Źródło';

  @override
  String get settingsBackgroundSourceMirror => 'Kolaż banerów';

  @override
  String get settingsBackgroundSourceCustom => 'Obraz lokalny';

  @override
  String get settingsBackgroundSourceUrl => 'URL obrazu';

  @override
  String get settingsBackgroundSourceLibrary => 'Z biblioteki';

  @override
  String get settingsBackgroundChooseFile => 'Wybierz obraz…';

  @override
  String get settingsBackgroundUrlLabel => 'URL obrazu';

  @override
  String get settingsBackgroundDownload => 'Pobierz';

  @override
  String get settingsBackgroundDownloading => 'Pobieranie…';

  @override
  String settingsBackgroundDownloadProgress(int percent) {
    return 'Pobieranie… $percent%';
  }

  @override
  String get settingsBackgroundDownloadDone => 'Zapisano obraz tła.';

  @override
  String get settingsBackgroundLibraryShow => 'Serial';

  @override
  String get settingsBackgroundLibraryEmpty => 'Twoja biblioteka jest pusta.';

  @override
  String get settingsBackgroundLibraryBanner => 'Używam baneru serialu.';

  @override
  String get settingsBackgroundLibraryCover => 'Używam okładki serialu.';

  @override
  String get settingsBackgroundLibraryAnilist => 'Używam baneru z AniList.';

  @override
  String get settingsBackgroundLibraryMissing =>
      'Ten serial nie ma dostępnego obrazu.';

  @override
  String get settingsBackgroundNoImage => 'Nie wybrano jeszcze obrazu.';

  @override
  String get settingsBackgroundMissingImage =>
      'Wybrany obraz nie istnieje. Wyświetlam domyślny gradient.';

  @override
  String get settingsBackgroundZoom => 'Powiększenie';

  @override
  String get settingsBackgroundHorizontal => 'Pozycja pozioma';

  @override
  String get settingsBackgroundVertical => 'Pozycja pionowa';

  @override
  String get settingsBackgroundDim => 'Przyciemnienie';

  @override
  String get settingsBackgroundBlur => 'Rozmycie';

  @override
  String get settingsBackgroundReset => 'Resetuj tło';

  @override
  String get settingsBackgroundResetDone => 'Zresetowano ustawienia tła.';

  @override
  String get settingsBackgroundUnsupported =>
      'Nieobsługiwany format obrazu. Wybierz plik JPG, PNG lub WebP.';

  @override
  String get settingsBackgroundUnreadable =>
      'Nie można odczytać tego obrazu. Wybierz inny plik.';

  @override
  String get settingsBackgroundInvalidUrl =>
      'Podaj poprawny adres URL obrazu (http/https).';

  @override
  String get settingsBackgroundDownloadFailed =>
      'Nie udało się pobrać tego obrazu.';

  @override
  String get settingsBackgroundTooLarge => 'Ten obraz jest większy niż 20 MB.';

  @override
  String get settingsBackgroundMissingFile => 'Wybrany plik już nie istnieje.';

  @override
  String get settingsBackgroundPreview => 'Podgląd';

  @override
  String get settingsBackgroundMirror => 'Efekt lustra';

  @override
  String get settingsBackgroundMirrorDesc =>
      'Odwraca co drugi rząd pionowo, jak w kolażu banerów.';

  @override
  String get settingsBackgroundPlaylistTitle => 'Playlista tła';

  @override
  String get settingsBackgroundPlaylistDesc =>
      'Automatycznie zmieniaj kilka zapisanych teł, gdy aplikacja jest otwarta.';

  @override
  String get settingsBackgroundPlaylistAdd => 'Dodaj bieżące tło';

  @override
  String get settingsBackgroundPlaylistEmpty =>
      'Playlista tła jest jeszcze pusta.';

  @override
  String get settingsBackgroundPlaylistRemove => 'Usuń z playlisty';

  @override
  String get settingsBackgroundPlaylistDuplicate =>
      'To tło jest już w playliście.';

  @override
  String get settingsBackgroundPlaylistAdded => 'Dodano do playlisty tła.';

  @override
  String get settingsBackgroundPlaylistRemoved => 'Usunięto z playlisty tła.';

  @override
  String get settingsBackgroundPlaylistUpdateFailed =>
      'Nie udało się zaktualizować playlisty tła.';

  @override
  String get settingsBackgroundPlaylistNeedImage =>
      'Najpierw ustaw pojedynczy obraz tła.';

  @override
  String get settingsBackgroundPlaylistSourceCustom => 'Plik lokalny';

  @override
  String get settingsBackgroundPlaylistSourceUrl => 'URL obrazu';

  @override
  String get settingsBackgroundPlaylistSourceLibrary => 'Biblioteka';

  @override
  String get settingsBackgroundPlaylistSourceAniList => 'AniList';

  @override
  String get settingsBackgroundPlaylistRotate => 'Zmieniaj automatycznie';

  @override
  String get settingsBackgroundPlaylistRotateDesc =>
      'Zmienia tło w wybranym odstępie czasu.';

  @override
  String get settingsBackgroundPlaylistNeedTwo =>
      'Dodaj co najmniej dwa dostępne tła, aby włączyć zmianę.';

  @override
  String settingsBackgroundRotationEvery(String interval) {
    return 'Zmień co $interval';
  }

  @override
  String get settingsBackgroundAniListTitle => 'Szukaj banera w AniList';

  @override
  String get settingsBackgroundAniListDesc =>
      'Znajdź baner anime po tytule, a potem ustaw go jako tło lub dodaj do playlisty.';

  @override
  String get settingsBackgroundAniListQuery => 'Tytuł anime';

  @override
  String get settingsBackgroundAniListSearch => 'Szukaj';

  @override
  String get settingsBackgroundAniListEmpty => 'Nie znaleziono banerów.';

  @override
  String get settingsBackgroundAniListFailed =>
      'Wyszukiwanie w AniList nie powiodło się. Sprawdź połączenie i spróbuj ponownie.';

  @override
  String get settingsBackgroundAniListNoBanner => 'Ten wynik nie ma banera.';

  @override
  String get settingsBackgroundAniListSet => 'Ustaw jako tło';

  @override
  String get settingsBackgroundAniListAdd => 'Dodaj do playlisty';

  @override
  String get settingsBackgroundAniListSetDone =>
      'Ustawiono baner AniList jako tło.';

  @override
  String get settingsBackgroundAniListAdded =>
      'Dodano baner AniList do playlisty.';

  @override
  String get settingsBackgroundAniListDownloadFailed =>
      'Nie udało się pobrać banera z AniList.';

  @override
  String get libraryScript => 'Scenariusz';

  @override
  String get scriptTitle => 'Scenariusz';

  @override
  String get scriptNoSubtitlesTitle => 'Brak napisów dla tego odcinka';

  @override
  String get scriptNoSubtitlesBody =>
      'Wygeneruj napisy w odtwarzaczu, a potem wróć tutaj, aby czytać scenariusz, oznaczać słowa i tworzyć karty.';

  @override
  String get scriptGenerateSubtitles => 'Wygeneruj napisy w odtwarzaczu';

  @override
  String get scriptOpenPlayer => 'Otwórz odtwarzacz';

  @override
  String get scriptAllLines => 'Wszystkie linie';

  @override
  String get scriptUnknownOnly => 'Nieznane słowa';

  @override
  String get scriptNotMined => 'Niewydobyte';

  @override
  String get scriptAnalyzing => 'Analizowanie słów…';

  @override
  String get scriptEmptyFilter => 'Żadna linia nie pasuje do tego filtra.';

  @override
  String get scriptAutoScroll => 'Automatyczne przewijanie';

  @override
  String get scriptMarkKnown => 'Oznacz słowa jako znane';

  @override
  String get scriptMarkedKnown => 'Oznaczono słowa jako znane';

  @override
  String get scriptMineWord => 'Wydobądź słowo';

  @override
  String get scriptCopyLine => 'Kopiuj linię';

  @override
  String get scriptCopied => 'Skopiowano linię';

  @override
  String get scriptPreviousEpisode => 'Poprzedni odcinek';

  @override
  String get scriptNextEpisode => 'Następny odcinek';

  @override
  String get scriptTrack => 'Ścieżka';

  @override
  String get scriptVideoMissing => 'Nie znaleziono pliku wideo';

  @override
  String get scriptAudioOnly => 'Tylko dźwięk';

  @override
  String get scriptKeyboardHint =>
      'Spacja: odtwarzanie/pauza · ↑/↓: poprzednia/następna linia · Shift+najedź: słownik';

  @override
  String get scriptMined => 'Wydobyte';

  @override
  String get youtubeImportTitle => 'Import z YouTube';

  @override
  String get youtubeSearchTitle => 'Szukaj w YouTube';

  @override
  String get youtubeBinaryPath => 'Plik yt-dlp';

  @override
  String get youtubeBinaryHint =>
      'Wykryj automatycznie (PATH lub ANDILLO_YTDLP)';

  @override
  String get youtubeChooseBinary => 'Wybierz…';

  @override
  String get youtubeSearchHint => 'Szukaj japońskich filmów…';

  @override
  String get youtubeSearchAction => 'Szukaj';

  @override
  String get youtubeJapaneseOnly => 'Tylko japońskie';

  @override
  String get youtubeSearching => 'Szukam w YouTube…';

  @override
  String get youtubeNoResults => 'Nie znaleziono filmów.';

  @override
  String get youtubeNoJapaneseResults =>
      'Brak japońskich wyników. Wyłącz „Tylko japońskie”, aby zobaczyć wszystkie.';

  @override
  String get youtubePasteUrl => 'Wklej adres YouTube';

  @override
  String get youtubeUrlHint => 'https://www.youtube.com/watch?v=…';

  @override
  String get youtubeImportUrl => 'Importuj adres';

  @override
  String get youtubeImport => 'Importuj';

  @override
  String get youtubeImporting => 'Importowanie…';

  @override
  String get youtubeJapaneseBadge => 'Japoński';

  @override
  String get youtubeUnknownChannel => 'Nieznany kanał';

  @override
  String get youtubeNotInstalledTitle => 'Brak yt-dlp';

  @override
  String youtubeNotInstalledBody(String reason) {
    return '$reason\n\nZainstaluj yt-dlp, aby wyszukiwać i pobierać filmy z YouTube.';
  }

  @override
  String youtubeSearchFailed(String error) {
    return 'Wyszukiwanie nie powiodło się: $error';
  }

  @override
  String youtubeImportFailed(String error) {
    return 'Import nie powiódł się: $error';
  }

  @override
  String get youtubeImportCancelled =>
      'Anulowano import. Żaden niekompletny plik nie został dodany.';

  @override
  String get youtubeDownloading => 'Pobieranie…';

  @override
  String get youtubeProcessing => 'Przetwarzanie pobranego pliku…';

  @override
  String get youtubeRegistering => 'Dodawanie do biblioteki…';

  @override
  String youtubeDownloadPercent(String percent) {
    return 'Pobieranie… $percent%';
  }

  @override
  String get youtubeImportedTitle => 'Zaimportowano film';

  @override
  String get youtubeImportedBody => 'Dodano do biblioteki.';

  @override
  String get youtubeCaptionsImported =>
      'Zaimportowano japońskie napisy z YouTube.';

  @override
  String get youtubeCaptionsMissing =>
      'Nie znaleziono japońskich napisów. Wygeneruj je lokalnie w Whisper.';

  @override
  String get youtubeGenerateSubtitles => 'Wygeneruj japońskie napisy';

  @override
  String get youtubeNotNow => 'Nie teraz';

  @override
  String get youtubeDone => 'Gotowe';

  @override
  String get youtubeImportAnother => 'Importuj kolejny';

  @override
  String get youtubeUrlLookup => 'Sprawdzam adres…';

  @override
  String get youtubeInvalidUrlTitle => 'Nieprawidłowy adres';

  @override
  String get youtubeSubtitlesReady => 'Japońskie napisy są gotowe.';

  @override
  String get navProgress => 'Postępy';

  @override
  String get progressTitle => 'Twoje postępy';

  @override
  String get progressTabAchievements => 'Osiągnięcia';

  @override
  String get progressTabWallet => 'Portfel';

  @override
  String get progressTabGallery => 'Galeria maskotki';

  @override
  String get progressTabShop => 'Sklep';

  @override
  String get progressCoinsLabel => 'Monety';

  @override
  String progressCoinsBalance(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count monety',
      many: '$count monet',
      few: '$count monety',
      one: '1 moneta',
      zero: 'Brak monet',
    );
    return '$_temp0';
  }

  @override
  String progressUnlockedCount(int unlocked, int total) {
    return '$unlocked z $total odblokowanych';
  }

  @override
  String get progressEmptyAchievements =>
      'Brak osiągnięć — ukończ pierwszą powtórkę.';

  @override
  String get progressLocked => 'Zablokowane';

  @override
  String get progressUnlocked => 'Odblokowane';

  @override
  String progressAchievementProgress(int current, int target) {
    return '$current / $target';
  }

  @override
  String get progressUnlockToastTitle => 'Osiągnięcie odblokowane';

  @override
  String progressUnlockToastBody(String title, int coins) {
    return '$title · +$coins monet';
  }

  @override
  String get progressWalletRecent => 'Ostatnie monety';

  @override
  String get progressWalletEmpty =>
      'Nie masz jeszcze monet. Osiągnij dzienny cel, aby je zdobyć.';

  @override
  String get progressWalletReasonDailyGoal => 'Cel dzienny';

  @override
  String get progressWalletReasonReview => 'Powtórki';

  @override
  String get progressWalletReasonAchievement => 'Bonus za osiągnięcie';

  @override
  String get progressWalletReasonPurchase => 'Zakup w sklepie';

  @override
  String get progressWalletReasonBonus => 'Bonus';

  @override
  String get progressGalleryEquipped => 'Założone';

  @override
  String progressGalleryLockedCondition(int price) {
    return 'Odblokuj w sklepie za $price monet';
  }

  @override
  String get progressShopBuy => 'Kup';

  @override
  String progressShopBuyFor(int price) {
    return 'Kup za $price monet';
  }

  @override
  String get progressShopOwned => 'Posiadane';

  @override
  String get progressShopEquip => 'Załóż';

  @override
  String get progressShopEquipped => 'Założone';

  @override
  String get progressShopConfirmTitle => 'Kupić ten przedmiot?';

  @override
  String progressShopConfirmBody(String title, int price) {
    return '$title za $price monet.';
  }

  @override
  String get progressShopConfirmBuy => 'Kup';

  @override
  String get progressShopCancel => 'Anuluj';

  @override
  String get progressShopInsufficient => 'Za mało monet.';

  @override
  String get progressShopPurchased => 'Kupione i dodane do kolekcji.';

  @override
  String get progressShopAlreadyOwned => 'Masz już ten przedmiot.';

  @override
  String get progressShopNotFound => 'Ten przedmiot nie jest już dostępny.';

  @override
  String progressShopEquippedToast(String title) {
    return 'Założono: $title.';
  }

  @override
  String get progressShopFree => 'Bezpłatne';

  @override
  String progressShopPrice(int price) {
    return '$price monet';
  }

  @override
  String get progressShopSupportNote =>
      'Monety zdobywasz, ucząc się. Tylko kosmetyki — bez pay-to-win.';

  @override
  String get progressKindMascot => 'Maskotka';

  @override
  String get progressKindBackground => 'Tło';

  @override
  String get progressKindFrame => 'Rama';

  @override
  String get progressCategoryStart => 'Pierwsze kroki';

  @override
  String get progressCategoryDiscipline => 'Dyscyplina';

  @override
  String get progressCategoryReview => 'Powtórki';

  @override
  String get progressCategoryMining => 'Wydobywanie';

  @override
  String get progressCategoryLexicon => 'Słownictwo';

  @override
  String get progressCategoryImmersion => 'Immersja';

  @override
  String get progressCategoryComeback => 'Powrót';

  @override
  String get progressCategoryCollection => 'Kolekcja';

  @override
  String get achievementFirstStepsTitle => 'Pierwsze kroki';

  @override
  String get achievementFirstStepsDesc =>
      'Utwórz pierwszą kartę i rozpocznij swoją podróż.';

  @override
  String get achievementDailyGoalOneTitle => 'Codzienny nawyk';

  @override
  String get achievementDailyGoalOneDesc =>
      'Osiągnij dzienny cel powtórek raz.';

  @override
  String get achievementDailyGoalSevenTitle => 'Codzienna dyscyplina';

  @override
  String get achievementDailyGoalSevenDesc =>
      'Osiągnij dzienny cel powtórek 7 razy.';

  @override
  String get achievementDailyGoalThirtyTitle => 'Nieprzerwana rutyna';

  @override
  String get achievementDailyGoalThirtyDesc =>
      'Osiągnij dzienny cel powtórek 30 razy.';

  @override
  String get achievementStreakSevenTitle => 'Tygodniowa seria';

  @override
  String get achievementStreakSevenDesc => 'Ucz się 7 dni z rzędu.';

  @override
  String get achievementStreakThirtyTitle => 'Miesięczna seria';

  @override
  String get achievementStreakThirtyDesc => 'Ucz się 30 dni z rzędu.';

  @override
  String get achievementReviewsHundredTitle => 'Sto powtórek';

  @override
  String get achievementReviewsHundredDesc => 'Odpowiedz na 100 powtórek.';

  @override
  String get achievementReviewsThousandTitle => 'Tysiąc powtórek';

  @override
  String get achievementReviewsThousandDesc => 'Odpowiedz na 1000 powtórek.';

  @override
  String get achievementReviewsFiveThousandTitle => 'Pięć tysięcy powtórek';

  @override
  String get achievementReviewsFiveThousandDesc =>
      'Odpowiedz na 5000 powtórek.';

  @override
  String get achievementMinerOneTitle => 'Pierwsze wydobycie';

  @override
  String get achievementMinerOneDesc => 'Utwórz pierwszą wydobytą kartę.';

  @override
  String get achievementMinerHundredTitle => 'Górnik';

  @override
  String get achievementMinerHundredDesc => 'Utwórz 100 wydobytych kart.';

  @override
  String get achievementMinerFiveHundredTitle => 'Głęboki górnik';

  @override
  String get achievementMinerFiveHundredDesc => 'Utwórz 500 wydobytych kart.';

  @override
  String get achievementLexiconHundredTitle => 'Rosnące słownictwo';

  @override
  String get achievementLexiconHundredDesc => 'Oznacz 100 słów jako znane.';

  @override
  String get achievementLexiconFiveHundredTitle => 'Kolekcjoner słów';

  @override
  String get achievementLexiconFiveHundredDesc => 'Oznacz 500 słów jako znane.';

  @override
  String get achievementImmersionOneTitle => 'Pierwszy odcinek';

  @override
  String get achievementImmersionOneDesc =>
      'Ukończ oglądanie pierwszego odcinka.';

  @override
  String get achievementImmersionTenTitle => 'Dziesięć odcinków';

  @override
  String get achievementImmersionTenDesc => 'Ukończ oglądanie 10 odcinków.';

  @override
  String get achievementComebackTitle => 'Powrót';

  @override
  String get achievementComebackDesc => 'Wróć po długiej przerwie.';

  @override
  String get achievementCollectorThreeTitle => 'Przyjaciel krokodyla';

  @override
  String get achievementCollectorThreeDesc => 'Odblokuj 3 obrazki maskotki.';

  @override
  String get achievementPerfectSessionTitle => 'Idealna sesja';

  @override
  String get achievementPerfectSessionDesc =>
      'Ukończ sesję powtórek z retencją co najmniej 90%.';

  @override
  String get shopItemDefaultMascotTitle => 'Krokodyl';

  @override
  String get shopItemDefaultMascotDesc => 'Klasyczna maskotka Andillo.';

  @override
  String get shopItemCrocBuddyTitle => 'Kolega krokodyl';

  @override
  String get shopItemCrocBuddyDesc => 'Przyjazny mały towarzysz krokodyl.';

  @override
  String get shopItemHappyStarTitle => 'Radosna gwiazdka';

  @override
  String get shopItemHappyStarDesc => 'Krokodyl świętujący z iskierkami.';

  @override
  String get shopItemLovePlushTitle => 'Przytulanka';

  @override
  String get shopItemLovePlushDesc => 'Ciepły uścisk za Twoje postępy.';

  @override
  String get shopItemApprovalShadesTitle => 'Fajne okulary';

  @override
  String get shopItemApprovalShadesDesc =>
      'Aprobata w okularach i z kciukiem w górę.';

  @override
  String get shopItemShyPeekTitle => 'Nieśmiała zerka';

  @override
  String get shopItemShyPeekDesc => 'Nieśmiały krokodyl wyglądający z kaptura.';

  @override
  String get shopItemSleepyYawnTitle => 'Śpiący krokodyl';

  @override
  String get shopItemSleepyYawnDesc =>
      'Przytulna, ziewająca maskotka na dni odpoczynku.';

  @override
  String get shopItemCrocFrameTitle => 'Złota rama';

  @override
  String get shopItemCrocFrameDesc =>
      'Złota rama dla Twojej ulubionej maskotki.';

  @override
  String get jlptTitle => 'JLPT';

  @override
  String get jlptSubtitle => 'Pokrycie słownictwa JLPT i ćwiczenie egzaminu';

  @override
  String get jlptShow => 'Cała seria';

  @override
  String get jlptEpisode => 'Odcinek';

  @override
  String get jlptRefresh => 'Odśwież analizę';

  @override
  String get jlptAnalyzingTitle => 'Analizuję słownictwo';

  @override
  String get jlptAnalyzingPreparing => 'Przygotowuję słownik…';

  @override
  String jlptAnalyzing(String label) {
    return 'Analizuję $label…';
  }

  @override
  String get jlptErrorTitle => 'Analiza JLPT nie powiodła się';

  @override
  String get jlptNoSubtitlesTitle => 'Brak japońskich napisów';

  @override
  String get jlptNoSubtitlesBody =>
      'Najpierw wygeneruj lub zaimportuj japońską ścieżkę napisów, a potem odśwież analizę.';

  @override
  String get jlptDifficultyBeginner => 'Początkujący';

  @override
  String get jlptDifficultyEasy => 'Łatwy';

  @override
  String get jlptDifficultyModerate => 'Średni';

  @override
  String get jlptDifficultyHard => 'Trudny';

  @override
  String get jlptDifficultyExpert => 'Ekspert';

  @override
  String jlptKnownCoverage(int known, int total) {
    return 'Znasz $known z $total słów';
  }

  @override
  String get jlptUniqueWords => 'Unikalne słowa';

  @override
  String get jlptOccurrences => 'Wystąpienia';

  @override
  String get jlptEpisodesAnalyzed => 'Przeanalizowane odcinki';

  @override
  String get jlptLevelBreakdown => 'Słownictwo według poziomu JLPT';

  @override
  String jlptKnownCount(int known, int total) {
    return '$known/$total znanych';
  }

  @override
  String jlptShare(int percent) {
    return '$percent% słownictwa';
  }

  @override
  String get jlptUnclassified => 'Niesklasyfikowane';

  @override
  String get jlptUnclassifiedShort => '?';

  @override
  String get jlptWordsTitle => 'Słowa';

  @override
  String get jlptFilterAll => 'Wszystkie';

  @override
  String get jlptFilterKnown => 'Znane';

  @override
  String get jlptFilterUnknown => 'Nieznane';

  @override
  String get jlptSearchHint => 'Szukaj słów…';

  @override
  String get jlptNoWords => 'Brak słów dla tych filtrów.';

  @override
  String get jlptGenerateExam => 'Wygeneruj egzamin JLPT';

  @override
  String get jlptExamSetupTitle => 'Generuj egzamin';

  @override
  String get jlptExamLevel => 'Poziom JLPT';

  @override
  String get jlptExamCount => 'Liczba pytań';

  @override
  String get jlptExamTypes => 'Rodzaje zadań';

  @override
  String get jlptExamTypeMeaning => 'Znaczenie';

  @override
  String get jlptExamTypeReading => 'Czytanie';

  @override
  String get jlptExamTypeCloze => 'Uzupełnij lukę';

  @override
  String get jlptExamStart => 'Rozpocznij egzamin';

  @override
  String jlptExamTitle(String level) {
    return 'Egzamin JLPT $level';
  }

  @override
  String get jlptExamLoading => 'Buduję egzamin…';

  @override
  String get jlptExamEmptyTitle => 'Za mało słownictwa';

  @override
  String jlptExamQuestionProgress(int current, int total) {
    return 'Pytanie $current / $total';
  }

  @override
  String get jlptExamMeaningPrompt => 'Co znaczy to słowo?';

  @override
  String get jlptExamReadingPrompt => 'Jak czyta się to słowo?';

  @override
  String get jlptExamClozePrompt => 'Wybierz brakujące słowo.';

  @override
  String get jlptExamCorrect => 'Dobrze';

  @override
  String jlptExamWrong(String answer) {
    return 'Poprawna odpowiedź: $answer';
  }

  @override
  String get jlptExamNext => 'Dalej';

  @override
  String get jlptExamFinish => 'Pokaż wynik';

  @override
  String get jlptExamSummary => 'Podsumowanie egzaminu';

  @override
  String jlptExamScore(int score, int total) {
    return '$score / $total';
  }

  @override
  String jlptExamScorePercent(int percent) {
    return '$percent% poprawnych';
  }

  @override
  String get jlptExamMissed => 'Słowa do powtórki';

  @override
  String get jlptExamRetry => 'Spróbuj ponownie';

  @override
  String get jlptExamClose => 'Wróć do JLPT';

  @override
  String get quizTitle => 'Sprawdzian';

  @override
  String get quizSubtitle =>
      'Sprawdź, co rozumiesz z odcinka, na krótkich klipach wideo';

  @override
  String get quizNewTitle => 'Nowy sprawdzian';

  @override
  String get quizNewDescription =>
      'Wybierz poziomy JLPT, liczbę pytań i rodzaje zadań. Krótkie klipy wideo zostaną wycięte z tego odcinka.';

  @override
  String get quizLevelsLabel => 'Poziomy trudności';

  @override
  String get quizLevelsHint => 'Możesz połączyć kilka poziomów, np. N5 i N4.';

  @override
  String get quizLevelsRequired => 'Wybierz co najmniej jeden poziom.';

  @override
  String get quizCountLabel => 'Liczba pytań';

  @override
  String get quizTypesLabel => 'Rodzaje pytań';

  @override
  String get quizTypesRequired => 'Wybierz co najmniej jeden typ zadania.';

  @override
  String get quizTypesSelectAll => 'Wszystkie';

  @override
  String get quizGenerate => 'Generuj nowy sprawdzian';

  @override
  String get quizGenerateAgain => 'Generuj nowy';

  @override
  String get quizGeneratingTitle => 'Przygotowuję sprawdzian…';

  @override
  String get quizGeneratingPreparing => 'Wczytuję odcinek i napisy…';

  @override
  String get quizGeneratingQuestions => 'Układam pytania i odpowiedzi…';

  @override
  String quizGeneratingClips(int current, int total) {
    return 'Wycinam klip $current z $total…';
  }

  @override
  String get quizGeneratingSaving => 'Zapisuję sprawdzian…';

  @override
  String get quizErrorTitle => 'Nie udało się wygenerować sprawdzianu';

  @override
  String get quizErrorInvalidConfig =>
      'Nieprawidłowa konfiguracja sprawdzianu.';

  @override
  String get quizErrorEpisodeNotFound => 'Nie znaleziono odcinka.';

  @override
  String get quizErrorMissingVideo =>
      'Plik wideo odcinka jest niedostępny. Napraw ścieżkę odcinka w bibliotece.';

  @override
  String get quizErrorNoSubtitles =>
      'Ten odcinek nie ma japońskich napisów. Dodaj napisy, aby wygenerować sprawdzian.';

  @override
  String get quizErrorNoDictionary =>
      'Zaimportuj i włącz słownik, aby generować pytania.';

  @override
  String get quizErrorNoMatchingWords =>
      'W tym odcinku nie ma słów z wybranych poziomów JLPT. Spróbuj wybrać inne poziomy.';

  @override
  String get quizErrorNoQuestions =>
      'Z dostępnych klipów nie udało się ułożyć pytań. Spróbuj wybrać więcej typów zadań lub inne poziomy.';

  @override
  String get quizErrorClipFailed =>
      'Nie udało się wyciąć klipu wideo. Sprawdź ffmpeg i plik odcinka.';

  @override
  String quizErrorUnknown(String details) {
    return 'Wystąpił nieoczekiwany błąd: $details';
  }

  @override
  String get quizTypeMultipleChoice => 'ABCD: znaczenie słowa';

  @override
  String get quizTypeFreeMeaning => 'Napisz, o co chodzi';

  @override
  String get quizTypeTranslation => 'Podaj tłumaczenie';

  @override
  String get quizTypeKanjiMeaning => 'Co znaczy kanji';

  @override
  String get quizTypeListeningChoice => 'Co usłyszałeś';

  @override
  String get quizTypeReadingChoice => 'Jak się czyta';

  @override
  String get quizTypeClozeChoice => 'Uzupełnij lukę';

  @override
  String get quizTypeTrueFalse => 'Prawda / fałsz';

  @override
  String get quizHistoryTitle => 'Zapisane sprawdziany';

  @override
  String get quizHistoryLoading => 'Wczytuję zapisane sprawdziany…';

  @override
  String get quizHistoryEmpty =>
      'Nie masz jeszcze zapisanych sprawdzianów dla tego odcinka.';

  @override
  String get quizHistoryLoadError =>
      'Nie udało się wczytać zapisanych sprawdzianów.';

  @override
  String quizHistoryAttempts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count podejścia',
      many: '$count podejść',
      few: '$count podejścia',
      one: '1 podejście',
      zero: 'Brak podejść',
    );
    return '$_temp0';
  }

  @override
  String quizHistoryBest(int percent) {
    return 'Najlepszy wynik: $percent%';
  }

  @override
  String quizHistoryLast(int score, int total) {
    return 'Ostatni wynik: $score / $total';
  }

  @override
  String quizHistoryQuestions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pytań',
      many: '$count pytań',
      few: '$count pytania',
      one: '1 pytanie',
    );
    return '$_temp0';
  }

  @override
  String get quizHistoryReplay => 'Rozwiąż ponownie';

  @override
  String get quizHistoryNew => 'Nowy';

  @override
  String get quizHistoryResults => 'Wyniki';

  @override
  String get quizHistoryDelete => 'Usuń sprawdzian';

  @override
  String get quizHistoryDeleteConfirm =>
      'Usunąć ten sprawdzian razem z klipami i zapisanymi wynikami?';

  @override
  String quizHistoryCreatedAt(String date) {
    return 'Utworzono $date';
  }

  @override
  String get quizHistoryNoAttempts => 'Brak ukończonych podejść';

  @override
  String get quizAttemptsTitle => 'Wyniki sprawdzianu';

  @override
  String get quizAttemptsEmpty =>
      'Ten sprawdzian nie ma jeszcze ukończonych podejść.';

  @override
  String quizAttemptScore(int score, int total, int percent) {
    return '$score / $total · $percent%';
  }

  @override
  String quizAttemptDuration(String duration) {
    return 'Czas: $duration';
  }

  @override
  String get quizSummaryClose => 'Wróć do sprawdzianów';

  @override
  String get quizSummaryRetry => 'Rozwiąż ponownie';

  @override
  String get quizSummaryNew => 'Nowy sprawdzian';

  @override
  String get quizLoading => 'Wczytuję sprawdzian…';

  @override
  String quizQuestionProgress(int current, int total) {
    return 'Pytanie $current / $total';
  }

  @override
  String get quizClipUnavailable => 'Klip wideo jest niedostępny.';

  @override
  String quizClipError(String details) {
    return 'Nie udało się odtworzyć klipu: $details';
  }

  @override
  String get quizPlayClip => 'Odtwórz klip';

  @override
  String get quizPauseClip => 'Pauza';

  @override
  String get quizReplayClip => 'Odtwórz ponownie';

  @override
  String quizPromptMultipleChoice(String word) {
    return 'Co znaczy słowo「$word」?';
  }

  @override
  String get quizPromptFreeMeaning =>
      'Napisz własnymi słowami, o co chodzi w tej scenie.';

  @override
  String get quizPromptTranslation => 'Przetłumacz ten fragment.';

  @override
  String quizPromptKanjiMeaning(String kanji) {
    return 'Co znaczy kanji「$kanji」?';
  }

  @override
  String get quizPromptListening => 'Które słowo słyszysz w tym fragmencie?';

  @override
  String quizPromptReading(String word) {
    return 'Jak czyta się słowo「$word」?';
  }

  @override
  String get quizPromptCloze => 'Uzupełnij lukę.';

  @override
  String get quizPromptTrueFalse => 'Czy to zdanie jest prawdziwe?';

  @override
  String get quizTrue => 'Prawda';

  @override
  String get quizFalse => 'Fałsz';

  @override
  String quizStatementWord(String word) {
    return 'W tym fragmencie pada słowo「$word」.';
  }

  @override
  String get quizFreeHint =>
      'Wpisz odpowiedź po polsku, angielsku lub po japońsku…';

  @override
  String get quizSubmit => 'Sprawdź';

  @override
  String get quizDontKnow => 'Nie wiem';

  @override
  String get quizYourAnswer => 'Twoja odpowiedź';

  @override
  String get quizReferenceTranslation => 'Tłumaczenie wzorcowe';

  @override
  String get quizReferenceMeaning => 'Przykładowa odpowiedź';

  @override
  String get quizKeyWords => 'Słowa kluczowe';

  @override
  String get quizTranscript => 'Tekst z klipu';

  @override
  String get quizSelfGradePrompt => 'Czy Twoja odpowiedź była trafna?';

  @override
  String get quizSelfGradeCorrect => 'Zalicz';

  @override
  String get quizSelfGradeWrong => 'Nie zaliczaj';

  @override
  String get quizFreeSuggestedCorrect =>
      'Twoja odpowiedź zawiera kluczowe słowa.';

  @override
  String get quizFreeSuggestedWrong =>
      'Brakuje kluczowych słów — porównaj z odpowiedzią wzorcową.';

  @override
  String get quizCorrect => 'Dobrze!';

  @override
  String get quizIncorrect => 'Niepoprawnie';

  @override
  String quizCorrectAnswer(String answer) {
    return 'Poprawna odpowiedź: $answer';
  }

  @override
  String get quizExplanation => 'Wyjaśnienie';

  @override
  String get quizNext => 'Dalej';

  @override
  String get quizFinish => 'Pokaż wynik';

  @override
  String get quizSummaryTitle => 'Wynik sprawdzianu';

  @override
  String quizSummaryScore(int score, int total) {
    return '$score / $total';
  }

  @override
  String quizSummaryPercent(int percent) {
    return '$percent% poprawnych';
  }

  @override
  String get quizSummarySaved =>
      'Sprawdzian i wynik zostały zapisane lokalnie.';

  @override
  String get quizSummaryMissed => 'Pytania do powtórki';

  @override
  String get quizSummaryByType => 'Według typu zadań';

  @override
  String quizSummarySaveError(String details) {
    return 'Nie udało się zapisać wyniku: $details';
  }

  @override
  String quizHistoryDeleteError(String details) {
    return 'Nie udało się usunąć sprawdzianu: $details';
  }

  @override
  String get quizSavingResult => 'Zapisuję wynik…';

  @override
  String get quizReviewTitle => 'Pytania i klipy';

  @override
  String get quizReferenceFallback =>
      'Brak tłumaczenia w napisach — użyj tych znaczeń:';

  @override
  String get quizListeningHint =>
      'Najpierw usłyszysz całą wypowiedź, a potem fragment ze słowem.';

  @override
  String get quizClipFocus => 'Odtwórz fragment';

  @override
  String quizReviewQuestion(int current) {
    return 'Pytanie $current';
  }

  @override
  String get quizGeneratingTranslations => 'Tłumaczę wypowiedzi…';

  @override
  String get quizSubtitleOffsetLabel => 'Offset napisów (ms)';

  @override
  String get quizSubtitleOffsetHint =>
      'Użyj tej samej wartości co offset w odtwarzaczu. Dodatnia przesuwa napisy i początek klipu wcześniej, ujemna później.';

  @override
  String get quizSubtitleOffsetReset => 'Wyzeruj';

  @override
  String get quizPreviewPlayerTitle => 'Podgląd napisów';

  @override
  String get quizPreviewPlayerHint =>
      'Sprawdź synchronizację napisów z wybranym offsetem przed wygenerowaniem sprawdzianu.';

  @override
  String get quizPreviewPlay => 'Odtwórz';

  @override
  String get quizPreviewPreviousLine => 'Poprzedni napis';

  @override
  String get quizPreviewNextLine => 'Następny napis';

  @override
  String get quizPreviewNoSubtitle => 'Brak napisu w tym miejscu';

  @override
  String quizPreviewOffset(int offset) {
    return 'Offset: $offset ms';
  }

  @override
  String get quizPreviewUnavailable => 'Podgląd wideo jest niedostępny.';

  @override
  String get homeContinueRemove => 'Usuń z kontynuowania';

  @override
  String get homeContinueRemoved => 'Usunięto z kontynuowania';

  @override
  String get homeContinueUndo => 'Cofnij';

  @override
  String get homeContinuePrevious => 'Poprzednie';

  @override
  String get homeContinueNext => 'Następne';

  @override
  String get quizAudioTrackLabel => 'Język audio';

  @override
  String get quizAudioTrackHint =>
      'Wybierz ścieżkę audio używaną w klipach i podglądzie.';

  @override
  String get quizAudioDefaultTrack => 'Domyślna ścieżka audio';

  @override
  String get quizAudioDefaultBadge => 'domyślna';

  @override
  String quizAudioTrackNumber(int number) {
    return 'Ścieżka $number';
  }

  @override
  String get quizSubtitleTrackLabel => 'Źródło napisów';

  @override
  String get quizSubtitleTrackHint =>
      'Wybierz istniejący plik napisów, dodaj inny plik lub wygeneruj napisy z transkrypcji.';

  @override
  String get quizSubtitlePickFile => 'Wybierz plik…';

  @override
  String get quizSubtitleGenerate => 'Generuj z transkrypcji';

  @override
  String get quizSubtitleGeneratedBadge => 'transkrypcja';

  @override
  String get quizSubtitlePrimaryBadge => 'główne';

  @override
  String get quizNoSubtitleTracks =>
      'Brak napisów. Wybierz plik lub wygeneruj z transkrypcji.';

  @override
  String get quizSubtitleAdded => 'Dodano napisy';
}
