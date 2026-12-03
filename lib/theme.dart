import 'package:flutter/material.dart';

const Color kBg = Color(0xFF000000);
const Color kPanel = Color(0xFF070606);
const Color kLine = Color(0xFF1E1212);
const Color kLine2 = Color(0xFF3A1616);
const Color kBone = Color(0xFFE9DCDC);
const Color kAsh = Color(0xFF8A7F7F);
const Color kMute = Color(0xFF5A5050);

Color getAccent(String color) {
  if (color == 'biru') return const Color(0xFF1455B8);
  if (color == 'hijau') return const Color(0xFF14B845);
  if (color == 'ungu') return const Color(0xFF8A14B8);
  return const Color(0xFFB81414); // merah (default)
}

ThemeData getDarkTheme() {
  return ThemeData.dark().copyWith(
    scaffoldBackgroundColor: kBg,
    primaryColor: getAccent('merah'),
    colorScheme: const ColorScheme.dark(
      primary: Color(0xFFB81414), secondary: Color(0xFFFF2A2A),
      surface: kPanel, background: kBg,
    ),
    dividerColor: kLine,
  );
}
