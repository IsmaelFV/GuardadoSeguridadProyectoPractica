import 'package:flutter/material.dart';

import '../../shared/data/mock_models.dart';

class AppBreakpoints {
  static const double mobile = 760;
  static const double desktop = 1200;
}

@immutable
class AppColorTokens extends ThemeExtension<AppColorTokens> {
  const AppColorTokens({
    required this.background,
    required this.backgroundSoft,
    required this.panel,
    required this.panelElevated,
    required this.sidebar,
    required this.sidebarMuted,
    required this.stroke,
    required this.strokeStrong,
    required this.textPrimary,
    required this.textMuted,
    required this.textSoft,
    required this.textOnAccent,
    required this.accent,
    required this.accentBackground,
    required this.todo,
    required this.progress,
    required this.done,
    required this.urgent,
  });

  const AppColorTokens.light()
    : background = const Color(0xFFF5F5F0),
      backgroundSoft = const Color(0xFFF0F0EA),
      panel = const Color(0xFFFFFFFF),
      panelElevated = const Color(0xFFF7F7F2),
      sidebar = const Color(0xFFFFFFFF),
      sidebarMuted = const Color(0xFF747474),
      stroke = const Color(0xFFD6D6CD),
      strokeStrong = const Color(0xFF8C8C80),
      textPrimary = const Color(0xFF111111),
      textMuted = const Color(0xFF67675F),
      textSoft = const Color(0xFFB0B0A6),
      textOnAccent = const Color(0xFF111111),
      accent = const Color(0xFFE8FF00),
      accentBackground = const Color(0xFFF6F9D9),
      todo = const Color(0xFFB3B3A8),
      progress = const Color(0xFFC38718),
      done = const Color(0xFF56735F),
      urgent = const Color(0xFF8B1A1A);

  const AppColorTokens.dark()
    : background = const Color(0xFF0C0C0C),
      backgroundSoft = const Color(0xFF111111),
      panel = const Color(0xFF131313),
      panelElevated = const Color(0xFF1A1A1A),
      sidebar = const Color(0xFF0A0A0A),
      sidebarMuted = const Color(0xFF707070),
      stroke = const Color(0xFF252525),
      strokeStrong = const Color(0xFF3A3A3A),
      textPrimary = const Color(0xFFEFEFEF),
      textMuted = const Color(0xFF707070),
      textSoft = const Color(0xFF3A3A3A),
      textOnAccent = const Color(0xFF0C0C0C),
      accent = const Color(0xFFE8FF00),
      accentBackground = const Color(0xFF111200),
      todo = const Color(0xFF3A3A3A),
      progress = const Color(0xFFE8A020),
      done = const Color(0xFF2D6A4F),
      urgent = const Color(0xFF8B1A1A);

  final Color background;
  final Color backgroundSoft;
  final Color panel;
  final Color panelElevated;
  final Color sidebar;
  final Color sidebarMuted;
  final Color stroke;
  final Color strokeStrong;
  final Color textPrimary;
  final Color textMuted;
  final Color textSoft;
  final Color textOnAccent;
  final Color accent;
  final Color accentBackground;
  final Color todo;
  final Color progress;
  final Color done;
  final Color urgent;

  @override
  AppColorTokens copyWith({
    Color? background,
    Color? backgroundSoft,
    Color? panel,
    Color? panelElevated,
    Color? sidebar,
    Color? sidebarMuted,
    Color? stroke,
    Color? strokeStrong,
    Color? textPrimary,
    Color? textMuted,
    Color? textSoft,
    Color? textOnAccent,
    Color? accent,
    Color? accentBackground,
    Color? todo,
    Color? progress,
    Color? done,
    Color? urgent,
  }) {
    return AppColorTokens(
      background: background ?? this.background,
      backgroundSoft: backgroundSoft ?? this.backgroundSoft,
      panel: panel ?? this.panel,
      panelElevated: panelElevated ?? this.panelElevated,
      sidebar: sidebar ?? this.sidebar,
      sidebarMuted: sidebarMuted ?? this.sidebarMuted,
      stroke: stroke ?? this.stroke,
      strokeStrong: strokeStrong ?? this.strokeStrong,
      textPrimary: textPrimary ?? this.textPrimary,
      textMuted: textMuted ?? this.textMuted,
      textSoft: textSoft ?? this.textSoft,
      textOnAccent: textOnAccent ?? this.textOnAccent,
      accent: accent ?? this.accent,
      accentBackground: accentBackground ?? this.accentBackground,
      todo: todo ?? this.todo,
      progress: progress ?? this.progress,
      done: done ?? this.done,
      urgent: urgent ?? this.urgent,
    );
  }

  @override
  AppColorTokens lerp(
    covariant ThemeExtension<AppColorTokens>? other,
    double t,
  ) {
    if (other is! AppColorTokens) {
      return this;
    }

    return AppColorTokens(
      background: Color.lerp(background, other.background, t)!,
      backgroundSoft: Color.lerp(backgroundSoft, other.backgroundSoft, t)!,
      panel: Color.lerp(panel, other.panel, t)!,
      panelElevated: Color.lerp(panelElevated, other.panelElevated, t)!,
      sidebar: Color.lerp(sidebar, other.sidebar, t)!,
      sidebarMuted: Color.lerp(sidebarMuted, other.sidebarMuted, t)!,
      stroke: Color.lerp(stroke, other.stroke, t)!,
      strokeStrong: Color.lerp(strokeStrong, other.strokeStrong, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      textSoft: Color.lerp(textSoft, other.textSoft, t)!,
      textOnAccent: Color.lerp(textOnAccent, other.textOnAccent, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentBackground: Color.lerp(
        accentBackground,
        other.accentBackground,
        t,
      )!,
      todo: Color.lerp(todo, other.todo, t)!,
      progress: Color.lerp(progress, other.progress, t)!,
      done: Color.lerp(done, other.done, t)!,
      urgent: Color.lerp(urgent, other.urgent, t)!,
    );
  }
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

extension AppThemeContext on BuildContext {
  AppColorTokens get colors => Theme.of(this).extension<AppColorTokens>()!;

  bool get isDarkTheme => Theme.of(this).brightness == Brightness.dark;
}

Color toneColor(AppColorTokens colors, AppTone tone) {
  switch (tone) {
    case AppTone.mint:
      return colors.accent;
    case AppTone.amber:
      return colors.progress;
    case AppTone.coral:
      return colors.urgent;
    case AppTone.sky:
      return colors.done;
    case AppTone.slate:
      return colors.strokeStrong;
  }
}

Color toneSurface(AppColorTokens colors, AppTone tone) {
  switch (tone) {
    case AppTone.mint:
      return colors.accentBackground;
    case AppTone.amber:
      return colors.progress.withOpacity(0.10);
    case AppTone.coral:
      return colors.urgent.withOpacity(0.10);
    case AppTone.sky:
      return colors.done.withOpacity(0.10);
    case AppTone.slate:
      return colors.panelElevated;
  }
}
