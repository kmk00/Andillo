import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/theme/theme_extensions.dart';
import 'package:material_ui/material_ui.dart';

/// Tutor states mapped to the crocodile mascot artwork.
enum AiMascotState { idle, thinking, answer, quizCorrect, quizIncorrect, error }

/// Visual treatment for a [AiMascotState].
@immutable
class AiMascotLook {
  const AiMascotLook({
    required this.assets,
    required this.accent,
    this.animations = const <String>[],
    this.pulse = false,
  });

  /// Static sticker variants for this state, used as the reduced-motion
  /// fallback and kept in the order they are rotated.
  final List<String> assets;

  /// Animated WebP variants for this state. Empty when the state has none,
  /// in which case [assets] is used for both modes.
  final List<String> animations;
  final Color accent;
  final bool pulse;

  String assetFor(int variant, {bool animated = false}) {
    final list = animated && animations.isNotEmpty ? animations : assets;
    assert(list.isNotEmpty, 'Every mascot state needs at least one sticker.');
    return list[variant.abs() % list.length];
  }
}

// The 44 tutor stickers live in assets/images/stickers/ and are grouped by
// expression. Keep the groups here so the state -> artwork mapping stays
// explicit and testable.
const _neutralAssets = <String>[
  'assets/images/stickers/01_neutral/01.png',
  'assets/images/stickers/01_neutral/15.png',
  'assets/images/stickers/01_neutral/30.png',
  'assets/images/stickers/01_neutral/42.png',
  'assets/images/stickers/01_neutral/44.png',
];

const _happyTalkingAssets = <String>[
  'assets/images/stickers/02_happy/10.png',
  'assets/images/stickers/02_happy/12.png',
];

const _happyAssets = <String>[
  'assets/images/stickers/02_happy/02.png',
  'assets/images/stickers/02_happy/04.png',
  ..._happyTalkingAssets,
  'assets/images/stickers/02_happy/19.png',
  'assets/images/stickers/02_happy/26.png',
  'assets/images/stickers/02_happy/33.png',
];

const _loveAssets = <String>[
  'assets/images/stickers/03_love/13.png',
  'assets/images/stickers/03_love/22.png',
  'assets/images/stickers/03_love/35.png',
  'assets/images/stickers/03_love/41.png',
];

const _approvalAssets = <String>[
  'assets/images/stickers/04_approval/28.png',
  'assets/images/stickers/04_approval/38.png',
  'assets/images/stickers/04_approval/40.png',
];

const _thinkingAssets = <String>[
  'assets/images/stickers/05_thinking/05.png',
  'assets/images/stickers/05_thinking/21.png',
  'assets/images/stickers/05_thinking/23.png',
  'assets/images/stickers/05_thinking/39.png',
];

const _shyAssets = <String>[
  'assets/images/stickers/06_shy/03.png',
  'assets/images/stickers/06_shy/08.png',
  'assets/images/stickers/06_shy/16.png',
  'assets/images/stickers/06_shy/20.png',
  'assets/images/stickers/06_shy/24.png',
  'assets/images/stickers/06_shy/32.png',
  'assets/images/stickers/06_shy/37.png',
];

const _sadAssets = <String>[
  'assets/images/stickers/07_sad/09.png',
  'assets/images/stickers/07_sad/25.png',
  'assets/images/stickers/07_sad/27.png',
];

const _annoyedAssets = <String>[
  'assets/images/stickers/08_annoyed/06.png',
  'assets/images/stickers/08_annoyed/14.png',
  'assets/images/stickers/08_annoyed/17.png',
  'assets/images/stickers/08_annoyed/29.png',
  'assets/images/stickers/08_annoyed/36.png',
];

const _shockedAssets = <String>[
  'assets/images/stickers/09_shocked/11.png',
  'assets/images/stickers/09_shocked/31.png',
  'assets/images/stickers/09_shocked/43.png',
];

const _sleepyAssets = <String>[
  'assets/images/stickers/10_sleepy/07.png',
  'assets/images/stickers/10_sleepy/18.png',
  'assets/images/stickers/10_sleepy/34.png',
];

// Animated WebP reactions live in assets/images/stickers/anim/ and follow the
// same expression groups as the static PNGs. The stills above stay in the
// bundle as the reduced-motion fallback.
const _happyAnimations = <String>[
  'assets/images/stickers/anim/answer_idea.webp',
];

const _loveAnimations = <String>[
  'assets/images/stickers/anim/love_touched.webp',
];

const _approvalAnimations = <String>[
  'assets/images/stickers/anim/approval_sunglasses.webp',
  'assets/images/stickers/anim/approval_phone.webp',
  'assets/images/stickers/anim/approval_hood.webp',
];

const _thinkingAnimations = <String>[
  'assets/images/stickers/anim/thinking_curious.webp',
  'assets/images/stickers/anim/thinking_ponder.webp',
];

const _shyAnimations = <String>[
  'assets/images/stickers/anim/shy_peek.webp',
  'assets/images/stickers/anim/shy_facepalm.webp',
  'assets/images/stickers/anim/shy_nervous.webp',
  'assets/images/stickers/anim/shy_overwhelmed.webp',
];

const _sadAnimations = <String>['assets/images/stickers/anim/sad_pout.webp'];

const _annoyedAnimations = <String>[
  'assets/images/stickers/anim/annoyed_hmph.webp',
  'assets/images/stickers/anim/annoyed_angry.webp',
];

const _sleepyAnimations = <String>[
  'assets/images/stickers/anim/sleepy_yawn.webp',
  'assets/images/stickers/anim/sleepy_bored.webp',
];

const _idleAssets = <String>[..._neutralAssets, ..._sleepyAssets];

const _answerAssets = <String>[
  ..._happyTalkingAssets,
  ..._approvalAssets,
  ..._neutralAssets,
];

const _correctAssets = <String>[
  ..._happyAssets,
  ..._loveAssets,
  ..._approvalAssets,
];

const _incorrectAssets = <String>[..._annoyedAssets, ..._sadAssets];

const _errorAssets = <String>[..._shockedAssets, ..._shyAssets, ..._sadAssets];

// Neutral and shocked have no animated clips yet, so those states fall back to
// their static artwork in animation mode too.
const _idleAnimations = <String>[..._sleepyAnimations];

const _answerAnimations = <String>[..._happyAnimations, ..._approvalAnimations];

const _correctAnimations = <String>[
  ..._happyAnimations,
  ..._loveAnimations,
  ..._approvalAnimations,
];

const _incorrectAnimations = <String>[..._annoyedAnimations, ..._sadAnimations];

const _errorAnimations = <String>[..._shyAnimations, ..._sadAnimations];

/// All sticker variants for a tutor state.
List<String> aiMascotAssetsFor(AiMascotState state) {
  return switch (state) {
    AiMascotState.idle => _idleAssets,
    AiMascotState.thinking => _thinkingAssets,
    AiMascotState.answer => _answerAssets,
    AiMascotState.quizCorrect => _correctAssets,
    AiMascotState.quizIncorrect => _incorrectAssets,
    AiMascotState.error => _errorAssets,
  };
}

/// All animated variants for a tutor state.
List<String> aiMascotAnimationsFor(AiMascotState state) {
  return switch (state) {
    AiMascotState.idle => _idleAnimations,
    AiMascotState.thinking => _thinkingAnimations,
    AiMascotState.answer => _answerAnimations,
    AiMascotState.quizCorrect => _correctAnimations,
    AiMascotState.quizIncorrect => _incorrectAnimations,
    AiMascotState.error => _errorAnimations,
  };
}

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
    AiMascotState.idle => AiMascotLook(
      assets: _idleAssets,
      animations: _idleAnimations,
      accent: colors.primary,
    ),
    AiMascotState.thinking => AiMascotLook(
      assets: _thinkingAssets,
      animations: _thinkingAnimations,
      accent: colors.sky,
      pulse: true,
    ),
    AiMascotState.answer => AiMascotLook(
      assets: _answerAssets,
      animations: _answerAnimations,
      accent: colors.secondary,
    ),
    AiMascotState.quizCorrect => AiMascotLook(
      assets: _correctAssets,
      animations: _correctAnimations,
      accent: colors.primary,
    ),
    AiMascotState.quizIncorrect => AiMascotLook(
      assets: _incorrectAssets,
      animations: _incorrectAnimations,
      accent: colors.coral,
    ),
    AiMascotState.error => AiMascotLook(
      assets: _errorAssets,
      animations: _errorAnimations,
      accent: colors.coral,
    ),
  };
}

/// Compact mascot avatar used in the AI tutor header.
class AiMascot extends StatelessWidget {
  const AiMascot({
    required this.state,
    this.size = 36,
    this.animate = true,
    this.variant = 0,
    super.key,
  });

  final AiMascotState state;
  final double size;
  final bool animate;

  /// Rotates through the sticker variants for [state].
  final int variant;

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;
    final look = aiMascotLook(state, colors);
    final l10n = AppLocalizations.of(context);
    final message = aiMascotMessage(l10n, state);
    final animated = animate && !context.andilloReducedMotion;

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
        child: Image.asset(
          look.assetFor(variant, animated: animated),
          fit: BoxFit.cover,
          gaplessPlayback: true,
        ),
      ),
    );

    if (look.pulse && animated) {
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

/// Larger, transparent reaction sticker shown with a completed tutor answer.
class AiMascotSticker extends StatelessWidget {
  const AiMascotSticker({
    required this.state,
    this.size = 64,
    this.variant = 0,
    this.animate = true,
    super.key,
  });

  final AiMascotState state;
  final double size;
  final int variant;

  /// Plays the animated WebP reaction unless reduced motion is requested.
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final look = aiMascotLook(state, context.andillo);
    final message = aiMascotMessage(AppLocalizations.of(context), state);
    final animated = animate && !context.andilloReducedMotion;

    return Semantics(
      image: true,
      label: message,
      child: Tooltip(
        message: message,
        child: Image.asset(
          look.assetFor(variant, animated: animated),
          height: size,
          fit: BoxFit.contain,
          gaplessPlayback: true,
        ),
      ),
    );
  }
}

/// Short localized speech bubble shown under the AI panel header.
class AiMascotBubble extends StatelessWidget {
  const AiMascotBubble({required this.state, this.showTail = false, super.key});

  final AiMascotState state;

  /// Draws a small speech-bubble tail pointing down at the mascot sticker.
  final bool showTail;

  @override
  Widget build(BuildContext context) {
    final look = aiMascotLook(state, context.andillo);
    final theme = Theme.of(context);
    final message = aiMascotMessage(AppLocalizations.of(context), state);
    final bubble = Container(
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
    );

    return Semantics(
      liveRegion: true,
      label: message,
      child: showTail
          ? Stack(
              clipBehavior: Clip.none,
              children: [
                bubble,
                Positioned(
                  right: 48,
                  bottom: -8,
                  child: CustomPaint(
                    size: const Size(16, 8),
                    painter: _MascotBubbleTailPainter(
                      fill: look.accent.withValues(alpha: 0.10),
                      border: look.accent.withValues(alpha: 0.24),
                    ),
                  ),
                ),
              ],
            )
          : bubble,
    );
  }
}

class _MascotBubbleTailPainter extends CustomPainter {
  const _MascotBubbleTailPainter({required this.fill, required this.border});

  final Color fill;
  final Color border;

  @override
  void paint(Canvas canvas, Size size) {
    final tip = Offset(size.width * 0.68, size.height);
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(tip.dx, tip.dy)
      ..close();

    final stroke = Paint()
      ..color = border
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas
      ..drawPath(path, Paint()..color = fill)
      ..drawLine(Offset.zero, tip, stroke)
      ..drawLine(Offset(size.width, 0), tip, stroke);
  }

  @override
  bool shouldRepaint(covariant _MascotBubbleTailPainter oldDelegate) {
    return oldDelegate.fill != fill || oldDelegate.border != border;
  }
}
