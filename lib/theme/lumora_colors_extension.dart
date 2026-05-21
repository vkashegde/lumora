import 'package:flutter/material.dart';
import 'package:lumora/theme/app_colors.dart';

/// Semantic colors that follow [ThemeMode] (use via [BuildContext.lumora]).
@immutable
class LumoraColors extends ThemeExtension<LumoraColors> {
  const LumoraColors({
    required this.background,
    required this.surface,
    required this.surfaceElevated,
    required this.surfaceHover,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.heroScrim,
  });

  final Color background;
  final Color surface;
  final Color surfaceElevated;
  final Color surfaceHover;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color heroScrim;

  static const dark = LumoraColors(
    background: AppColors.background,
    surface: AppColors.surface,
    surfaceElevated: AppColors.surfaceElevated,
    surfaceHover: AppColors.surfaceHover,
    border: AppColors.border,
    textPrimary: AppColors.textPrimary,
    textSecondary: AppColors.textSecondary,
    textMuted: AppColors.textMuted,
    heroScrim: AppColors.heroScrim,
  );

  static const light = LumoraColors(
    background: AppColors.lightBackground,
    surface: AppColors.lightSurface,
    surfaceElevated: AppColors.lightSurfaceElevated,
    surfaceHover: AppColors.lightSurfaceElevated,
    border: AppColors.lightBorder,
    textPrimary: AppColors.lightTextPrimary,
    textSecondary: AppColors.lightTextSecondary,
    textMuted: AppColors.lightTextSecondary,
    heroScrim: AppColors.lightHeroScrim,
  );

  @override
  LumoraColors copyWith({
    Color? background,
    Color? surface,
    Color? surfaceElevated,
    Color? surfaceHover,
    Color? border,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? heroScrim,
  }) {
    return LumoraColors(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      surfaceHover: surfaceHover ?? this.surfaceHover,
      border: border ?? this.border,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      heroScrim: heroScrim ?? this.heroScrim,
    );
  }

  @override
  LumoraColors lerp(ThemeExtension<LumoraColors>? other, double t) {
    if (other is! LumoraColors) return this;
    return LumoraColors(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceElevated:
          Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      surfaceHover: Color.lerp(surfaceHover, other.surfaceHover, t)!,
      border: Color.lerp(border, other.border, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      heroScrim: Color.lerp(heroScrim, other.heroScrim, t)!,
    );
  }
}

extension LumoraThemeContext on BuildContext {
  LumoraColors get lumora =>
      Theme.of(this).extension<LumoraColors>() ?? LumoraColors.dark;
}
