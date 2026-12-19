import 'package:flutter/material.dart';

/// Yunanistan teması: Ege mavisi, kireç beyazı ve zeytin yeşili.
class AppRenkler {
  static const egeMavisi = Color(0xFF0D5EAF);
  static const kirecBeyazi = Color(0xFFF7FAFD);
  static const zeytin = Color(0xFF5B7030);
}

final ThemeData appTheme = ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(
    seedColor: AppRenkler.egeMavisi,
    primary: AppRenkler.egeMavisi,
    tertiary: AppRenkler.zeytin,
    surface: AppRenkler.kirecBeyazi,
  ),
  scaffoldBackgroundColor: AppRenkler.kirecBeyazi,
  appBarTheme: const AppBarTheme(
    backgroundColor: AppRenkler.egeMavisi,
    foregroundColor: Colors.white,
  ),
  cardTheme: const CardThemeData(
    color: Colors.white,
    elevation: 1,
    margin: EdgeInsets.only(bottom: 12),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: Colors.white,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
  ),
);
