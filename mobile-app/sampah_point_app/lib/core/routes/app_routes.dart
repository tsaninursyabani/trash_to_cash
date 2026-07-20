import 'package:flutter/material.dart';
import 'package:sampah_point_app/features/auth/screens/login_screen.dart';
import 'package:sampah_point_app/features/auth/screens/register_screen.dart';
import 'package:sampah_point_app/features/home/screens/home_screen.dart';
import 'package:sampah_point_app/features/profile/presentation/screens/edit_profile_screen.dart';
import 'package:sampah_point_app/features/profile/presentation/screens/profile_screen.dart';
import 'package:sampah_point_app/features/transaksi/presentation/screens/riwayat_sampah_screen.dart';
import 'package:sampah_point_app/features/transaksi/presentation/screens/tukar_point_screen.dart';
import 'package:sampah_point_app/features/transaksi/presentation/screens/tukar_sampah_screen.dart';


class AppRoutes {
  // Nama route (static constants)
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/';
  static const String tukarSampah = '/tukar-sampah';
  static const String tukarPoin = '/tukar-poin';
  static const String riwayatTransaksi = '/riwayat';
  static const String profile = '/profile';
  static const String editProfile = '/edit-profile';

  // Mapping nama route ke Screen/Page
  static Map<String, WidgetBuilder> get all {
    return {
      login: (context) => const LoginScreen(),
      register: (context) => const RegisterScreen(),
      home: (context) => const HomeScreen(),
      tukarSampah: (context) => const TukarSampahScreen(),
      tukarPoin: (context) => const TukarPointScreen(),
      riwayatTransaksi: (context) => const RiwayatSampahScreen(),
      profile: (context) => const ProfileScreen(),
      editProfile: (context) => const EditProfileScreen(),
    };
  }

  // Helper methods untuk navigasi
  static void goToLogin(BuildContext context) {
    Navigator.pushNamedAndRemoveUntil(
      context,
      login,
      (route) => false,
    );
  }

  static void goToHome(BuildContext context) {
    Navigator.pushNamedAndRemoveUntil(
      context,
      home,
      (route) => false,
    );
  }

  static Future<void> goToTukarSampah(BuildContext context) async {
    await Navigator.pushNamed(context, tukarSampah);
  }

  static Future<void> goToEditProfile(BuildContext context) async {
    await Navigator.pushNamed(context, editProfile);
  }

  // Argument passing example
  static Future<void> goToDetailTransaksi(
    BuildContext context, {
    required String transaksiId,
  }) async {
    await Navigator.pushNamed(
      context,
      '/detail-transaksi',
      arguments: {'id': transaksiId},
    );
  }

  // Route generator untuk handle dynamic routes
  static Route<dynamic>? generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case home:
        return MaterialPageRoute(builder: (_) => const HomeScreen());
      // Tambahkan case lain sesuai kebutuhan
      default:
        return _errorRoute();
    }
  }

  static Route<dynamic> _errorRoute() {
    return MaterialPageRoute(builder: (_) {
      return Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: const Center(child: Text('Halaman tidak ditemukan')),
      );
    });
  }
}