// lib/core/utils/snackbar_helper.dart

import 'package:flutter/material.dart';

class SnackbarHelper {
  /// Menampilkan SnackBar sukses dengan latar hijau
  static void showSuccess(BuildContext context, String message) {
    _showSnackBar(
      context,
      message: message,
      color: Colors.green,
      icon: Icons.check_circle,
    );
  }

  /// Menampilkan SnackBar error dengan latar merah
  static void showError(BuildContext context, String message) {
    _showSnackBar(
      context,
      message: message,
      color: Colors.red,
      icon: Icons.error,
    );
  }

  /// Menampilkan SnackBar warning dengan latar oranye
  static void showWarning(BuildContext context, String message) {
    _showSnackBar(
      context,
      message: message,
      color: Colors.orange,
      icon: Icons.warning,
    );
  }

  /// Menampilkan SnackBar info dengan latar biru
  static void showInfo(BuildContext context, String message) {
    _showSnackBar(
      context,
      message: message,
      color: Colors.blue,
      icon: Icons.info,
    );
  }

  /// Method internal untuk membuat SnackBar dengan konfigurasi seragam
  static void _showSnackBar(
    BuildContext context, {
    required String message,
    required Color color,
    required IconData icon,
  }) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar(); // Tutup snackbar sebelumnya

    final snackBar = SnackBar(
      content: Row(
        children: [
          Icon(icon, color: Colors.white),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
      backgroundColor: color,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),
      duration: const Duration(seconds: 3),
      action: SnackBarAction(
        label: 'Tutup',
        textColor: Colors.white,
        onPressed: () {
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
        },
      ),
    );

    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }

  /// SnackBar kustom dengan parameter lengkap
  static void showCustom({
    required BuildContext context,
    required String message,
    Color? backgroundColor,
    IconData? icon,
    int durationSeconds = 3,
    String actionLabel = 'Tutup',
    VoidCallback? onActionPressed,
  }) {
    _showSnackBar(
      context,
      message: message,
      color: backgroundColor ?? Theme.of(context).primaryColor,
      icon: icon ?? Icons.notifications,
    );
  }
}