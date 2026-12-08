enum OnboardingStep {
  welcome,
  language,
  dictionary,
  library,
  ai,
  ready;

  int get stepIndex => OnboardingStep.values.indexOf(this);

  static OnboardingStep fromName(String? name) {
    return OnboardingStep.values.firstWhere(
      (step) => step.name == name,
      orElse: () => OnboardingStep.welcome,
    );
  }

  OnboardingStep get next {
    const values = OnboardingStep.values;
    final nextIndex = index + 1;
    return nextIndex >= values.length ? this : values[nextIndex];
  }

  OnboardingStep get previous {
    final previousIndex = index - 1;
    return previousIndex < 0 ? this : OnboardingStep.values[previousIndex];
  }
}

class OnboardingProgress {
  const OnboardingProgress({
    required this.step,
    required this.completed,
    required this.dismissed,
    required this.dictionaryDone,
    required this.libraryDone,
    required this.aiDone,
  });

  const OnboardingProgress.initial()
    : step = OnboardingStep.welcome,
      completed = false,
      dismissed = false,
      dictionaryDone = false,
      libraryDone = false,
      aiDone = false;

  final OnboardingStep step;
  final bool completed;
  final bool dismissed;
  final bool dictionaryDone;
  final bool libraryDone;
  final bool aiDone;

  bool get shouldAutoStart => !completed && !dismissed;

  OnboardingProgress copyWith({
    OnboardingStep? step,
    bool? completed,
    bool? dismissed,
    bool? dictionaryDone,
    bool? libraryDone,
    bool? aiDone,
  }) {
    return OnboardingProgress(
      step: step ?? this.step,
      completed: completed ?? this.completed,
      dismissed: dismissed ?? this.dismissed,
      dictionaryDone: dictionaryDone ?? this.dictionaryDone,
      libraryDone: libraryDone ?? this.libraryDone,
      aiDone: aiDone ?? this.aiDone,
    );
  }
}
