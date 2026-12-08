import 'package:andillo/app/theme/sakura_palette.dart';
import 'package:andillo/app/theme/theme_extensions.dart';
import 'package:material_ui/material_ui.dart';

abstract final class AndilloTheme {
  static ThemeData dark() {
    final colorScheme =
        ColorScheme.fromSeed(
          seedColor: SakuraPalette.sakura,
          brightness: Brightness.dark,
        ).copyWith(
          primary: SakuraPalette.sakura,
          onPrimary: SakuraPalette.bg,
          secondary: SakuraPalette.lavender,
          onSecondary: SakuraPalette.bg,
          surface: SakuraPalette.surface,
          onSurface: SakuraPalette.text,
          outline: SakuraPalette.border,
          error: SakuraPalette.coral,
        );

    final base = ThemeData(
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: SakuraPalette.bg,
      fontFamily: 'TikTokSans',
      fontFamilyFallback: const ['NotoSansJP'],
      extensions: const [AndilloColors.dark],
      appBarTheme: const AppBarTheme(
        backgroundColor: SakuraPalette.bg,
        foregroundColor: SakuraPalette.text,
        elevation: 0,
        centerTitle: false,
      ),
      dividerColor: SakuraPalette.border,
    );

    final textTheme = base.textTheme
        .apply(
          fontFamily: 'TikTokSans',
          fontFamilyFallback: const ['NotoSansJP'],
          bodyColor: SakuraPalette.text,
          displayColor: SakuraPalette.text,
        )
        .copyWith(
          displayLarge: _display(base.textTheme.displayLarge, 56),
          displayMedium: _display(base.textTheme.displayMedium, 44),
          displaySmall: _display(base.textTheme.displaySmall, 36),
          headlineLarge: _display(base.textTheme.headlineLarge, 28),
          headlineMedium: _display(base.textTheme.headlineMedium, 24),
          headlineSmall: _display(base.textTheme.headlineSmall, 20),
          titleLarge: base.textTheme.titleLarge?.copyWith(
            fontFamily: 'TikTokSans',
            fontFamilyFallback: const ['NotoSansJP'],
            fontWeight: FontWeight.w600,
            color: SakuraPalette.text,
          ),
          bodyLarge: base.textTheme.bodyLarge?.copyWith(
            fontFamily: 'TikTokSans',
            fontFamilyFallback: const ['NotoSansJP'],
            height: 1.4,
            color: SakuraPalette.text,
          ),
          bodyMedium: base.textTheme.bodyMedium?.copyWith(
            fontFamily: 'TikTokSans',
            fontFamilyFallback: const ['NotoSansJP'],
            height: 1.4,
            color: SakuraPalette.text,
          ),
          bodySmall: base.textTheme.bodySmall?.copyWith(
            fontFamily: 'TikTokSans',
            fontFamilyFallback: const ['NotoSansJP'],
            color: SakuraPalette.textMuted,
          ),
          labelLarge: base.textTheme.labelLarge?.copyWith(
            fontFamily: 'TikTokSans',
            fontFamilyFallback: const ['NotoSansJP'],
            fontWeight: FontWeight.w600,
          ),
        );

    return base.copyWith(textTheme: textTheme);
  }

  static TextStyle? _display(TextStyle? style, double size) {
    return style?.copyWith(
      fontFamily: 'KomikaDisplay',
      fontWeight: FontWeight.w700,
      fontSize: size,
      letterSpacing: 0.6,
      color: SakuraPalette.text,
    );
  }
}
