import 'package:flutter/material.dart';

class AppTheme {
  AppTheme._(); //The underscore (_) after the class name indicates that the constructor is private, meaning it can only be accessed within the AppTheme class itself. This is a common pattern used to create a singleton or utility class in Dart.

  static const Color ink = Color(0xFF171717);
  static const Color canvas = Color(0xFFFFFBF7);
  static const Color coral = Color(0xFFFF6B5D);

  static final ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: coral,
      brightness: Brightness.light,
      surface: canvas,
    ),
    scaffoldBackgroundColor: canvas,
    textTheme: const TextTheme(
      headlineLarge: TextStyle(
        color: ink,

        fontSize: 42,
        fontWeight: FontWeight.w800,
        height: 1.05,
        letterSpacing: -1.4,
      ),
      titleLarge: TextStyle(
        color: ink,
        fontSize: 22,
        fontWeight: FontWeight.w700,
      ),
      bodyLarge: TextStyle(color: Color(0xFF625D59), fontSize: 16, height: 1.5),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: ink,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(56),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
    ),
  );

  static final ThemeData darkTheme = ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: coral,
      brightness: Brightness.dark,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
    ),
  );
}
