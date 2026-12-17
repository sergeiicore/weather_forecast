import 'package:flutter/material.dart';
import 'package:weather_forecast/core/constants/app_colors.dart';

abstract final class AppTheme {
  static const radius = BorderRadius.all(Radius.circular(20));
  static ThemeData build(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final colors =
        ColorScheme.fromSeed(
          seedColor: AppColors.seed,
          brightness: brightness,
        ).copyWith(
          primary: dark ? AppColors.white : AppColors.textLight,
          surface: dark ? AppColors.dark : AppColors.white,
          onSurface: dark ? AppColors.white : AppColors.textLight,
          onSurfaceVariant: dark
              ? AppColors.secondaryDark
              : AppColors.secondaryLight,
        );
    final border = OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide(color: colors.outlineVariant),
    );
    return ThemeData(
      fontFamily: 'Manrope',
      colorScheme: colors,
      scaffoldBackgroundColor: dark ? AppColors.dark : AppColors.light,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surface,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: BorderSide(color: colors.primary, width: 2),
        ),
        contentPadding: const EdgeInsets.all(20),
      ),
    );
  }
}

extension Palette on BuildContext {
  ColorScheme get colors => Theme.of(this).colorScheme;
}
