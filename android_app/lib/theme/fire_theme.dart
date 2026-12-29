import 'package:flutter/material.dart';

/// NEXORA Fire Theme — Deep obsidian black, molten orange, glowing red & amber.
class NexoraFireTheme {
  static const Color obsidian = Color(0xFF070505);
  static const Color charcoal = Color(0xFF120D0B);
  static const Color emberSurface = Color(0xFF1A120E);
  static const Color emberBorder = Color(0xFF332018);

  static const Color fireOrange = Color(0xFFFF5500);
  static const Color magmaRed = Color(0xFFFF2400);
  static const Color amberGold = Color(0xFFFFAA00);
  static const Color ashText = Color(0xFFB5A49B);
  static const Color flameText = Color(0xFFFFF3EC);

  static const LinearGradient moltenGradient = LinearGradient(
    colors: [magmaRed, fireOrange, amberGold],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardGlowGradient = LinearGradient(
    colors: [Color(0xFF1F130E), Color(0xFF120D0B)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static ThemeData darkTheme() {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: obsidian,
      useMaterial3: true,
      colorScheme: const ColorScheme.dark(
        primary: fireOrange,
        secondary: amberGold,
        tertiary: magmaRed,
        surface: charcoal,
        onPrimary: Colors.black,
        onSecondary: Colors.black,
        onSurface: flameText,
        error: magmaRed,
      ),
      cardTheme: CardThemeData(
        color: emberSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: emberBorder, width: 1),
        ),
        elevation: 0,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: obsidian,
        foregroundColor: flameText,
        elevation: 0,
        centerTitle: false,
      ),
      dividerColor: emberBorder,
    );
  }
}
