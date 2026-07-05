import 'package:flutter/material.dart';

/// Identidad visual de ParaYa. Deliberadamente distinta del original
/// (que usa turquesa #0098CC y estetica clara). Aca: carbon profundo +
/// ambar calido como acento, con coral para la alarma.
class AppTheme {
  static const Color carbon = Color(0xFF14110F);      // fondo base
  static const Color carbonAlto = Color(0xFF211C18);  // superficies
  static const Color ambar = Color(0xFFF4A340);        // acento principal
  static const Color ambarSuave = Color(0xFFFFC97A);
  static const Color coral = Color(0xFFE5573F);        // alarma / alerta
  static const Color crema = Color(0xFFF3EDE4);         // texto principal
  static const Color cremaTenue = Color(0xFF9C948A);    // texto secundario

  static ThemeData get theme {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: carbon,
      colorScheme: const ColorScheme.dark(
        primary: ambar,
        secondary: coral,
        surface: carbonAlto,
        onPrimary: carbon,
        onSurface: crema,
      ),
      textTheme: base.textTheme.apply(
        bodyColor: crema,
        displayColor: crema,
        fontFamily: 'Nunito',
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: carbonAlto,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: ambar,
          foregroundColor: carbon,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 22),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
        ),
      ),
    );
  }
}
