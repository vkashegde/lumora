import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lumora/theme/app_colors.dart';
import 'package:lumora/theme/app_typography.dart';
import 'package:lumora/theme/lumora_colors_extension.dart';

class AppTheme {
  static ThemeData dark() => _build(Brightness.dark);
  static ThemeData light() => _build(Brightness.light);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor:
          isDark ? AppColors.background : AppColors.lightBackground,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: AppColors.accent,
        onPrimary: Colors.white,
        secondary: AppColors.rating,
        onSecondary: Colors.black,
        surface: isDark ? AppColors.surface : AppColors.lightSurface,
        onSurface:
            isDark ? AppColors.textPrimary : AppColors.lightTextPrimary,
        error: AppColors.accent,
        onError: Colors.white,
      ),
      textTheme: isDark ? AppTypography.dark() : AppTypography.light(),
      dividerColor: isDark ? AppColors.border : AppColors.lightBorder,
      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor:
            isDark ? AppColors.textPrimary : AppColors.lightTextPrimary,
        systemOverlayStyle:
            isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      ),
      cardTheme: CardThemeData(
        color: isDark ? AppColors.surfaceElevated : AppColors.lightSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(
            color: isDark ? AppColors.border : AppColors.lightBorder,
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor:
            isDark ? AppColors.surfaceElevated : AppColors.lightSurfaceElevated,
        side: BorderSide(color: isDark ? AppColors.border : AppColors.lightBorder),
        labelStyle: TextStyle(
          color: isDark ? AppColors.textSecondary : AppColors.lightTextSecondary,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? AppColors.surface : AppColors.lightSurfaceElevated,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(
            color: isDark ? AppColors.border : AppColors.lightBorder,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(
            color: isDark ? AppColors.border : AppColors.lightBorder,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: isDark ? AppColors.surface : AppColors.lightSurface,
        indicatorColor: AppColors.accent.withValues(alpha: 0.15),
        elevation: 0,
        height: 64,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected
                ? (isDark ? AppColors.textPrimary : AppColors.lightTextPrimary)
                : (isDark
                    ? AppColors.textSecondary
                    : AppColors.lightTextSecondary),
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 22,
            color: selected
                ? AppColors.accent
                : (isDark
                    ? AppColors.textSecondary
                    : AppColors.lightTextSecondary),
          );
        }),
      ),
      extensions: [isDark ? LumoraColors.dark : LumoraColors.light],
    );
  }
}
