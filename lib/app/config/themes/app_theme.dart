import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:project_management/app/constans/app_constants.dart';

/// Urban light UI theme — minimal, functional, no decoration
class AppTheme {
  static ThemeData get basic => ThemeData(
        fontFamily: GoogleFonts.dmSans().fontFamily,
        brightness: Brightness.light,
        scaffoldBackgroundColor: kBgRoot,
        canvasColor: kBgRoot,
        cardColor: kBgSurface,
        dividerColor: kBorder,
        primaryColor: kAccent,
        colorScheme: const ColorScheme.light(
          primary: kAccent,
          onPrimary: Color(0xFFFFFFFF),
          surface: kBgSurface,
          onSurface: kTextHi,
          secondary: kAccent,
          onSecondary: Color(0xFFFFFFFF),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: kAccent,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(kBorderRadius),
            ),
            textStyle: GoogleFonts.dmSans(
              fontWeight: FontWeight.w700,
              letterSpacing: 0.08 * 14,
            ),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: kTextMid,
          ),
        ),
        iconTheme: const IconThemeData(
          color: kTextMid,
          size: 20,
        ),
        dividerTheme: const DividerThemeData(
          color: kBorder,
          thickness: 1,
        ),
        cardTheme: CardThemeData(
          color: kBgSurface,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(kBorderRadius),
            side: const BorderSide(color: kBorder, width: 1),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: kBgSurface,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(kBorderRadius),
            borderSide: const BorderSide(color: kBorder, width: 1),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(kBorderRadius),
            borderSide: const BorderSide(color: kBorder, width: 1),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(kBorderRadius),
            borderSide: const BorderSide(color: kBorderActive, width: 1),
          ),
          hintStyle: const TextStyle(color: kTextLo),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
        textTheme: TextTheme(
          bodyLarge:
              GoogleFonts.dmSans(color: kTextHi, fontWeight: FontWeight.w400),
          bodyMedium:
              GoogleFonts.dmSans(color: kTextHi, fontWeight: FontWeight.w400),
          bodySmall: GoogleFonts.dmSans(color: kTextMid, fontSize: 12),
          titleLarge: GoogleFonts.ibmPlexMono(
              color: kTextHi, fontWeight: FontWeight.w600),
          titleMedium:
              GoogleFonts.dmSans(color: kTextHi, fontWeight: FontWeight.w500),
          titleSmall: GoogleFonts.dmSans(
              color: kTextMid, fontWeight: FontWeight.w400, fontSize: 12),
          labelLarge: GoogleFonts.dmSans(
            color: kTextHi,
            fontWeight: FontWeight.w400,
            letterSpacing: 0.08 * 14,
            fontSize: 13,
          ),
          labelSmall: GoogleFonts.ibmPlexMono(
            color: kTextLo,
            fontWeight: FontWeight.w400,
            letterSpacing: 0.1 * 10,
            fontSize: 10,
          ),
        ),
      );
}
