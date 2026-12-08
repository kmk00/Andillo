import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/settings/settings_repository.dart';
import 'package:andillo/features/onboarding/data/onboarding_repository.dart';
import 'package:andillo/features/onboarding/domain/onboarding_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('persists step progress, dismissal and completion', () async {
    final database = AppDatabase.memory();
    addTearDown(database.close);
    final repository = OnboardingRepository(SettingsRepository(database));

    expect((await repository.load()).shouldAutoStart, isTrue);

    await repository.saveStep(OnboardingStep.dictionary);
    var progress = await repository.load();
    expect(progress.step, OnboardingStep.dictionary);
    expect(progress.shouldAutoStart, isTrue);

    await repository.markDictionaryDone();
    await repository.markDismissed();
    progress = await repository.load();
    expect(progress.dictionaryDone, isTrue);
    expect(progress.dismissed, isTrue);
    expect(progress.shouldAutoStart, isFalse);

    await repository.markCompleted();
    progress = await repository.load();
    expect(progress.completed, isTrue);
    expect(progress.dismissed, isFalse);
    expect(progress.step, OnboardingStep.welcome);
    expect(progress.shouldAutoStart, isFalse);
  });

  test('restart reopens the wizard even after completion', () async {
    final database = AppDatabase.memory();
    addTearDown(database.close);
    final repository = OnboardingRepository(SettingsRepository(database));

    await repository.markCompleted();
    await repository.restart();

    final progress = await repository.load();
    expect(progress.completed, isFalse);
    expect(progress.step, OnboardingStep.welcome);
    expect(progress.shouldAutoStart, isTrue);
  });
}
