import 'dart:io';

import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/theme/app_theme.dart';
import 'package:andillo/features/ai/presentation/ai_mascot.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('every tutor state has existing sticker variants', () {
    final seen = <String>{};
    for (final state in AiMascotState.values) {
      final assets = aiMascotAssetsFor(state);
      expect(assets, isNotEmpty, reason: state.name);
      for (final asset in assets) {
        expect(File(asset).existsSync(), isTrue, reason: asset);
        seen.add(asset);
      }
    }
    expect(seen.length, 44);
  });

  test('every tutor state has existing animated variants', () {
    final seen = <String>{};
    for (final state in AiMascotState.values) {
      final animations = aiMascotAnimationsFor(state);
      expect(animations, isNotEmpty, reason: state.name);
      for (final asset in animations) {
        expect(asset, endsWith('.webp'), reason: asset);
        expect(File(asset).existsSync(), isTrue, reason: asset);
        seen.add(asset);
      }
    }
    expect(seen.length, 16);
  });

  testWidgets('animated reactions are bundled with the app', (tester) async {
    for (final state in AiMascotState.values) {
      for (final asset in aiMascotAnimationsFor(state)) {
        final data = await rootBundle.load(asset);
        expect(
          data.lengthInBytes,
          greaterThan(1000),
          reason: '$asset should be a real WebP, not a placeholder',
        );
      }
    }
  });

  test('sticker variant rotates and wraps around', () {
    const look = AiMascotLook(assets: ['a.png', 'b.png'], accent: Colors.black);

    expect(look.assetFor(0), 'a.png');
    expect(look.assetFor(1), 'b.png');
    expect(look.assetFor(3), 'b.png');
    expect(look.assetFor(-1), 'b.png');
  });

  test('animated variants rotate and fall back to stills', () {
    const look = AiMascotLook(
      assets: ['a.png', 'b.png'],
      animations: ['a.webp', 'b.webp'],
      accent: Colors.black,
    );

    expect(look.assetFor(0, animated: true), 'a.webp');
    expect(look.assetFor(1, animated: true), 'b.webp');
    expect(look.assetFor(3, animated: true), 'b.webp');
    expect(look.assetFor(0), 'a.png');
    expect(look.assetFor(2), 'a.png');

    const stillOnly = AiMascotLook(assets: ['a.png'], accent: Colors.black);
    expect(stillOnly.assetFor(0, animated: true), 'a.png');
  });

  test('resolves every tutor state to a distinct mascot state', () {
    expect(
      aiMascotStateFor(
        loadingProfile: true,
        hasProfile: false,
        error: '',
        streaming: false,
        answer: '',
        selectedQuizOption: null,
        quizAnswerIndex: null,
      ),
      AiMascotState.thinking,
    );
    expect(
      aiMascotStateFor(
        loadingProfile: false,
        hasProfile: false,
        error: '',
        streaming: false,
        answer: '',
        selectedQuizOption: null,
        quizAnswerIndex: null,
      ),
      AiMascotState.error,
    );
    expect(
      aiMascotStateFor(
        loadingProfile: false,
        hasProfile: true,
        error: 'boom',
        streaming: false,
        answer: '',
        selectedQuizOption: null,
        quizAnswerIndex: null,
      ),
      AiMascotState.error,
    );
    expect(
      aiMascotStateFor(
        loadingProfile: false,
        hasProfile: true,
        error: '',
        streaming: true,
        answer: 'partial',
        selectedQuizOption: null,
        quizAnswerIndex: null,
      ),
      AiMascotState.thinking,
    );
    expect(
      aiMascotStateFor(
        loadingProfile: false,
        hasProfile: true,
        error: '',
        streaming: false,
        answer: 'answer',
        selectedQuizOption: null,
        quizAnswerIndex: null,
      ),
      AiMascotState.answer,
    );
    expect(
      aiMascotStateFor(
        loadingProfile: false,
        hasProfile: true,
        error: '',
        streaming: false,
        answer: 'quiz',
        selectedQuizOption: 2,
        quizAnswerIndex: 2,
      ),
      AiMascotState.quizCorrect,
    );
    expect(
      aiMascotStateFor(
        loadingProfile: false,
        hasProfile: true,
        error: '',
        streaming: false,
        answer: 'quiz',
        selectedQuizOption: 1,
        quizAnswerIndex: 2,
      ),
      AiMascotState.quizIncorrect,
    );
    expect(
      aiMascotStateFor(
        loadingProfile: false,
        hasProfile: true,
        error: '',
        streaming: false,
        answer: '',
        selectedQuizOption: null,
        quizAnswerIndex: null,
      ),
      AiMascotState.idle,
    );
  });

  testWidgets('quiz feedback uses localized distinct speech bubbles', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AndilloTheme.dark(),
        home: const Scaffold(
          body: Column(
            children: [
              AiMascot(state: AiMascotState.quizCorrect, animate: false),
              AiMascotBubble(state: AiMascotState.quizCorrect),
              AiMascotBubble(state: AiMascotState.quizIncorrect),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text("Nice! That's correct."), findsOneWidget);
    expect(find.text("Not quite — let's see why."), findsOneWidget);
    expect(find.byType(AiMascot), findsOneWidget);
  });

  testWidgets('mascot uses animations unless reduced motion is requested', (
    tester,
  ) async {
    Widget app({required bool reducedMotion}) {
      return MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AndilloTheme.dark(),
        home: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(disableAnimations: reducedMotion),
            child: const Scaffold(
              body: AiMascot(state: AiMascotState.thinking),
            ),
          ),
        ),
      );
    }

    await tester.pumpWidget(app(reducedMotion: false));
    await tester.pump();
    final animated = tester.widget<Image>(find.byType(Image));
    expect((animated.image as AssetImage).assetName, endsWith('.webp'));

    await tester.pumpWidget(app(reducedMotion: true));
    await tester.pump();
    final still = tester.widget<Image>(find.byType(Image));
    expect((still.image as AssetImage).assetName, endsWith('.png'));
  });
}
