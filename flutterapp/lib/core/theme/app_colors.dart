import 'package:flutter/material.dart';

enum AppThemeType { navy, purple, forest }

class AppPalette {
  const AppPalette({
    required this.primary,
    required this.dark,
    required this.mid,
    required this.selected,
  });

  final Color primary;
  final Color dark;
  final Color mid;
  final Color selected;
}

class AppColors {
  // Kept for any old code that still references these directly.
  static const Color white = Colors.white;
  static const Color textSecondary = Colors.white70;

  static const Map<AppThemeType, AppPalette> palettes = {
    AppThemeType.navy: AppPalette(
      primary: Color(0xFF3D7BFF),
      dark: Color(0xFF0D1B2A),
      mid: Color(0xFF1B2A41),
      selected: Color(0xFF223A5E),
    ),
    AppThemeType.purple: AppPalette(
      primary: Color(0xFF7C6AE6),
      dark: Color(0xFF211B38),
      mid: Color(0xFF30284D),
      selected: Color(0xFF41375F),
    ),
    AppThemeType.forest: AppPalette(
      primary: Color(0xFF3BAF78),
      dark: Color(0xFF172B23),
      mid: Color(0xFF234238),
      selected: Color(0xFF315648),
    ),
  };
}
