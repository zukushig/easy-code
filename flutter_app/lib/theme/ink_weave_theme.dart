import 'package:material_ui/material_ui.dart';
import 'ink_weave_tokens.dart';

class InkWeaveTheme {
  const InkWeaveTheme._();

  static ThemeData light() {
    const scheme = ColorScheme.light(
      primary: InkWeaveTokens.lightTextPrimary,
      onPrimary: InkWeaveTokens.lightSurface,
      secondary: InkWeaveTokens.lightTextSecondary,
      onSecondary: InkWeaveTokens.lightSurface,
      tertiary: InkWeaveTokens.lightFocus,
      error: InkWeaveTokens.lightError,
      surface: InkWeaveTokens.lightSurface,
      onSurface: InkWeaveTokens.lightTextPrimary,
      onSurfaceVariant: InkWeaveTokens.lightTextSecondary,
      outline: InkWeaveTokens.lightBorder,
      outlineVariant: InkWeaveTokens.lightSeparator,
      surfaceContainerHighest: InkWeaveTokens.lightSurfaceSecondary,
    );
    return _buildTheme(
        scheme, InkWeaveTokens.lightBackground, Brightness.light);
  }

  static ThemeData dark() {
    const scheme = ColorScheme.dark(
      primary: InkWeaveTokens.darkTextPrimary,
      onPrimary: InkWeaveTokens.darkBackground,
      secondary: InkWeaveTokens.darkTextSecondary,
      onSecondary: InkWeaveTokens.darkBackground,
      tertiary: InkWeaveTokens.darkFocus,
      error: InkWeaveTokens.darkError,
      surface: InkWeaveTokens.darkSurface,
      onSurface: InkWeaveTokens.darkTextPrimary,
      onSurfaceVariant: InkWeaveTokens.darkTextSecondary,
      outline: InkWeaveTokens.darkBorder,
      outlineVariant: InkWeaveTokens.darkSeparator,
      surfaceContainerHighest: InkWeaveTokens.darkSurfaceTertiary,
    );
    return _buildTheme(scheme, InkWeaveTokens.darkBackground, Brightness.dark);
  }

  static ThemeData _buildTheme(
    ColorScheme scheme,
    Color scaffoldBg,
    Brightness brightness,
  ) {
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: scaffoldBg,
      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldBg,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        elevation: 0,
        titleTextStyle: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w600,
          color: scheme.onSurface,
        ),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: InkWeaveTokens.separatorWidth,
        space: InkWeaveTokens.separatorWidth,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: scheme.surface,
        selectedColor: scheme.surfaceContainerHighest,
        side: BorderSide(
          color: scheme.outline.withValues(alpha: 0.4),
          width: InkWeaveTokens.separatorWidth,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(InkWeaveTokens.radiusTag),
        ),
        labelStyle: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: scheme.onSurface,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      ),
      textTheme: TextTheme(
        displayLarge: TextStyle(
          fontSize: 34,
          height: 40 / 34,
          letterSpacing: -0.6,
          fontWeight: FontWeight.w700,
          color: scheme.onSurface,
        ),
        headlineMedium: TextStyle(
          fontSize: 28,
          height: 34 / 28,
          letterSpacing: -0.4,
          fontWeight: FontWeight.w700,
          color: scheme.onSurface,
        ),
        titleLarge: TextStyle(
          fontSize: 22,
          height: 28 / 22,
          letterSpacing: -0.25,
          fontWeight: FontWeight.w600,
          color: scheme.onSurface,
        ),
        titleMedium: TextStyle(
          fontSize: 17,
          height: 24 / 17,
          letterSpacing: -0.1,
          fontWeight: FontWeight.w600,
          color: scheme.onSurface,
        ),
        titleSmall: TextStyle(
          fontSize: 15,
          height: 21 / 15,
          fontWeight: FontWeight.w600,
          color: scheme.onSurface,
        ),
        bodyLarge: TextStyle(
          fontSize: 17,
          height: 27 / 17,
          color: scheme.onSurface,
        ),
        bodyMedium: TextStyle(
          fontSize: 15,
          height: 23 / 15,
          color: scheme.onSurfaceVariant,
        ),
        bodySmall: TextStyle(
          fontSize: 13,
          height: 19 / 13,
          color: scheme.onSurfaceVariant,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
        labelLarge: TextStyle(
          fontSize: 16,
          height: 22 / 16,
          fontWeight: FontWeight.w600,
          color: scheme.onSurface,
        ),
        labelMedium: TextStyle(
          fontSize: 13,
          height: 16 / 13,
          fontWeight: FontWeight.w500,
          color: scheme.onSurface,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
        labelSmall: TextStyle(
          fontSize: 11,
          height: 14 / 11,
          fontWeight: FontWeight.w500,
          color: scheme.onSurfaceVariant,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surface,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(InkWeaveTokens.radiusMedium),
          borderSide: BorderSide(
            color: scheme.outline.withValues(alpha: 0.45),
            width: InkWeaveTokens.separatorWidth,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(InkWeaveTokens.radiusMedium),
          borderSide: BorderSide(
            color: scheme.outline.withValues(alpha: 0.45),
            width: InkWeaveTokens.separatorWidth,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(InkWeaveTokens.radiusMedium),
          borderSide: BorderSide(color: scheme.tertiary, width: 1.5),
        ),
      ),
    );
  }
}
