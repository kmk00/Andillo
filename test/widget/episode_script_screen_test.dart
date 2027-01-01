import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/theme/app_theme.dart';
import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/dictionary/deinflector.dart';
import 'package:andillo/core/dictionary/dictionary_repository.dart';
import 'package:andillo/core/dictionary/dictionary_service.dart';
import 'package:andillo/core/dictionary/models.dart';
import 'package:andillo/core/media/media_probe.dart';
import 'package:andillo/core/settings/settings_repository.dart';
import 'package:andillo/core/subtitles/models.dart';
import 'package:andillo/features/dictionary/presentation/dictionary_hover_text.dart';
import 'package:andillo/features/library/data/library_repository.dart';
import 'package:andillo/features/library/domain/library_models.dart';
import 'package:andillo/features/library/presentation/episode_script_screen.dart';
import 'package:andillo/features/mining/domain/mining_models.dart';
import 'package:andillo/features/player/script_playback.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class _FakeScriptPlayback
    implements ScriptPlayback, AudioTrackSelectablePlayback {
  _FakeScriptPlayback();

  final _positionController = StreamController<Duration>.broadcast();
  final _durationController = StreamController<Duration>.broadcast();
  final _playingController = StreamController<bool>.broadcast();
  final _hasVideoController = StreamController<bool>.broadcast();
  final _errorController = StreamController<String>.broadcast();
  final seeks = <Duration>[];
  final opened = <String>[];
  final selectedAudioTracks = <int>[];
  Duration _position = Duration.zero;
  bool _playing = false;
  var _disposed = false;

  @override
  bool get hasVideo => true;

  @override
  Duration get position => _position;

  @override
  Duration get duration => const Duration(minutes: 24);

  @override
  bool get playing => _playing;

  @override
  Stream<Duration> get positionStream => _positionController.stream;

  @override
  Stream<Duration> get durationStream => _durationController.stream;

  @override
  Stream<bool> get playingStream => _playingController.stream;

  @override
  Stream<bool> get hasVideoStream => _hasVideoController.stream;

  @override
  Stream<String> get errorStream => _errorController.stream;

  @override
  Widget buildVideo() =>
      const ColoredBox(key: ValueKey('fake-script-video'), color: Colors.black);

  @override
  Future<void> open(String path, {Duration start = Duration.zero}) async {
    opened.add(path);
    _position = start;
    _positionController.add(start);
  }

  @override
  Future<void> selectAudioTrack(int audioTrackIndex) async {
    selectedAudioTracks.add(audioTrackIndex);
  }

  @override
  Future<void> playOrPause() async {
    _playing = !_playing;
    _playingController.add(_playing);
  }

  @override
  Future<void> seek(Duration position) async {
    seeks.add(position);
    _position = position;
    _positionController.add(position);
  }

  @override
  Future<void> dispose() async {
    if (_disposed) {
      return;
    }
    _disposed = true;
    await _positionController.close();
    await _durationController.close();
    await _playingController.close();
    await _hasVideoController.close();
    await _errorController.close();
  }
}

class _FakeDictionaryService extends DictionaryService {
  _FakeDictionaryService(AppDatabase database)
    : super(
        DictionaryRepository(database),
        Deinflector.fromJson(
          jsonDecode(
            File('assets/dictionary/deinflect.json').readAsStringSync(),
          ) as Map<String, dynamic>,
        ),
      );

  static const _entry = DictionaryEntry(
    sourceId: 'test',
    sourceName: 'Test dictionary',
    expression: '映画',
    reading: 'えいが',
    definitions: [GlossaryText('movie')],
  );

  static const _match = DictionaryMatch(
    surface: '映画',
    matchedForm: '映画',
    start: 0,
    end: 2,
    entries: [_entry],
    reasons: [],
    isKnown: false,
    reading: 'えいが',
  );

  @override
  bool get hasEnabledSources => true;

  @override
  int get revision => 1;

  @override
  Future<AnnotatedLine> annotate(String text) async {
    if (text.startsWith('映画')) {
      return AnnotatedLine(
        text: text,
        tokens: [
          const AnnotatedToken(text: '映画', start: 0, end: 2, match: _match),
          AnnotatedToken(text: text.substring(2), start: 2, end: text.length),
        ],
      );
    }
    return AnnotatedLine(
      text: text,
      tokens: [AnnotatedToken(text: text, start: 0, end: text.length)],
    );
  }
}

const _lines = [
  SubtitleLine(
    index: 0,
    startMs: 0,
    endMs: 2000,
    text: '映画を見た',
    rawText: '映画を見た',
  ),
  SubtitleLine(
    index: 1,
    startMs: 2200,
    endMs: 4000,
    text: 'こんにちは',
    rawText: 'こんにちは',
  ),
  SubtitleLine(
    index: 2,
    startMs: 4400,
    endMs: 6000,
    text: 'また明日',
    rawText: 'また明日',
  ),
];

Future<void> _seed(AppDatabase database) async {
  final repository = LibraryRepository(database);
  final now = DateTime(2026, 12, 10);
  await repository.upsertShow(
    Show(id: 'show-1', title: 'Frieren', createdAt: now, updatedAt: now),
  );
  await repository.upsertEpisode(
    Episode(
      id: 'ep-1',
      showId: 'show-1',
      number: 1,
      title: 'The Journey Begins',
      videoPath: '/tmp/andillo-script-missing-video.mkv',
      addedAt: now,
      updatedAt: now,
    ),
  );
  await repository.upsertTrack(
    SubtitleTrack(
      id: 'track-1',
      episodeId: 'ep-1',
      format: SubtitleFormat.srt,
      path: '/tmp/andillo-script.srt',
      isPrimary: true,
      createdAt: now,
    ),
  );
  await repository.replaceLines('track-1', _lines);
}

Widget _app(
  AppDatabase database,
  _FakeScriptPlayback playback, {
  List<Override> overrides = const [],
  Future<List<MediaStreamInfo>> Function(String path)? audioProbe,
}) {
  return ProviderScope(
    overrides: [appDatabaseProvider.overrideWithValue(database), ...overrides],
    child: MaterialApp(
      locale: const Locale('en'),
      theme: AndilloTheme.dark(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: EpisodeScriptScreen(
        showId: 'show-1',
        episodeId: 'ep-1',
        playback: playback,
        audioProbe: audioProbe,
      ),
    ),
  );
}

Widget _routerApp(
  AppDatabase database,
  _FakeScriptPlayback playback,
  GoRouter router,
  List<Override> overrides,
) {
  return ProviderScope(
    overrides: [appDatabaseProvider.overrideWithValue(database), ...overrides],
    child: MaterialApp.router(
      locale: const Locale('en'),
      theme: AndilloTheme.dark(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
    ),
  );
}

void main() {
  testWidgets('renders lines, follows playback and seeks from a line', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final database = AppDatabase.memory();
    addTearDown(database.close);
    await tester.runAsync(() => _seed(database));

    final playback = _FakeScriptPlayback();
    addTearDown(playback.dispose);
    final dictionary = Completer<DictionaryService>();

    await tester.pumpWidget(
      _app(
        database,
        playback,
        overrides: [
          dictionaryServiceProvider.overrideWith((ref) => dictionary.future),
        ],
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();

    expect(find.text('映画を見た'), findsOneWidget);
    expect(find.text('こんにちは'), findsOneWidget);
    expect(find.byKey(const ValueKey('script-line-active-0')), findsOneWidget);
    expect(find.byKey(const ValueKey('script-line-active-1')), findsNothing);
    final hoverTexts = tester.widgetList<DictionaryHoverText>(
      find.byType(DictionaryHoverText),
    );
    expect(hoverTexts, isNotEmpty);
    expect(hoverTexts.every((widget) => widget.requireShift), isTrue);

    await tester.tap(find.byKey(const ValueKey('script-timestamp-1')));
    await tester.pump();
    await tester.pumpAndSettle();

    expect(playback.seeks, contains(const Duration(milliseconds: 2200)));
    expect(find.byKey(const ValueKey('script-line-active-1')), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    await tester.pumpAndSettle();

    expect(playback.seeks, contains(const Duration(milliseconds: 4400)));
    expect(find.byKey(const ValueKey('script-line-active-2')), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pump();
    expect(playback.playing, isTrue);
  });

  testWidgets('prefers Japanese audio and lets the user switch tracks', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final database = AppDatabase.memory();
    addTearDown(database.close);
    final tempDir = Directory.systemTemp.createTempSync(
      'andillo-script-audio-',
    );
    addTearDown(() {
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    });
    final video = File('${tempDir.path}/episode.mp4')
      ..writeAsStringSync('fake video');
    await tester.runAsync(() async {
      await _seed(database);
      final library = LibraryRepository(database);
      final episode = await library.getEpisode('ep-1');
      await library.upsertEpisode(episode!.copyWith(videoPath: video.path));
    });

    final playback = _FakeScriptPlayback();
    addTearDown(playback.dispose);

    await tester.pumpWidget(
      _app(
        database,
        playback,
        overrides: [
          dictionaryServiceProvider.overrideWith(
            (ref) => Completer<DictionaryService>().future,
          ),
        ],
        audioProbe: (_) async => const [
          MediaStreamInfo(
            index: 1,
            type: 'audio',
            codec: 'aac',
            channels: 2,
            language: 'eng',
            title: 'English',
            isDefault: true,
          ),
          MediaStreamInfo(
            index: 2,
            type: 'audio',
            codec: 'aac',
            channels: 2,
            language: 'jpn',
            title: 'Japanese',
          ),
        ],
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('script-audio-track')), findsOneWidget);
    expect(playback.selectedAudioTracks, contains(1));

    await tester.tap(find.byKey(const ValueKey('script-audio-track')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ENG · English · aac · 2ch · default').last);
    await tester.pumpAndSettle();

    expect(playback.selectedAudioTracks.last, 0);
  });

  testWidgets('narrow layout keeps the player and script usable', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(600, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final database = AppDatabase.memory();
    addTearDown(database.close);
    await tester.runAsync(() => _seed(database));

    final playback = _FakeScriptPlayback();
    addTearDown(playback.dispose);

    await tester.pumpWidget(
      _app(
        database,
        playback,
        overrides: [
          dictionaryServiceProvider.overrideWith(
            (ref) => Completer<DictionaryService>().future,
          ),
        ],
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byKey(const ValueKey('script-line-0')), findsOneWidget);
  });

  testWidgets('filters unknown lines and creates a mining draft', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final database = AppDatabase.memory();
    addTearDown(database.close);
    await tester.runAsync(() => _seed(database));

    final playback = _FakeScriptPlayback();
    addTearDown(playback.dispose);
    final service = _FakeDictionaryService(database);

    MiningDraft? composed;
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => EpisodeScriptScreen(
            showId: 'show-1',
            episodeId: 'ep-1',
            playback: playback,
          ),
        ),
        GoRoute(
          path: '/mining/compose',
          builder: (context, state) {
            composed = state.extra as MiningDraft?;
            return const Scaffold(body: Text('compose'));
          },
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      _routerApp(database, playback, router, [
        dictionaryServiceProvider.overrideWith((ref) async => service),
      ]),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Unknown words'));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('script-line-0')), findsOneWidget);
    expect(find.byKey(const ValueKey('script-line-1')), findsNothing);

    final mineButton = find.descendant(
      of: find.byKey(const ValueKey('script-line-0')),
      matching: find.byTooltip('Mine word'),
    );
    expect(mineButton, findsOneWidget);
    await tester.tap(mineButton);
    await tester.pumpAndSettle();

    expect(composed, isNotNull);
    expect(composed!.expression, '映画');
    expect(composed!.reading, 'えいが');
    expect(composed!.sentence, '映画を見た');
    expect(composed!.sourcePath, '/tmp/andillo-script-missing-video.mkv');
    expect(composed!.sourceTimestampMs, 0);
    expect(composed!.sentenceEndMs, 2000);
    expect(composed!.sourceTitle, 'Frieren');
    expect(composed!.sourceEpisodeLabel, 'E01 · The Journey Begins');
  });
}
