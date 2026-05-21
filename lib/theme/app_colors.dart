import 'package:flutter/material.dart';

/// Solid cinematic palette — no gradients.
abstract class AppColors {
  static const Color background = Color(0xFF0A0A0A);
  static const Color surface = Color(0xFF141414);
  static const Color surfaceElevated = Color(0xFF1C1C1C);
  static const Color surfaceHover = Color(0xFF252525);
  static const Color border = Color(0xFF2E2E2E);
  static const Color borderSubtle = Color(0xFF1E1E1E);

  static const Color accent = Color(0xFFE50914);
  static const Color accentMuted = Color(0xFFB20710);
  static const Color rating = Color(0xFFF5C518);

  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFB3B3B3);
  static const Color textMuted = Color(0xFF737373);

  // Light theme
  static const Color lightBackground = Color(0xFFF5F5F5);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceElevated = Color(0xFFEEEEEE);
  static const Color lightBorder = Color(0xFFE0E0E0);
  static const Color lightTextPrimary = Color(0xFF0A0A0A);
  static const Color lightTextSecondary = Color(0xFF525252);

  /// Solid scrim for hero overlays (not a gradient).
  static const Color heroScrim = Color(0xCC0A0A0A);
  static const Color lightHeroScrim = Color(0xB3F5F5F5);
}
