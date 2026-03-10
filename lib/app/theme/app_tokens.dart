import 'package:flutter/material.dart';

import '../data/mock_models.dart';

class AppBreakpoints {
  static const double mobile = 760;
  static const double desktop = 1200;
}

class AppColors {
  static const Color background = Color(0xFFF5F5F0);
  static const Color backgroundSoft = Color(0xFFF0F0EA);
  static const Color panel = Color(0xFFFFFFFF);
  static const Color panelElevated = Color(0xFFF7F7F2);
  static const Color sidebar = Color(0xFF111111);
  static const Color sidebarMuted = Color(0xFF747474);
  static const Color stroke = Color(0xFFD6D6CD);
  static const Color strokeStrong = Color(0xFF8C8C80);
  static const Color textPrimary = Color(0xFF111111);
  static const Color textMuted = Color(0xFF67675F);
  static const Color textSoft = Color(0xFFB0B0A6);
  static const Color textOnDark = Color(0xFFEFEFEF);
  static const Color accent = Color(0xFFE8FF00);
  static const Color accentBackground = Color(0xFFF6F9D9);
  static const Color todo = Color(0xFFB3B3A8);
  static const Color progress = Color(0xFFC38718);
  static const Color done = Color(0xFF56735F);
  static const Color urgent = Color(0xFF8B1A1A);
}

class AppSpacing {
  static const double xs = 6;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
}

class AppRadius {
  static const BorderRadius card = BorderRadius.all(Radius.circular(6));
  static const BorderRadius pill = BorderRadius.all(Radius.circular(4));
  static const BorderRadius shell = BorderRadius.all(Radius.circular(6));
}

class AppShadows {
  static const List<BoxShadow> panel = <BoxShadow>[];
}

Color toneColor(AppTone tone) {
  switch (tone) {
    case AppTone.mint:
      return AppColors.accent;
    case AppTone.amber:
      return AppColors.progress;
    case AppTone.coral:
      return AppColors.urgent;
    case AppTone.sky:
      return AppColors.done;
    case AppTone.slate:
      return AppColors.strokeStrong;
  }
}

Color toneSurface(AppTone tone) {
  return toneColor(tone).withOpacity(0.07);
}
