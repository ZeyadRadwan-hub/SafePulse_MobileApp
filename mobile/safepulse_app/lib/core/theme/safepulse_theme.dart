import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'safepulse_colors.dart';

abstract final class SafePulseTheme {
  static ThemeData build({
    required Locale locale,
    bool allowRuntimeFontFetching = true,
  }) {
    GoogleFonts.config.allowRuntimeFetching = allowRuntimeFontFetching;

    final isArabic = locale.languageCode == 'ar';
    final baseScheme = ColorScheme.fromSeed(
      seedColor: SafePulseColors.primaryMint,
      brightness: Brightness.dark,
      primary: SafePulseColors.primaryMint,
      onPrimary: SafePulseColors.textDark,
      secondary: SafePulseColors.secondaryAqua,
      onSecondary: SafePulseColors.textDark,
      surface: SafePulseColors.surfaceCard,
      onSurface: SafePulseColors.textPrimary,
      error: SafePulseColors.statusCritical,
      onError: Colors.white,
    );

    final baseTextTheme = ThemeData.dark(useMaterial3: true).textTheme;
    String? resolvedFontFamily;
    try {
      resolvedFontFamily = isArabic
          ? GoogleFonts.cairo().fontFamily
          : GoogleFonts.plusJakartaSans().fontFamily;
    } catch (_) {
      resolvedFontFamily = null;
    }

    final textTheme = baseTextTheme.apply(
      fontFamily: resolvedFontFamily,
      fontFamilyFallback: const ['Cairo', 'Plus Jakarta Sans', 'sans-serif'],
      bodyColor: SafePulseColors.textPrimary,
      displayColor: SafePulseColors.textPrimary,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      fontFamily: resolvedFontFamily,
      colorScheme: baseScheme,
      scaffoldBackgroundColor: SafePulseColors.backgroundTop,
      textTheme: textTheme,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: SafePulseColors.textPrimary,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: SafePulseColors.surfaceCard.withValues(alpha: 0.9),
        hintStyle: const TextStyle(color: SafePulseColors.textSecondary),
        labelStyle: const TextStyle(color: SafePulseColors.textPrimary),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: SafePulseColors.glassBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: SafePulseColors.glassBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: SafePulseColors.primaryMint,
            width: 1.5,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: SafePulseColors.statusCritical),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(44, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          foregroundColor: SafePulseColors.textDark,
          backgroundColor: SafePulseColors.primaryMint,
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(44, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          side: const BorderSide(color: SafePulseColors.glassBorderStrong),
          foregroundColor: SafePulseColors.textPrimary,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(minimumSize: const Size(44, 44)),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: SafePulseColors.surfaceElevated,
        contentTextStyle: const TextStyle(color: SafePulseColors.textPrimary),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  static TextStyle tabularNumber(TextStyle? base) {
    return (base ?? const TextStyle()).copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }
}
