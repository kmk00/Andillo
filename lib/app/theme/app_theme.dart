import 'package:andillo/app/theme/crocodile_palette.dart';
import 'package:andillo/app/theme/theme_extensions.dart';
import 'package:material_ui/material_ui.dart';

abstract final class AndilloTheme {
  static ThemeData dark() {
    final colorScheme =
        ColorScheme.fromSeed(
          seedColor: CrocodilePalette.primary,
          brightness: Brightness.dark,
        ).copyWith(
          primary: CrocodilePalette.primary,
          onPrimary: CrocodilePalette.bgDeep,
          secondary: CrocodilePalette.secondary,
          onSecondary: CrocodilePalette.bgDeep,
          surface: CrocodilePalette.surface,
          onSurface: CrocodilePalette.text,
          outline: CrocodilePalette.border,
          error: CrocodilePalette.coral,
        );

    final base = ThemeData(
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: CrocodilePalette.bg,
      fontFamily: 'TikTokSans',
      fontFamilyFallback: const ['NotoSansJP'],
      extensions: const [AndilloColors.dark],
      appBarTheme: const AppBarTheme(
        backgroundColor: CrocodilePalette.bg,
        foregroundColor: CrocodilePalette.text,
        elevation: 0,
        centerTitle: false,
      ),
      dividerColor: CrocodilePalette.border,
    );

    final textTheme = base.textTheme
        .apply(
          fontFamily: 'TikTokSans',
          fontFamilyFallback: const ['NotoSansJP'],
          bodyColor: CrocodilePalette.text,
          displayColor: CrocodilePalette.text,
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
            color: CrocodilePalette.text,
          ),
          bodyLarge: base.textTheme.bodyLarge?.copyWith(
            fontFamily: 'TikTokSans',
            fontFamilyFallback: const ['NotoSansJP'],
            height: 1.4,
            color: CrocodilePalette.text,
          ),
          bodyMedium: base.textTheme.bodyMedium?.copyWith(
            fontFamily: 'TikTokSans',
            fontFamilyFallback: const ['NotoSansJP'],
            height: 1.4,
            color: CrocodilePalette.text,
          ),
          bodySmall: base.textTheme.bodySmall?.copyWith(
            fontFamily: 'TikTokSans',
            fontFamilyFallback: const ['NotoSansJP'],
            color: CrocodilePalette.textMuted,
          ),
          labelLarge: base.textTheme.labelLarge?.copyWith(
            fontFamily: 'TikTokSans',
            fontFamilyFallback: const ['NotoSansJP'],
            fontWeight: FontWeight.w600,
          ),
        );

    return base.copyWith(
      textTheme: textTheme,
      dividerTheme: const DividerThemeData(
        color: CrocodilePalette.border,
        thickness: 1,
        space: 1,
      ),
      scrollbarTheme: const ScrollbarThemeData(
        thumbColor: WidgetStatePropertyAll(CrocodilePalette.primary),
        trackColor: WidgetStatePropertyAll(CrocodilePalette.surfaceAlt),
        radius: Radius.circular(999),
        thickness: WidgetStatePropertyAll(6),
      ),
    );
  }

  static TextStyle? _display(TextStyle? style, double size) {
    return style?.copyWith(
      fontFamily: 'KomikaDisplay',
      fontWeight: FontWeight.w700,
      fontSize: size,
      letterSpacing: 0.6,
      color: CrocodilePalette.text,
    );
  }
}
