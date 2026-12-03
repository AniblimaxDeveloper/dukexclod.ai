import 'package:flutter/material.dart';

const Color kBg = Color(0xFF000000);
const Color kPanel = Color(0xFF070606);
const Color kLine = Color(0xFF1E1212);
const Color kLine2 = Color(0xFF3A1616);
const Color kBlood = Color(0xFFB81414);
const Color kGlow = Color(0xFFFF2A2A);
const Color kBone = Color(0xFFE9DCDC);
const Color kAsh = Color(0xFF8A7F7F);
const Color kMute = Color(0xFF5A5050);

ThemeData getDarkTheme() {
  return ThemeData.dark().copyWith(
    scaffoldBackgroundColor: kBg,
    primaryColor: kBlood,
    colorScheme: const ColorScheme.dark(
      primary: kBlood,
      secondary: kGlow,
      surface: kPanel,
      background: kBg,
    ),
    dividerColor: kLine,
    textTheme: const TextTheme(
      bodyMedium: TextStyle(fontFamily: 'Courier', color: kBone),
      bodyLarge: TextStyle(fontFamily: 'Courier', color: kBone),
    ),
  );
}
