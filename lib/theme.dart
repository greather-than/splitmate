import 'package:flutter/material.dart';

class AppColors {
  static const primary = Color(0xFF0F766E);
  static const owe = Color(0xFFB45309);
  static const danger = Color(0xFFB91C1C);
  static const background = Color(0xFFF6F8F7);
  static const text = Color(0xFF12201E);
  static const muted = Color(0xFF5B6B68);
  static const border = Color(0xFFDDE5E3);
  static const inputBorder = Color(0xFFB8C5C2);
  static const tint = Color(0xFFD7EFEC);
}

ThemeData appTheme() {
  OutlineInputBorder outline(Color c) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: c),
      );

  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.background,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      primary: AppColors.primary,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: outline(AppColors.inputBorder),
      enabledBorder: outline(AppColors.inputBorder),
      focusedBorder: outline(AppColors.primary),
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: AppColors.tint,
    ),
  );
}
