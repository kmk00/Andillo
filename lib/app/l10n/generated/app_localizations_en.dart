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
}
