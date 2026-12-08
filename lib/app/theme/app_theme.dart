import 'package:andillo/app/theme/theme_extensions.dart';
import 'package:material_ui/material_ui.dart';

abstract final class AndilloTheme {
  static ThemeData dark({bool highContrast = false}) {
    final tokens = highContrast
        ? AndilloColors.highContrast
        : AndilloColors.dark;
    final colorScheme =
        ColorScheme.fromSeed(
          seedColor: tokens.primary,
          brightness: Brightness.dark,
        ).copyWith(
          primary: tokens.primary,
          onPrimary: tokens.bgDeep,
          secondary: tokens.secondary,
          onSecondary: tokens.bgDeep,
          surface: tokens.surface,
          onSurface: tokens.text,
          outline: tokens.border,
          error: tokens.coral,
        );

    final base = ThemeData(
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: tokens.bg,
      fontFamily: 'TikTokSans',
      fontFamilyFallback: const ['NotoSansJP'],
      extensions: [tokens],
      appBarTheme: AppBarTheme(
        backgroundColor: tokens.bg,
        foregroundColor: tokens.text,
        elevation: 0,
        centerTitle: false,
      ),
      dividerColor: tokens.border,
    );

    final textTheme = base.textTheme
        .apply(
          fontFamily: 'TikTokSans',
          fontFamilyFallback: const ['NotoSansJP'],
          bodyColor: tokens.text,
          displayColor: tokens.text,
        )
        .copyWith(
          displayLarge: _display(base.textTheme.displayLarge, 56, tokens.text),
          displayMedium: _display(
            base.textTheme.displayMedium,
            44,
            tokens.text,
          ),
          displaySmall: _display(base.textTheme.displaySmall, 36, tokens.text),
          headlineLarge: _display(
            base.textTheme.headlineLarge,
            28,
            tokens.text,
          ),
          headlineMedium: _display(
            base.textTheme.headlineMedium,
            24,
            tokens.text,
          ),
          headlineSmall: _display(
            base.textTheme.headlineSmall,
            20,
            tokens.text,
          ),
          titleLarge: base.textTheme.titleLarge?.copyWith(
            fontFamily: 'TikTokSans',
            fontFamilyFallback: const ['NotoSansJP'],
            fontWeight: FontWeight.w600,
            color: tokens.text,
          ),
          bodyLarge: base.textTheme.bodyLarge?.copyWith(
            fontFamily: 'TikTokSans',
            fontFamilyFallback: const ['NotoSansJP'],
            height: 1.4,
            color: tokens.text,
          ),
          bodyMedium: base.textTheme.bodyMedium?.copyWith(
            fontFamily: 'TikTokSans',
            fontFamilyFallback: const ['NotoSansJP'],
            height: 1.4,
            color: tokens.text,
          ),
          bodySmall: base.textTheme.bodySmall?.copyWith(
            fontFamily: 'TikTokSans',
            fontFamilyFallback: const ['NotoSansJP'],
            color: tokens.textMuted,
          ),
          labelLarge: base.textTheme.labelLarge?.copyWith(
            fontFamily: 'TikTokSans',
            fontFamilyFallback: const ['NotoSansJP'],
            fontWeight: FontWeight.w600,
          ),
        );

    return base.copyWith(
      textTheme: textTheme,
      dividerTheme: DividerThemeData(
        color: tokens.border,
        thickness: 1,
        space: 1,
      ),
      scrollbarTheme: ScrollbarThemeData(
        thumbColor: WidgetStatePropertyAll(tokens.primary),
        trackColor: WidgetStatePropertyAll(tokens.surfaceAlt),
        radius: const Radius.circular(999),
        thickness: const WidgetStatePropertyAll(6),
      ),
    );
  }

  static TextStyle? _display(TextStyle? style, double size, Color color) {
    return style?.copyWith(
      fontFamily: 'KomikaDisplay',
      fontWeight: FontWeight.w700,
      fontSize: size,
      letterSpacing: 0.6,
      color: color,
    );
  }
}
