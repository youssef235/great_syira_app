import 'package:flutter/material.dart';

class AppTheme {
  static ThemeData themeByLanguage(String languageCode) {
    final isArabic = languageCode == 'ar';

    return ThemeData(
      primaryColor: const Color(0xFF0288D1),
      scaffoldBackgroundColor: const Color(0xFFF5F6FA),
      fontFamily: isArabic ? 'Cairo' : 'Roboto',
      textTheme: TextTheme(
        titleLarge: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: const Color(0xFF2D3436),
        ),
        titleMedium: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: const Color(0xFF636E72),
        ),
        bodyLarge: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: const Color(0xFF2D3436),
        ),
        bodyMedium: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w400,
          color: const Color(0xFF2D3436),
        ),
        labelSmall: TextStyle(
          fontSize: 11,
          color: const Color(0xFF2D3436),
        ),
      ),
    );
  }
}
