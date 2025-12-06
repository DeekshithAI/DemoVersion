import 'package:flutter/material.dart';
import 'app_text_styles.dart';

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      primaryColor: AppColors.colorPrimary,
      scaffoldBackgroundColor: AppColors.colorBg,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.colorPrimary,
        primary: AppColors.colorPrimary,
        secondary: AppColors.colorAccent,
        surface: AppColors.colorCard,
        error: AppColors.danger,
      ),
      textTheme: const TextTheme(
        displayLarge: AppTextStyles.h1,
        displayMedium: AppTextStyles.h2,
        displaySmall: AppTextStyles.h3,
        bodyLarge: AppTextStyles.bodyLarge,
        bodyMedium: AppTextStyles.bodySmall,
        bodySmall: AppTextStyles.caption,
        labelLarge: AppTextStyles.button,
      ),
      cardTheme: CardThemeData(
        color: AppColors.colorCard,
        elevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.colorPrimary,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(56),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 8,
          textStyle: AppTextStyles.button,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.colorCard,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.colorPrimary,
        foregroundColor: Colors.white,
        elevation: 8,
      ),
    );
  }
}

class AppColors {
  static const Color colorPrimaryLight = Color(0xFF78B868);
  static const Color colorPrimary = Color(0xFF6A9F5E);
  static const Color colorAccent = Color(0xFFA8D49E);
  static const Color colorBg = Color(0xFFE6F5E3);
  static const Color colorCard = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF2D3A2A);
  static const Color textSecondary = Color(0xFF4F5F4C);
  static const Color iconGray = Color(0xFF8A9A87);
  static const Color muted = Color(0xFFCFE7D0);
  static const Color danger = Color(0xFFD9534F);
}
