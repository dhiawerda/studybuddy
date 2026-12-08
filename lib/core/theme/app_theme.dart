import 'package:flutter/material.dart';

/// Material 3 theme built from the StudyBuddy Stitch design system:
/// indigo primary, teal secondary, warm off-white surfaces,
/// Plus Jakarta Sans for headings and Inter for text.
abstract final class AppTheme {
  static const String _headingFont = 'PlusJakartaSans';
  static const String _bodyFont = 'Inter';

  static const ColorScheme _colors = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF4A5D8F),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFDAE2FF),
    onPrimaryContainer: Color(0xFF324576),
    secondary: Color(0xFF276863),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFAEEEE8),
    onSecondaryContainer: Color(0xFF2E6E69),
    tertiary: Color(0xFF3D4A37),
    onTertiary: Color(0xFFFFFFFF),
    tertiaryContainer: Color(0xFFD8E7CD),
    onTertiaryContainer: Color(0xFF3E4A37),
    error: Color(0xFFBA1A1A),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFFFDAD6),
    onErrorContainer: Color(0xFF93000A),
    surface: Color(0xFFFAF9F6),
    onSurface: Color(0xFF1A1C1A),
    onSurfaceVariant: Color(0xFF44464F),
    surfaceDim: Color(0xFFDBDAD7),
    surfaceBright: Color(0xFFFAF9F6),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFF4F3F0),
    surfaceContainer: Color(0xFFEFEEEB),
    surfaceContainerHigh: Color(0xFFE9E8E5),
    surfaceContainerHighest: Color(0xFFE3E2DF),
    outline: Color(0xFF757780),
    outlineVariant: Color(0xFFC5C6D0),
    inverseSurface: Color(0xFF2F312F),
    onInverseSurface: Color(0xFFF2F1EE),
    inversePrimary: Color(0xFFB2C5FE),
    surfaceTint: Color(0xFF4A5D8F),
  );

  static const TextTheme _text = TextTheme(
    headlineLarge: TextStyle(
      fontFamily: _headingFont,
      fontSize: 32,
      height: 40 / 32,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.32,
    ),
    headlineMedium: TextStyle(
      fontFamily: _headingFont,
      fontSize: 28,
      height: 36 / 28,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.28,
    ),
    headlineSmall: TextStyle(
      fontFamily: _headingFont,
      fontSize: 24,
      height: 32 / 24,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.24,
    ),
    titleLarge: TextStyle(
      fontFamily: _headingFont,
      fontSize: 20,
      height: 28 / 20,
      fontWeight: FontWeight.w600,
    ),
    titleMedium: TextStyle(
      fontFamily: _bodyFont,
      fontSize: 16,
      height: 24 / 16,
      fontWeight: FontWeight.w600,
    ),
    titleSmall: TextStyle(
      fontFamily: _bodyFont,
      fontSize: 14,
      height: 20 / 14,
      fontWeight: FontWeight.w600,
    ),
    bodyLarge: TextStyle(fontFamily: _bodyFont, fontSize: 16, height: 1.5),
    bodyMedium: TextStyle(fontFamily: _bodyFont, fontSize: 14, height: 20 / 14),
    bodySmall: TextStyle(fontFamily: _bodyFont, fontSize: 12, height: 1.5),
    labelLarge: TextStyle(
      fontFamily: _bodyFont,
      fontSize: 14,
      height: 20 / 14,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.14,
    ),
    labelMedium: TextStyle(
      fontFamily: _bodyFont,
      fontSize: 12,
      height: 16 / 12,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.24,
    ),
    labelSmall: TextStyle(
      fontFamily: _bodyFont,
      fontSize: 11,
      height: 14 / 11,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.33,
    ),
  );

  static const _pill = StadiumBorder();
  static const _buttonSize = Size.fromHeight(52);
  static const _buttonText = TextStyle(
    fontFamily: _bodyFont,
    fontSize: 16,
    fontWeight: FontWeight.w500,
  );

  static OutlineInputBorder _fieldBorder(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: color, width: width),
      );

  static ThemeData light() {
    final text = _text.apply(
      bodyColor: _colors.onSurface,
      displayColor: _colors.onSurface,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: _colors,
      fontFamily: _bodyFont,
      textTheme: text,
      scaffoldBackgroundColor: _colors.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: _colors.surface,
        foregroundColor: _colors.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: text.titleLarge,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: _colors.surfaceContainerLowest,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        hintStyle: text.bodyLarge?.copyWith(color: _colors.outline),
        helperStyle: text.bodySmall?.copyWith(color: _colors.onSurfaceVariant),
        errorStyle: text.bodySmall?.copyWith(color: _colors.error),
        prefixIconColor: _colors.onSurfaceVariant,
        suffixIconColor: _colors.onSurfaceVariant,
        border: _fieldBorder(_colors.outlineVariant),
        enabledBorder: _fieldBorder(_colors.outlineVariant),
        focusedBorder: _fieldBorder(_colors.primary, 2),
        errorBorder: _fieldBorder(_colors.error),
        focusedErrorBorder: _fieldBorder(_colors.error, 2),
        disabledBorder: _fieldBorder(_colors.outlineVariant),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: _buttonSize,
          shape: _pill,
          textStyle: _buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: _buttonSize,
          shape: _pill,
          textStyle: _buttonText,
          side: BorderSide(color: _colors.outlineVariant),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: _colors.primary,
          textStyle: text.labelLarge?.copyWith(fontSize: 15),
        ),
      ),
      // Underline tabs, as in the Stitch study hub screens.
      tabBarTheme: TabBarThemeData(
        labelColor: _colors.primary,
        unselectedLabelColor: _colors.onSurfaceVariant,
        labelStyle: text.labelLarge?.copyWith(fontSize: 15),
        unselectedLabelStyle: text.labelLarge?.copyWith(fontSize: 15),
        indicator: UnderlineTabIndicator(
          borderSide: BorderSide(color: _colors.primary, width: 3),
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: _colors.outlineVariant,
      ),
      cardTheme: CardThemeData(
        color: _colors.surfaceContainerLow,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: _colors.inverseSurface,
        contentTextStyle: text.bodyMedium?.copyWith(
          color: _colors.onInverseSurface,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
