import 'package:flutter/material.dart';

class AppColors {
  static const Color fondo = Color(0xFF121212);
  static const Color tarjeta = Color(0xFF1E1E1E);
  static const Color acento = Color(0xFFFF9800);
  static const Color textoPrincipal = Colors.white;
  static const Color textoSecundario = Color(0xFF9E9E9E);
}

class AppTheme {
  static ThemeData get theme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.fondo,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.acento,
        surface: AppColors.tarjeta,
      ),
    );
  }
}