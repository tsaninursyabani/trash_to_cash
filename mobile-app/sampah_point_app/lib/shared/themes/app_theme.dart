import 'package:flutter/material.dart';
import 'text.styles.dart';

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      // Warna Primer
      primarySwatch: Colors.green,
      primaryColor: Colors.green[800],
      colorScheme: ColorScheme.light(
        primary: Colors.green[800]!,
        secondary: Colors.amber[600]!,
      ),

      // Tema Komponen
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.green[800],
        titleTextStyle: TextStyles.appBarTitle,
        elevation: 0,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: Colors.green[800],
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.green[800],
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        filled: true,
        fillColor: Colors.grey[100],
      ),

      // Text Theme
      textTheme: TextTheme(
        displayLarge: TextStyles.headline1,
        bodyLarge: TextStyles.bodyText,
        labelLarge: TextStyles.buttonText,
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData.dark().copyWith(
      colorScheme: ColorScheme.dark(
        primary: Colors.green[300]!,
        secondary: Colors.amber[300]!,
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        filled: true,
        fillColor: Colors.grey[800],
      ),
      textTheme: TextTheme(
        displayLarge: TextStyles.headline1,
        bodyLarge: TextStyles.bodyText,
        labelLarge: TextStyles.buttonText,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.green[300],
        titleTextStyle: TextStyles.appBarTitle,
        elevation: 0,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: Colors.green[300],
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.green[300],
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
    );
  }
}
