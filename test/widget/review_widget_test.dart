import 'dart:convert';
import 'dart:io';

import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/theme/app_theme.dart';
import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/dictionary/deinflector.dart';
import 'package:andillo/core/dictionary/dictionary_repository.dart';
import 'package:andillo/core/dictionary/dictionary_service.dart';
import 'package:andillo/core/media/media_repository.dart';
import 'package:andillo/core/media/media_store.dart';
import 'package:andillo/core/settings/settings_repository.dart';
import 'package:andillo/features/dictionary/presentation/dictionary_hover_text.dart';
import 'package:andillo/features/mining/data/mining_repository.dart';
import 'package:andillo/features/mining/domain/mining_models.dart';
import 'package:andillo/features/review/presentation/card_metadata_header.dart';
import 'package:andillo/features/review/presentation/card_preview_screen.dart';
import 'package:andillo/features/review/presentation/review_card_view.dart';
import 'package:andillo/features/review/presentation/review_screen.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late AppDatabase database;
  late MiningRepository mining;
  late DictionaryService dictionary;
  late Directory mediaRoot;

  setUp(() {
    database = AppDatabase.memory();
    mining = MiningRepository(database);
    dictionary = DictionaryService(
      DictionaryRepository(database),
      Deinflector.fromJson(
        jsonDecode(File('assets/dictionary/deinflect.json').readAsStringSync())
            as Map<String, dynamic>,
      ),
    );
    mediaRoot = Directory.systemTemp.createTempSync('andillo-review-media-');
  });

  tearDown(() async {
    await database.close();
    if (mediaRoot.existsSync()) {
      mediaRoot.deleteSync(recursive: true);
    }
  });

  Widget wrap(Widget child) {
    return ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        dictionaryServiceProvider.overrideWith((ref) async => dictionary),
        mediaStoreProvider.overrideWithValue(MediaStore(mediaRoot)),
      ],
      child: MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AndilloTheme.dark(),
        home: child,
      ),
    );
  }

  testWidgets('previews cards and navigates with arrow keys', (tester) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final deckId = (await tester.runAsync(mining.ensureDefaultDeck))!;
    for (final expression in const ['映画', '本']) {
      await tester.runAsync(
        () => mining.createNote(
          NoteInput(
            deckId: deckId,
            draft: MiningDraft(
              expression: expression,
              sentence: '$expression を見た。',
            ),
          ),
        ),
      );
    }

    await tester.pumpWidget(wrap(CardPreviewScreen(deckId: deckId)));
    await tester.pumpAndSettle();

    expect(find.textContaining('Card preview'), findsOneWidget);
    expect(find.text('1 / 2'), findsWidgets);
    expect(find.byIcon(Icons.image_outlined), findsNWidgets(2));

    final navigation = tester.widget<Padding>(
      find.byKey(CardPreviewScreen.navigationKey),
    );
    final navigationPadding = navigation.padding as EdgeInsets;
    expect(navigationPadding.top, greaterThanOrEqualTo(12));

    final first = tester
        .widget<ReviewCardView>(find.byType(ReviewCardView))
        .item
        .card
        .id;

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();

    final second = tester
        .widget<ReviewCardView>(find.byType(ReviewCardView))
        .item
        .card
        .id;
    expect(second, isNot(first));
    expect(find.text('2 / 2'), findsWidgets);
  });

  testWidgets('runs a one-card review session reveal, rate and summary', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final deckId = (await tester.runAsync(mining.ensureDefaultDeck))!;
    await tester.runAsync(
      () => mining.createNote(
        NoteInput(
          deckId: deckId,
          draft: const MiningDraft(
            expression: '映画',
            reading: 'えいが',
            sentence: '昨日は友達と新しい映画を見ました。',
            translation: 'Yesterday I watched a new movie with a friend.',
            definitions: [
              MiningDefinition(
                source: 'Mini Test Dictionary',
                expression: '映画',
                reading: 'えいが',
                definitions: ['movie', 'film'],
              ),
            ],
          ),
        ),
      ),
    );

    await tester.pumpWidget(wrap(ReviewScreen(scope: 'deck-$deckId')));
    await tester.pumpAndSettle();

    expect(find.textContaining('映画', findRichText: true), findsWidgets);
    expect(find.text('Show answer'), findsOneWidget);
    expect(find.textContaining('movie', findRichText: true), findsNothing);
    expect(
      tester
          .widget<DictionaryHoverText>(find.byType(DictionaryHoverText))
          .hoverEnabled,
      isFalse,
    );

    await tester.tap(find.text('Show answer'));
    await tester.pumpAndSettle();
    expect(find.textContaining('movie', findRichText: true), findsWidgets);
    expect(find.textContaining('film', findRichText: true), findsWidgets);
    expect(find.text('Good'), findsOneWidget);
    expect(
      tester
          .widget<DictionaryHoverText>(find.byType(DictionaryHoverText))
          .hoverEnabled,
      isTrue,
    );

    await tester.tap(find.text('Good'));
    await tester.pumpAndSettle();
    expect(find.text('Session summary'), findsOneWidget);
    expect(find.text('Reviewed'), findsOneWidget);
    expect(find.text('100%'), findsOneWidget);
  });

  testWidgets('a review card can be revealed and rated with the keyboard', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final deckId = (await tester.runAsync(mining.ensureDefaultDeck))!;
    await tester.runAsync(
      () => mining.createNote(
        NoteInput(
          deckId: deckId,
          draft: const MiningDraft(
            expression: '映画',
            reading: 'えいが',
            sentence: '昨日は友達と新しい映画を見ました。',
          ),
        ),
      ),
    );

    await tester.pumpWidget(wrap(ReviewScreen(scope: 'deck-$deckId')));
    await tester.pumpAndSettle();
    expect(find.text('Show answer'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pumpAndSettle();
    expect(find.text('Good'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.digit3);
    await tester.pumpAndSettle();
    expect(find.text('Session summary'), findsOneWidget);
  });

  testWidgets(
    'listening card mounts audio before reveal without the sentence',
    (tester) async {
      tester.view.physicalSize = const Size(1200, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final deckId = (await tester.runAsync(mining.ensureDefaultDeck))!;
      await tester.runAsync(
        () => mining.createNote(
          NoteInput(
            deckId: deckId,
            draft: const MiningDraft(
              expression: '映画',
              reading: 'えいが',
              sentence: '昨日は友達と新しい映画を見ました。',
            ),
            cardTypes: const [CardType.listening],
          ),
        ),
      );

      await tester.pumpWidget(wrap(ReviewScreen(scope: 'deck-$deckId')));
      await tester.pumpAndSettle();

      expect(find.byType(ReviewMedia), findsOneWidget);
      expect(find.textContaining('昨日'), findsNothing);
      expect(find.text('No audio for this card'), findsOneWidget);
      expect(find.byIcon(Icons.play_arrow), findsNothing);
      expect(find.text('Show answer'), findsOneWidget);

      await tester.tap(find.text('Show answer'));
      await tester.pumpAndSettle();
      expect(find.textContaining('昨日'), findsWidgets);
      expect(find.byType(ReviewMedia), findsOneWidget);
    },
  );

  testWidgets('metadata header keeps many tags compact and accessible', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(420, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      wrap(
        const Scaffold(
          body: Padding(
            padding: EdgeInsets.all(16),
            child: CardMetadataHeader(
              cardType: CardType.wordRecognition,
              typeLabel: 'A very long card type label for narrow windows',
              state: 'learning',
              tags: [
                'jlpt-n3',
                'anime',
                'grammar',
                'source::frieren',
                'kanji',
                'extra',
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('#jlpt-n3'), findsOneWidget);
    expect(find.text('#grammar'), findsOneWidget);
    expect(find.text('#source::frieren'), findsNothing);
    expect(find.text('+3'), findsOneWidget);
    final tooltip = tester.widget<Tooltip>(find.byType(Tooltip));
    expect(tooltip.message, contains('#source::frieren'));
    expect(find.text('learning'), findsOneWidget);
    expect(
      find.text('A very long card type label for narrow windows'),
      findsOneWidget,
    );
    final semantics = tester.ensureSemantics();
    expect(
      find.bySemanticsLabel(RegExp('Card type: A very long card type label')),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel(RegExp('Tag: jlpt-n3')), findsOneWidget);
    semantics.dispose();
    expect(tester.takeException(), isNull);
  });
}
