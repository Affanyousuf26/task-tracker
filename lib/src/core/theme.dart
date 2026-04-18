import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'constants.dart';

ThemeData buildAppTheme() {
  final base = ThemeData.dark(useMaterial3: true);
  final colorScheme = ColorScheme.fromSeed(
    seedColor: brandPurple,
    brightness: Brightness.dark,
    primary: brandPurple,
    secondary: brandPurpleDark,
    surface: appSurface,
    background: appBackground,
  );

  return base.copyWith(
    colorScheme: colorScheme,
    scaffoldBackgroundColor: appBackground,
    cardColor: appSurface,
    dividerColor: appBorder,
    textTheme: GoogleFonts.spaceGroteskTextTheme(base.textTheme).apply(
      bodyColor: Colors.white,
      displayColor: Colors.white,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: appBackground,
      foregroundColor: Colors.white,
      elevation: 0,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: appSurfaceAlt,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: appBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: appBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: brandPurple),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: appSurfaceAlt,
      selectedColor: brandPurpleDark,
      labelStyle: const TextStyle(color: Colors.white),
      side: const BorderSide(color: appBorder),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: brandPurple,
      foregroundColor: Colors.white,
    ),
  );
}
