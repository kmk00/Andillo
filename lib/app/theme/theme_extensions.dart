import 'package:andillo/app/theme/crocodile_palette.dart';
import 'package:material_ui/material_ui.dart';

@immutable
class AndilloColors extends ThemeExtension<AndilloColors> {
  const AndilloColors({
    required this.bgDeep,
    required this.bg,
    required this.surface,
    required this.surfaceAlt,
    required this.surfaceHi,
    required this.border,
    required this.text,
    required this.textMuted,
    required this.textFaint,
    required this.primary,
    required this.primaryStrong,
    required this.primarySoft,
    required this.secondary,
    required this.cream,
    required this.amber,
    required this.coral,
    required this.sky,
  });

  static const dark = AndilloColors(
    bgDeep: CrocodilePalette.bgDeep,
    bg: CrocodilePalette.bg,
    surface: CrocodilePalette.surface,
    surfaceAlt: CrocodilePalette.surfaceAlt,
    surfaceHi: CrocodilePalette.surfaceHi,
    border: CrocodilePalette.border,
    text: CrocodilePalette.text,
    textMuted: CrocodilePalette.textMuted,
    textFaint: CrocodilePalette.textFaint,
    primary: CrocodilePalette.primary,
    primaryStrong: CrocodilePalette.primaryStrong,
    primarySoft: CrocodilePalette.primarySoft,
    secondary: CrocodilePalette.secondary,
    cream: CrocodilePalette.cream,
    amber: CrocodilePalette.amber,
    coral: CrocodilePalette.coral,
    sky: CrocodilePalette.sky,
  );

  final Color bgDeep;
  final Color bg;
  final Color surface;
  final Color surfaceAlt;
  final Color surfaceHi;
  final Color border;
  final Color text;
  final Color textMuted;
  final Color textFaint;
  final Color primary;
  final Color primaryStrong;
  final Color primarySoft;
  final Color secondary;
  final Color cream;
  final Color amber;
  final Color coral;
  final Color sky;

  @override
  AndilloColors copyWith({
    Color? bgDeep,
    Color? bg,
    Color? surface,
    Color? surfaceAlt,
    Color? surfaceHi,
    Color? border,
    Color? text,
    Color? textMuted,
    Color? textFaint,
    Color? primary,
    Color? primaryStrong,
    Color? primarySoft,
    Color? secondary,
    Color? cream,
    Color? amber,
    Color? coral,
    Color? sky,
  }) {
    return AndilloColors(
      bgDeep: bgDeep ?? this.bgDeep,
      bg: bg ?? this.bg,
      surface: surface ?? this.surface,
      surfaceAlt: surfaceAlt ?? this.surfaceAlt,
      surfaceHi: surfaceHi ?? this.surfaceHi,
      border: border ?? this.border,
      text: text ?? this.text,
      textMuted: textMuted ?? this.textMuted,
      textFaint: textFaint ?? this.textFaint,
      primary: primary ?? this.primary,
      primaryStrong: primaryStrong ?? this.primaryStrong,
      primarySoft: primarySoft ?? this.primarySoft,
      secondary: secondary ?? this.secondary,
      cream: cream ?? this.cream,
      amber: amber ?? this.amber,
      coral: coral ?? this.coral,
      sky: sky ?? this.sky,
    );
  }

  @override
  AndilloColors lerp(AndilloColors? other, double t) {
    if (other == null) {
      return this;
    }

    return AndilloColors(
      bgDeep: Color.lerp(bgDeep, other.bgDeep, t)!,
      bg: Color.lerp(bg, other.bg, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceAlt: Color.lerp(surfaceAlt, other.surfaceAlt, t)!,
      surfaceHi: Color.lerp(surfaceHi, other.surfaceHi, t)!,
      border: Color.lerp(border, other.border, t)!,
      text: Color.lerp(text, other.text, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      textFaint: Color.lerp(textFaint, other.textFaint, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      primaryStrong: Color.lerp(primaryStrong, other.primaryStrong, t)!,
      primarySoft: Color.lerp(primarySoft, other.primarySoft, t)!,
      secondary: Color.lerp(secondary, other.secondary, t)!,
      cream: Color.lerp(cream, other.cream, t)!,
      amber: Color.lerp(amber, other.amber, t)!,
      coral: Color.lerp(coral, other.coral, t)!,
      sky: Color.lerp(sky, other.sky, t)!,
    );
  }
}

abstract final class AndilloSpacing {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 16.0;
  static const lg = 24.0;
  static const xl = 32.0;
  static const xxl = 48.0;
}

abstract final class AndilloRadii {
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
  static const pill = 999.0;
}

extension AndilloThemeContext on BuildContext {
  AndilloColors get andillo => Theme.of(this).extension<AndilloColors>()!;
}
