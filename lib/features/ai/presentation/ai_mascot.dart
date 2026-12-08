import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/theme/theme_extensions.dart';
import 'package:material_ui/material_ui.dart';

/// Tutor states mapped to the crocodile mascot artwork.
enum AiMascotState { idle, thinking, answer, quizCorrect, quizIncorrect, error }

/// Visual treatment for a [AiMascotState].
@immutable
class AiMascotLook {
  const AiMascotLook({
    required this.asset,
    required this.accent,
    this.flip = false,
    this.pulse = false,
  });

  final String asset;
  final Color accent;
  final bool flip;
  final bool pulse;
}

const _sticker = 'assets/images/croc_sticker.png';
const _mascot = 'assets/images/croc_mascot.png';

/// Pure state resolver so the mapping can be unit tested without a widget tree.
AiMascotState aiMascotStateFor({
  required bool loadingProfile,
  required bool hasProfile,
  required String error,
  required bool streaming,
  required String answer,
  required int? selectedQuizOption,
  required int? quizAnswerIndex,
}) {
  if (loadingProfile) {
    return AiMascotState.thinking;
  }
  if (!hasProfile) {
    return AiMascotState.error;
  }
  if (error.isNotEmpty) {
    return AiMascotState.error;
  }
  if (selectedQuizOption != null && quizAnswerIndex != null) {
    return selectedQuizOption == quizAnswerIndex
        ? AiMascotState.quizCorrect
        : AiMascotState.quizIncorrect;
  }
  if (streaming) {
    return AiMascotState.thinking;
  }
  if (answer.isNotEmpty) {
    return AiMascotState.answer;
  }
  return AiMascotState.idle;
}

String aiMascotMessage(AppLocalizations l10n, AiMascotState state) {
  return switch (state) {
    AiMascotState.idle => l10n.aiMascotIdle,
    AiMascotState.thinking => l10n.aiMascotThinking,
    AiMascotState.answer => l10n.aiMascotAnswer,
    AiMascotState.quizCorrect => l10n.aiMascotQuizCorrect,
    AiMascotState.quizIncorrect => l10n.aiMascotQuizIncorrect,
    AiMascotState.error => l10n.aiMascotError,
  };
}

AiMascotLook aiMascotLook(AiMascotState state, AndilloColors colors) {
  return switch (state) {
    AiMascotState.idle => AiMascotLook(asset: _sticker, accent: colors.primary),
    AiMascotState.thinking => AiMascotLook(
      asset: _mascot,
      accent: colors.sky,
      pulse: true,
    ),
    AiMascotState.answer => AiMascotLook(
      asset: _mascot,
      accent: colors.secondary,
    ),
    AiMascotState.quizCorrect => AiMascotLook(
      asset: _sticker,
      accent: colors.primary,
    ),
    AiMascotState.quizIncorrect => AiMascotLook(
      asset: _sticker,
      accent: colors.coral,
      flip: true,
    ),
    AiMascotState.error => AiMascotLook(asset: _mascot, accent: colors.coral),
  };
}

/// Compact mascot avatar used in the AI tutor header.
class AiMascot extends StatelessWidget {
  const AiMascot({
    required this.state,
    this.size = 36,
    this.animate = true,
    super.key,
  });

  final AiMascotState state;
  final double size;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;
    final look = aiMascotLook(state, colors);
    final l10n = AppLocalizations.of(context);
    final message = aiMascotMessage(l10n, state);

    Widget avatar = Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: look.accent.withValues(alpha: 0.14),
        border: Border.all(color: look.accent.withValues(alpha: 0.55)),
        boxShadow: [
          BoxShadow(color: look.accent.withValues(alpha: 0.22), blurRadius: 14),
        ],
      ),
      child: ClipOval(
        child: Transform.flip(
          flipX: look.flip,
          child: Image.asset(look.asset, fit: BoxFit.cover),
        ),
      ),
    );

    if (look.pulse && animate) {
      avatar = TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.9, end: 1),
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeOutBack,
        builder: (context, value, child) =>
            Transform.scale(scale: value, child: child),
        child: avatar,
      );
    }

    return Semantics(
      image: true,
      label: message,
      child: Tooltip(message: message, child: avatar),
    );
  }
}

/// Short localized speech bubble shown under the AI panel header.
class AiMascotBubble extends StatelessWidget {
  const AiMascotBubble({required this.state, super.key});

  final AiMascotState state;

  @override
  Widget build(BuildContext context) {
    final look = aiMascotLook(state, context.andillo);
    final theme = Theme.of(context);
    final message = aiMascotMessage(AppLocalizations.of(context), state);

    return Semantics(
      liveRegion: true,
      label: message,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: look.accent.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(AndilloRadii.md),
          border: Border.all(color: look.accent.withValues(alpha: 0.24)),
        ),
        child: Text(
          message,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.labelSmall?.copyWith(
            color: look.accent,
            height: 1.25,
          ),
        ),
      ),
    );
  }
}
