import 'dart:io';

import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/theme/app_theme.dart';
import 'package:andillo/features/ai/presentation/ai_mascot.dart';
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

  test('sticker variant rotates and wraps around', () {
    const look = AiMascotLook(assets: ['a.png', 'b.png'], accent: Colors.black);

    expect(look.assetFor(0), 'a.png');
    expect(look.assetFor(1), 'b.png');
    expect(look.assetFor(3), 'b.png');
    expect(look.assetFor(-1), 'b.png');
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
              AiMascot(state: AiMascotState.quizCorrect),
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
}
