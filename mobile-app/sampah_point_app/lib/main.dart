import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sampah_point_app/app.dart';

void main() async {
  // Pastikan binding Flutter diinisialisasi
  WidgetsFlutterBinding.ensureInitialized();

  // Konfigurasi sistem dasar
  await _initializeApp();

  // Jalankan aplikasi
  runApp(const MyApp());
}

Future<void> _initializeApp() async {
  // Lock orientasi portrait (opsional)
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Atur warna sistem UI (opsional)
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.white,
    ),
  );
}