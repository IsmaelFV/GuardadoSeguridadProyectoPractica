import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_tokens.dart';

class AppTheme {
  static ThemeData get dark {
    final TextTheme baseText = GoogleFonts.dmSansTextTheme(
      ThemeData.light().textTheme,
    );
    final TextStyle monoBase = GoogleFonts.ibmPlexMono(
      color: AppColors.textPrimary,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.4,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.light(
        primary: AppColors.accent,
        secondary: AppColors.accent,
        surface: AppColors.panel,
        error: AppColors.urgent,
        onPrimary: AppColors.textPrimary,
        onSecondary: AppColors.textPrimary,
        onSurface: AppColors.textPrimary,
      ),
      textTheme: baseText.copyWith(
        displayLarge: monoBase.copyWith(fontSize: 34),
        headlineMedium: monoBase.copyWith(fontSize: 28),
        headlineSmall: monoBase.copyWith(fontSize: 22),
        titleLarge: baseText.titleLarge?.copyWith(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w500,
          letterSpacing: -0.3,
        ),
        titleMedium: baseText.titleMedium?.copyWith(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w500,
        ),
        titleSmall: baseText.titleSmall?.copyWith(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w400,
          letterSpacing: 0.6,
        ),
        bodyLarge: baseText.bodyLarge?.copyWith(
          color: AppColors.textPrimary,
          height: 1.45,
          fontWeight: FontWeight.w300,
        ),
        bodyMedium: baseText.bodyMedium?.copyWith(
          color: AppColors.textMuted,
          height: 1.45,
          fontWeight: FontWeight.w300,
        ),
        bodySmall: baseText.bodySmall?.copyWith(
          color: AppColors.textSoft,
          fontWeight: FontWeight.w300,
        ),
        labelLarge: GoogleFonts.dmSans(
          color: AppColors.textPrimary,
          fontSize: 12,
          fontWeight: FontWeight.w400,
          letterSpacing: 0.9,
        ),
        labelMedium: GoogleFonts.ibmPlexMono(
          color: AppColors.textMuted,
          fontSize: 11,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.8,
        ),
      ),
      dividerColor: AppColors.stroke,
      cardTheme: CardThemeData(
        color: AppColors.panel,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.card,
          side: const BorderSide(color: AppColors.stroke),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.panel,
        hintStyle: GoogleFonts.dmSans(
          color: AppColors.textSoft,
          fontSize: 14,
          fontWeight: FontWeight.w300,
        ),
        labelStyle: GoogleFonts.dmSans(
          color: AppColors.textMuted,
          fontSize: 13,
          fontWeight: FontWeight.w400,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
        border: OutlineInputBorder(
          borderRadius: AppRadius.card,
          borderSide: const BorderSide(color: AppColors.stroke),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.card,
          borderSide: const BorderSide(color: AppColors.stroke),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.card,
          borderSide: const BorderSide(color: AppColors.strokeStrong),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(0, 52),
          elevation: 0,
          backgroundColor: AppColors.accent,
          foregroundColor: AppColors.textPrimary,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(borderRadius: AppRadius.card),
          textStyle: GoogleFonts.dmSans(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 52),
          foregroundColor: AppColors.textPrimary,
          side: const BorderSide(color: AppColors.stroke),
          shape: RoundedRectangleBorder(borderRadius: AppRadius.card),
          textStyle: GoogleFonts.dmSans(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.5,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.textPrimary,
          textStyle: GoogleFonts.dmSans(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.5,
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.panelElevated,
        disabledColor: AppColors.panel,
        selectedColor: AppColors.accentBackground,
        secondarySelectedColor: AppColors.accentBackground,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadius.pill,
          side: BorderSide(color: AppColors.stroke),
        ),
        labelStyle: GoogleFonts.ibmPlexMono(
          color: AppColors.textMuted,
          fontSize: 11,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.8,
        ),
        side: const BorderSide(color: AppColors.stroke),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.panel,
        indicatorColor: Colors.transparent,
        labelTextStyle: WidgetStatePropertyAll<TextStyle>(
          GoogleFonts.dmSans(
            color: AppColors.textPrimary,
            fontSize: 11,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.4,
          ),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: AppColors.panel,
        contentTextStyle: TextStyle(color: AppColors.textPrimary),
      ),
    );
  }
}
