import 'package:flutter/material.dart';

class AppColors {
  // Warna Primer
  static const Color primary = Color(0xFF2E7D32);
  static const Color primaryDark = Color(0xFF005005);
  static const Color primaryLight = Color(0xFF60AD5E);

  // Warna Sekunder
  static const Color secondary = Color(0xFFFFC107);
  static const Color secondaryDark = Color(0xFFC79100);
  static const Color secondaryLight = Color(0xFFFFF350);

  // Warna Netral
  static const Color black = Color(0xFF000000);
  static const Color white = Color(0xFFFFFFFF);
  static const Color grey = Color(0xFF9E9E9E);
  static const Color lightGrey = Color(0xFFEEEEEE);
  static const Color darkGrey = Color(0xFF424242);

  // Warna Status
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFF9800);
  static const Color error = Color(0xFFF44336);
  static const Color info = Color(0xFF2196F3);

  // Warna Khusus Aplikasi
  static const Color pointColor = Color(0xFFFFA000);
  static const Color trashGreen = Color(0xFF388E3C);
  static const Color background = Color(0xFFF5F5F5);

  // Gradient
  static LinearGradient primaryGradient = LinearGradient(
    colors: [primary, primaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Dark Mode Colors
  static const Color darkBackground = Color(0xFF121212);
  static const Color darkCard = Color(0xFF1E1E1E);
}