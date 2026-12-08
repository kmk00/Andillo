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
  String get homeMascotLine => 'Zanurzmy się!';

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
  String get playerSubtitlesOff => 'Napisy wyłączone';

  @override
  String get playerOpenSubtitles => 'Otwórz napisy';

  @override
  String get playerNextSubtitles => 'Następne napisy';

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
  String get hoverSpikeTitle => 'Test hovera';

  @override
  String get hoverSpikeLabel => 'Test hovera';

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
  String get dictionaryAddToDeck => 'Dodaj do talii (P3)';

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
}
