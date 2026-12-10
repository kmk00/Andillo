import 'package:andillo/app/theme/theme_extensions.dart';
import 'package:material_ui/material_ui.dart';

/// Shows an achievement toast.
///
/// The animation is skipped entirely when the app or OS asks for reduced
/// motion, so the banner simply appears for its normal duration.
void showAchievementUnlockedToast(
  BuildContext context, {
  required String title,
  required int coins,
  String? message,
}) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) {
    return;
  }
  final colors = context.andillo;
  final reducedMotion = context.andilloReducedMotion;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        animation: reducedMotion ? const AlwaysStoppedAnimation(1) : null,
        backgroundColor: colors.surfaceHi,
        content: Row(
          children: [
            Icon(Icons.emoji_events_outlined, color: colors.amber),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleSmall
                        ?.copyWith(color: colors.text),
                  ),
                  if (message != null)
                    Text(
                      message,
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: colors.textMuted),
                    ),
                ],
              ),
            ),
            if (coins > 0)
              Text(
                '+$coins',
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(color: colors.amber),
              ),
          ],
        ),
      ),
    );
}
