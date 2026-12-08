import 'package:andillo/app/theme/sakura_palette.dart';
import 'package:material_ui/material_ui.dart';

@immutable
class AndilloColors extends ThemeExtension<AndilloColors> {
  const AndilloColors({
    required this.bg,
    required this.surface,
    required this.surfaceAlt,
    required this.surfaceHi,
    required this.border,
    required this.text,
    required this.textMuted,
    required this.textFaint,
    required this.sakura,
    required this.sakuraStrong,
    required this.sakuraSoft,
    required this.lavender,
    required this.mint,
    required this.amber,
    required this.coral,
    required this.sky,
  });

  static const dark = AndilloColors(
    bg: SakuraPalette.bg,
    surface: SakuraPalette.surface,
    surfaceAlt: SakuraPalette.surfaceAlt,
    surfaceHi: SakuraPalette.surfaceHi,
    border: SakuraPalette.border,
    text: SakuraPalette.text,
    textMuted: SakuraPalette.textMuted,
    textFaint: SakuraPalette.textFaint,
    sakura: SakuraPalette.sakura,
    sakuraStrong: SakuraPalette.sakuraStrong,
    sakuraSoft: SakuraPalette.sakuraSoft,
    lavender: SakuraPalette.lavender,
    mint: SakuraPalette.mint,
    amber: SakuraPalette.amber,
    coral: SakuraPalette.coral,
    sky: SakuraPalette.sky,
  );

  final Color bg;
  final Color surface;
  final Color surfaceAlt;
  final Color surfaceHi;
  final Color border;
  final Color text;
  final Color textMuted;
  final Color textFaint;
  final Color sakura;
  final Color sakuraStrong;
  final Color sakuraSoft;
  final Color lavender;
  final Color mint;
  final Color amber;
  final Color coral;
  final Color sky;

  @override
  AndilloColors copyWith({
    Color? bg,
    Color? surface,
    Color? surfaceAlt,
    Color? surfaceHi,
    Color? border,
    Color? text,
    Color? textMuted,
    Color? textFaint,
    Color? sakura,
    Color? sakuraStrong,
    Color? sakuraSoft,
    Color? lavender,
    Color? mint,
    Color? amber,
    Color? coral,
    Color? sky,
  }) {
    return AndilloColors(
      bg: bg ?? this.bg,
      surface: surface ?? this.surface,
      surfaceAlt: surfaceAlt ?? this.surfaceAlt,
      surfaceHi: surfaceHi ?? this.surfaceHi,
      border: border ?? this.border,
      text: text ?? this.text,
      textMuted: textMuted ?? this.textMuted,
      textFaint: textFaint ?? this.textFaint,
      sakura: sakura ?? this.sakura,
      sakuraStrong: sakuraStrong ?? this.sakuraStrong,
      sakuraSoft: sakuraSoft ?? this.sakuraSoft,
      lavender: lavender ?? this.lavender,
      mint: mint ?? this.mint,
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
      bg: Color.lerp(bg, other.bg, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceAlt: Color.lerp(surfaceAlt, other.surfaceAlt, t)!,
      surfaceHi: Color.lerp(surfaceHi, other.surfaceHi, t)!,
      border: Color.lerp(border, other.border, t)!,
      text: Color.lerp(text, other.text, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      textFaint: Color.lerp(textFaint, other.textFaint, t)!,
      sakura: Color.lerp(sakura, other.sakura, t)!,
      sakuraStrong: Color.lerp(sakuraStrong, other.sakuraStrong, t)!,
      sakuraSoft: Color.lerp(sakuraSoft, other.sakuraSoft, t)!,
      lavender: Color.lerp(lavender, other.lavender, t)!,
      mint: Color.lerp(mint, other.mint, t)!,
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
