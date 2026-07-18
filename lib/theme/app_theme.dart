import 'package:flutter/material.dart';

class AppColors {
  static const navy = Color(0xFF0B1E3D);
  static const navyLight = Color(0xFF15294D);
  static const orange = Color(0xFFD87A3D);
  static const blue = Color(0xFF3B7DBF);
  static const amber = Color(0xFFD9A441);
  static const cardDark = Color(0xFF1B2A45);
  static const textLight = Color(0xFFF5F0E6);
  static const textMuted = Color(0xFFA9B4C4);
  static const payBlue = Color(0xFF2F6FED);
}

class AppTheme {
  static ThemeData get theme => ThemeData(
        scaffoldBackgroundColor: AppColors.navy,
        primaryColor: AppColors.orange,
        fontFamily: 'Roboto',
        colorScheme: const ColorScheme.dark(
          primary: AppColors.orange,
          secondary: AppColors.blue,
          surface: AppColors.cardDark,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF07162E),
          elevation: 0,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.payBlue,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        textTheme: const TextTheme(
          bodyMedium: TextStyle(color: AppColors.textLight),
        ),
      );
}
