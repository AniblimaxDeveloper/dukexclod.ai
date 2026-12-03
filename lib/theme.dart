import 'package:flutter/material.dart';

const Color kBackground = Color(0xFF0A0A0A); // Hitam pekat
const Color kSurface = Color(0xFF1A1A1A);    // Panel gelap
const Color kPrimaryRed = Color(0xFFD32F2F); // Merah menyala
const Color kAccentRed = Color(0xFF8A1220);  // Merah marun
const Color kTextPrimary = Color(0xFFE0E0E0);
const Color kTextSecondary = Color(0xFF9E9E9E);

ThemeData darkRedTheme() {
  return ThemeData.dark().copyWith(
    scaffoldBackgroundColor: kBackground,
    primaryColor: kPrimaryRed,
    colorScheme: ColorScheme.dark(
      primary: kPrimaryRed,
      secondary: kAccentRed,
      surface: kSurface,
      background: kBackground,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: kSurface,
      foregroundColor: kTextPrimary,
      elevation: 0,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: kPrimaryRed,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: kSurface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      hintStyle: TextStyle(color: kTextSecondary),
    ),
  );
}
