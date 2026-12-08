import 'package:andillo/core/settings/settings_repository.dart';
import 'package:andillo/features/onboarding/domain/onboarding_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final Provider<OnboardingRepository> onboardingRepositoryProvider =
    Provider<OnboardingRepository>(
      (ref) => OnboardingRepository(ref.watch(settingsRepositoryProvider)),
    );

class OnboardingRepository {
  OnboardingRepository(this._settings);

  final SettingsRepository _settings;

  static const completedKey = 'onboarding.completed';
  static const dismissedKey = 'onboarding.dismissed';
  static const stepKey = 'onboarding.step';
  static const dictionaryDoneKey = 'onboarding.dictionaryDone';
  static const libraryDoneKey = 'onboarding.libraryDone';
  static const aiDoneKey = 'onboarding.aiDone';

  Future<OnboardingProgress> load() async {
    return OnboardingProgress(
      step: OnboardingStep.fromName(await _settings.getString(stepKey)),
      completed: await _settings.getBool(completedKey),
      dismissed: await _settings.getBool(dismissedKey),
      dictionaryDone: await _settings.getBool(dictionaryDoneKey),
      libraryDone: await _settings.getBool(libraryDoneKey),
      aiDone: await _settings.getBool(aiDoneKey),
    );
  }

  Future<bool> shouldAutoStart() async {
    final progress = await load();
    return progress.shouldAutoStart;
  }

  Future<void> saveStep(OnboardingStep step) =>
      _settings.setString(stepKey, step.name);

  Future<void> markDictionaryDone() =>
      _settings.setBool(dictionaryDoneKey, value: true);

  Future<void> markLibraryDone() =>
      _settings.setBool(libraryDoneKey, value: true);

  Future<void> markAiDone() => _settings.setBool(aiDoneKey, value: true);

  Future<void> markDismissed() async {
    await _settings.setBool(dismissedKey, value: true);
  }

  Future<void> markCompleted() async {
    await _settings.setBool(completedKey, value: true);
    await _settings.setBool(dismissedKey, value: false);
    await _settings.setString(stepKey, OnboardingStep.welcome.name);
  }

  /// Re-opens the wizard from the first step without losing finish state.
  Future<void> restart() async {
    await _settings.setBool(completedKey, value: false);
    await _settings.setBool(dismissedKey, value: false);
    await _settings.setString(stepKey, OnboardingStep.welcome.name);
  }
}
