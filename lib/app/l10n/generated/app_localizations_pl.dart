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
}
