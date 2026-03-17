import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import './app_tokens.dart';

class AppTheme {
  static ThemeData get light => _buildTheme(
    colors: const AppColorTokens.light(),
    brightness: Brightness.light,
  );

  static ThemeData get dark => _buildTheme(
    colors: const AppColorTokens.dark(),
    brightness: Brightness.dark,
  );

  static ThemeData _buildTheme({
    required AppColorTokens colors,
    required Brightness brightness,
  }) {
    final TextTheme baseText = GoogleFonts.dmSansTextTheme(
      ThemeData(brightness: brightness).textTheme,
    );
    final TextStyle monoBase = GoogleFonts.ibmPlexMono(
      color: colors.textPrimary,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.4,
    ).copyWith(fontFamilyFallback: <String>['sans-serif']);
    final ColorScheme colorScheme =
        ColorScheme.fromSeed(
          seedColor: colors.accent,
          brightness: brightness,
        ).copyWith(
          primary: colors.accent,
          onPrimary: colors.textOnAccent,
          secondary: colors.accent,
          onSecondary: colors.textOnAccent,
          surface: colors.panel,
          onSurface: colors.textPrimary,
          outline: colors.stroke,
          error: colors.urgent,
          onError: colors.textPrimary,
        );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: colors.background,
      colorScheme: colorScheme,
      extensions: <ThemeExtension<dynamic>>[colors],
      iconTheme: IconThemeData(color: colors.textMuted),
      dividerColor: colors.stroke,
      dividerTheme: DividerThemeData(color: colors.stroke, thickness: 1),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: colors.accent,
        selectionColor: colors.accent.withOpacity(0.28),
        selectionHandleColor: colors.accent,
      ),
      textTheme: baseText.copyWith(
        displayLarge: monoBase.copyWith(fontSize: 34),
        headlineMedium: monoBase.copyWith(fontSize: 28),
        headlineSmall: monoBase.copyWith(fontSize: 22),
        titleLarge: baseText.titleLarge?.copyWith(
          color: colors.textPrimary,
          fontWeight: FontWeight.w500,
          letterSpacing: -0.3,
        ),
        titleMedium: baseText.titleMedium?.copyWith(
          color: colors.textPrimary,
          fontWeight: FontWeight.w500,
        ),
        titleSmall: baseText.titleSmall?.copyWith(
          color: colors.textPrimary,
          fontWeight: FontWeight.w400,
          letterSpacing: 0.6,
        ),
        bodyLarge: baseText.bodyLarge?.copyWith(
          color: colors.textPrimary,
          height: 1.45,
          fontWeight: FontWeight.w300,
        ),
        bodyMedium: baseText.bodyMedium?.copyWith(
          color: colors.textMuted,
          height: 1.45,
          fontWeight: FontWeight.w300,
        ),
        bodySmall: baseText.bodySmall?.copyWith(
          color: colors.textSoft,
          fontWeight: FontWeight.w300,
        ),
        labelLarge: GoogleFonts.dmSans(
          color: colors.textPrimary,
          fontSize: 12,
          fontWeight: FontWeight.w400,
          letterSpacing: 0.9,
        ).copyWith(fontFamilyFallback: <String>['sans-serif']),
        labelMedium: GoogleFonts.ibmPlexMono(
          color: colors.textMuted,
          fontSize: 11,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.8,
        ).copyWith(fontFamilyFallback: <String>['sans-serif']),
      ).apply(fontFamilyFallback: <String>['sans-serif']),
      cardTheme: CardThemeData(
        color: colors.panel,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.card,
          side: BorderSide(color: colors.stroke),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colors.panel,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.card,
          side: BorderSide(color: colors.stroke),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.panel,
        hintStyle: GoogleFonts.dmSans(
          color: colors.textSoft,
          fontSize: 14,
          fontWeight: FontWeight.w300,
        ),
        labelStyle: GoogleFonts.dmSans(
          color: colors.textMuted,
          fontSize: 13,
          fontWeight: FontWeight.w400,
        ),
        prefixIconColor: colors.textMuted,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
        border: OutlineInputBorder(
          borderRadius: AppRadius.card,
          borderSide: BorderSide(color: colors.stroke),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.card,
          borderSide: BorderSide(color: colors.stroke),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.card,
          borderSide: BorderSide(color: colors.strokeStrong),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(0, 52),
          elevation: 0,
          backgroundColor: colors.accent,
          foregroundColor: colors.textOnAccent,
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
          foregroundColor: colors.textPrimary,
          side: BorderSide(color: colors.stroke),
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
          foregroundColor: colors.textPrimary,
          textStyle: GoogleFonts.dmSans(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.5,
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colors.panelElevated,
        disabledColor: colors.panel,
        selectedColor: colors.accentBackground,
        secondarySelectedColor: colors.accentBackground,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.pill,
          side: BorderSide(color: colors.stroke),
        ),
        labelStyle: GoogleFonts.ibmPlexMono(
          color: colors.textMuted,
          fontSize: 11,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.8,
        ),
        side: BorderSide(color: colors.stroke),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colors.panel,
        indicatorColor: Colors.transparent,
        labelTextStyle: WidgetStatePropertyAll<TextStyle>(
          GoogleFonts.dmSans(
            color: colors.textPrimary,
            fontSize: 11,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.4,
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: colors.panel,
        contentTextStyle: TextStyle(color: colors.textPrimary),
      ),
    );
  }
}
