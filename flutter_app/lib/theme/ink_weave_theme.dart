import 'package:material_ui/material_ui.dart';
import 'ink_weave_tokens.dart';

class InkWeaveTheme {
  const InkWeaveTheme._();

  static ThemeData light() {
    const scheme = ColorScheme.light(
      primary: InkWeaveTokens.lightTextPrimary,
      onPrimary: InkWeaveTokens.lightSurface,
      primaryContainer: InkWeaveTokens.lightSurfaceSecondary,
      onPrimaryContainer: InkWeaveTokens.lightTextPrimary,
      secondary: InkWeaveTokens.lightTextSecondary,
      onSecondary: InkWeaveTokens.lightSurface,
      secondaryContainer: InkWeaveTokens.lightSurfaceSecondary,
      onSecondaryContainer: InkWeaveTokens.lightTextPrimary,
      tertiary: InkWeaveTokens.lightFocus,
      onTertiary: InkWeaveTokens.lightSurface,
      tertiaryContainer: InkWeaveTokens.lightSurfaceSecondary,
      onTertiaryContainer: InkWeaveTokens.lightTextPrimary,
      error: InkWeaveTokens.lightError,
      onError: InkWeaveTokens.lightSurface,
      surface: InkWeaveTokens.lightSurface,
      onSurface: InkWeaveTokens.lightTextPrimary,
      onSurfaceVariant: InkWeaveTokens.lightTextSecondary,
      outline: InkWeaveTokens.lightBorder,
      outlineVariant: InkWeaveTokens.lightSeparator,
      surfaceContainerLowest: InkWeaveTokens.lightSurface,
      surfaceContainerLow: InkWeaveTokens.lightBackground,
      surfaceContainer: InkWeaveTokens.lightSurfaceSecondary,
      surfaceContainerHigh: InkWeaveTokens.lightSurfaceSecondary,
      surfaceContainerHighest: InkWeaveTokens.lightSurfaceSecondary,
    );
    return _buildTheme(
        scheme, InkWeaveTokens.lightBackground, Brightness.light);
  }

  static ThemeData dark() {
    const scheme = ColorScheme.dark(
      primary: InkWeaveTokens.darkTextPrimary,
      onPrimary: InkWeaveTokens.darkBackground,
      primaryContainer: InkWeaveTokens.darkSurfaceTertiary,
      onPrimaryContainer: InkWeaveTokens.darkTextPrimary,
      secondary: InkWeaveTokens.darkTextSecondary,
      onSecondary: InkWeaveTokens.darkBackground,
      secondaryContainer: InkWeaveTokens.darkSurfaceSecondary,
      onSecondaryContainer: InkWeaveTokens.darkTextPrimary,
      tertiary: InkWeaveTokens.darkFocus,
      onTertiary: InkWeaveTokens.darkBackground,
      tertiaryContainer: InkWeaveTokens.darkSurfaceSecondary,
      onTertiaryContainer: InkWeaveTokens.darkTextPrimary,
      error: InkWeaveTokens.darkError,
      onError: InkWeaveTokens.darkBackground,
      surface: InkWeaveTokens.darkSurface,
      onSurface: InkWeaveTokens.darkTextPrimary,
      onSurfaceVariant: InkWeaveTokens.darkTextSecondary,
      outline: InkWeaveTokens.darkBorder,
      outlineVariant: InkWeaveTokens.darkSeparator,
      surfaceContainerLowest: InkWeaveTokens.darkBackground,
      surfaceContainerLow: InkWeaveTokens.darkSurface,
      surfaceContainer: InkWeaveTokens.darkSurfaceSecondary,
      surfaceContainerHigh: InkWeaveTokens.darkSurfaceTertiary,
      surfaceContainerHighest: InkWeaveTokens.darkSurfaceTertiary,
    );
    return _buildTheme(scheme, InkWeaveTokens.darkBackground, Brightness.dark);
  }

  static ThemeData _buildTheme(
    ColorScheme scheme,
    Color scaffoldBg,
    Brightness brightness,
  ) {
    final isDark = brightness == Brightness.dark;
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
          fontFamily: InkWeaveTokens.serifFontFamily,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: scheme.onSurface,
        ),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: InkWeaveTokens.separatorWidth,
        space: InkWeaveTokens.separatorWidth,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return scheme.onPrimary;
          return isDark
              ? InkWeaveTokens.darkTextSecondary
              : InkWeaveTokens.lightTextSecondary;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return scheme.primary;
          return isDark
              ? InkWeaveTokens.darkSurfaceTertiary
              : InkWeaveTokens.lightSurfaceTertiary;
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return Colors.transparent;
          return scheme.outline;
        }),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: scheme.surface,
        selectedColor: scheme.primary,
        checkmarkColor: scheme.onPrimary,
        side: BorderSide(
          color: scheme.outlineVariant,
          width: 0.75,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(InkWeaveTokens.radiusTag),
        ),
        labelStyle: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: scheme.onSurface,
        ),
        secondaryLabelStyle: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: scheme.onPrimary,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      ),
      textTheme: TextTheme(
        // 中文不做负字距，避免挤字；仅保留清晰层级。
        displayLarge: TextStyle(
          fontFamily: InkWeaveTokens.serifFontFamily,
          fontSize: 28,
          height: 36 / 28,
          letterSpacing: 0,
          fontWeight: FontWeight.w700,
          color: scheme.onSurface,
        ),
        headlineMedium: TextStyle(
          fontFamily: InkWeaveTokens.serifFontFamily,
          fontSize: 24,
          height: 32 / 24,
          letterSpacing: 0,
          fontWeight: FontWeight.w700,
          color: scheme.onSurface,
        ),
        titleLarge: TextStyle(
          fontFamily: InkWeaveTokens.serifFontFamily,
          fontSize: 20,
          height: 28 / 20,
          letterSpacing: 0,
          fontWeight: FontWeight.w700,
          color: scheme.onSurface,
        ),
        titleMedium: TextStyle(
          fontSize: 17,
          height: 24 / 17,
          letterSpacing: 0,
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
          fontSize: 16,
          height: 26 / 16,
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
          fontSize: 15,
          height: 21 / 15,
          fontWeight: FontWeight.w600,
          color: scheme.onSurface,
        ),
        labelMedium: TextStyle(
          fontSize: 13,
          height: 17 / 13,
          fontWeight: FontWeight.w500,
          color: scheme.onSurface,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
        labelSmall: TextStyle(
          fontSize: 12,
          height: 16 / 12,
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
            color: scheme.outlineVariant,
            width: 0.75,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(InkWeaveTokens.radiusMedium),
          borderSide: BorderSide(
            color: scheme.outlineVariant,
            width: 0.75,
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
