// import 'package:flutter/material.dart';
// import 'package:sampah_point_app/core/routes/app_routes.dart';

// class SplashScreen extends StatefulWidget {
//   const SplashScreen({Key? key}) : super(key: key);

//   @override
//   State<SplashScreen> createState() => _SplashScreenState();
// }

// class _SplashScreenState extends State<SplashScreen> {
//   @override
//   void initState() {
//     super.initState();
//     _navigateToNext();
//   }

//   Future<void> _navigateToNext() async {
//     await Future.delayed(const Duration(seconds: 2)); // Durasi splash screen

//     // Cek status login (contoh sederhana)
//     final isLoggedIn = false; // Ganti dengan logic dari AuthProvider
    
//     Navigator.pushReplacementNamed(
//       context,
//       isLoggedIn ? AppRoutes.main : AppRoutes.login,
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Image.asset(
//               'assets/imag', // Sesuaikan dengan path logo Anda
//               width: 150,
//               height: 150,
//             ),
//             const SizedBox(height: 20),
//             const CircularProgressIndicator(
//               color: Colors.green,
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }