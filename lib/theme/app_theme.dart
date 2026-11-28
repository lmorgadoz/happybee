import 'package:flutter/material.dart';

class AppTheme {
  static const Color amarilloHappyBee = Color(0xFFFEEF2F);
  static const Color amarilloAbeja = Color(0xFFFCDA00);
  static const Color azulPrincipal = Color(0xFF2773BA);
  static const Color azulMedio = Color(0xFF72A4D2);
  static const Color celesteClaro = Color(0xFFCFE3F6);
  static const Color azulFondo = Color(0xFFEEF5FC);
  static const Color cremaSuave = Color(0xFFFDFAD7);
  static const Color negroTexto = Color(0xFF231F20);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'LouisGeorgeCafe',
      scaffoldBackgroundColor: azulFondo,
      colorScheme: ColorScheme.fromSeed(
        seedColor: azulPrincipal,
        primary: azulPrincipal,
        secondary: amarilloHappyBee,
        surface: Colors.white,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: azulPrincipal,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: azulPrincipal,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontFamily: 'LouisGeorgeCafe',
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: azulMedio),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: azulMedio),
        ),
      ),
    );
  }
}