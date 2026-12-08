import 'dart:ui';

import 'package:andillo/app/theme/theme_extensions.dart';
import 'package:material_ui/material_ui.dart';

/// Reusable translucent surface for the liquid-glass visual system.
///
/// By default it relies on the single blurred banner layer underneath and only
/// adds a cheap translucent tint. Set [blurred] for the rare focal panel where
/// a little extra frosting is worth one additional backdrop filter.
class GlassSurface extends StatelessWidget {
  const GlassSurface({
    required this.child,
    this.padding,
    this.radius = AndilloRadii.lg,
    this.tint,
    this.borderColor,
    this.blurred = false,
    this.blurSigma = AndilloGlass.panelBlurSigma,
    this.highlight = true,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double radius;
  final Color? tint;
  final Color? borderColor;
  final bool blurred;
  final double blurSigma;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;
    final highContrast = MediaQuery.maybeOf(context)?.highContrast ?? false;
    final borderRadius = BorderRadius.circular(radius);
    final fill = (tint ?? colors.surface).withValues(
      alpha: highContrast
          ? AndilloGlass.highContrastPanelTintAlpha
          : AndilloGlass.panelTintAlpha,
    );

    Widget surface = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.alphaBlend(
              Colors.white.withValues(alpha: highContrast ? 0.06 : 0.10),
              fill,
            ),
            fill,
            Color.alphaBlend(
              Colors.black.withValues(alpha: highContrast ? 0.22 : 0.14),
              fill,
            ),
          ],
        ),
        border: Border.all(
          color:
              borderColor ??
              colors.primary.withValues(
                alpha: highContrast ? 0.55 : AndilloGlass.borderAlpha,
              ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: AndilloGlass.shadowAlpha),
            blurRadius: 26,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Stack(
        children: [
          Padding(padding: padding ?? EdgeInsets.zero, child: child),
          if (highlight)
            Positioned(
              top: 1,
              left: 14,
              right: 14,
              child: IgnorePointer(
                child: Container(
                  height: 1,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(1),
                    gradient: LinearGradient(
                      colors: [
                        Colors.white.withValues(alpha: 0),
                        Colors.white.withValues(
                          alpha: AndilloGlass.highlightAlpha,
                        ),
                        Colors.white.withValues(alpha: 0),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );

    if (blurred) {
      surface = BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
        child: surface,
      );
    }

    return ClipRRect(borderRadius: borderRadius, child: surface);
  }
}
