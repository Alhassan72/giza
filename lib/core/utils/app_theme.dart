import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color primaryMaroon = Color(0xFF6E0D17);
  static const Color primaryMaroonDark = Color(0xFF530911);
  static const Color primaryMaroonLight = Color(0xFFFDF2F3);
  static const Color goldAccent = Color(0xFFB5892E);
  static const Color goldBadgeBg = Color(0xFFFAF3DF);
  static const Color goldBadgeText = Color(0xFF8A6515);

  static const Color background = Color(0xFFF5F6F8);
  static const Color surface = Colors.white;
  static const Color border = Color(0xFFE2E6EC);
  static const Color borderStrong = Color(0xFFCBD2DC);

  static const Color textPrimary = Color(0xFF1E2530);
  static const Color textSecondary = Color(0xFF647082);
  static const Color textMuted = Color(0xFF8E99A8);

  static const Color successGreen = Color(0xFF137333);
  static const Color successGreenBg = Color(0xFFE8F5E9);
  static const Color dangerRed = Color(0xFFC5221F);
  static const Color dangerRedBg = Color(0xFFFCE8E6);
}

class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Tahoma',
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primaryMaroon,
        primary: AppColors.primaryMaroon,
        onPrimary: Colors.white,
        surface: AppColors.surface,
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        headerBackgroundColor: Colors.white,
        headerForegroundColor: AppColors.textPrimary,
        dividerColor: AppColors.border,
        dayBackgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.primaryMaroon;
          }
          return null;
        }),
        dayForegroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return Colors.white;
          }
          return AppColors.textPrimary;
        }),
        todayForegroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return Colors.white;
          }
          return AppColors.primaryMaroon;
        }),
        todayBorder: const BorderSide(color: AppColors.primaryMaroon),
        yearBackgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.primaryMaroon;
          }
          return null;
        }),
        yearForegroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return Colors.white;
          }
          return AppColors.textPrimary;
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(
            color: AppColors.primaryMaroon,
            width: 1.5,
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryMaroon,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          textStyle: const TextStyle(
            fontFamily: 'Tahoma',
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}
