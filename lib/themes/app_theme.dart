import 'package:flutter/material.dart';

class AppTheme {
  static const Color darkNavy = Color(0xFF1E2746);
  static const Color yellow = Color(0xFFFFD166);
  static const Color darkYellow = Color(0xFFFFB800);
  static const Color white = Color(0xFFFFFFFF);
  static const Color lightGray = Color(0xFFF5F5F5);
  static const Color mediumGray = Color(0xFF9CA3AF);
  static const Color darkGray = Color(0xFF374151);
  static const Color background = Color(0xFFF9F9F9);

  static ThemeData get theme {
    return ThemeData(
      primaryColor: yellow,
      scaffoldBackgroundColor: background,
      fontFamily: 'Inter',
      colorScheme: ColorScheme.light(
        primary: yellow,
        secondary: darkNavy,
        surface: white,
        onPrimary: darkNavy,
        onSecondary: white,
        onSurface: darkNavy,
      ),
    );
  }
}
