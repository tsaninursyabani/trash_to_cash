import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sampah_point_app/core/utils/auth_helper.dart';
import 'package:sampah_point_app/features/auth/providers/auth_provider.dart';
import 'package:sampah_point_app/features/auth/screens/login_screen.dart';
import 'package:sampah_point_app/features/auth/screens/register_screen.dart';
import 'package:sampah_point_app/features/home/screens/home_screen.dart';
import 'package:sampah_point_app/features/profile/data/providers/profile_provider.dart';
import 'package:sampah_point_app/features/transaksi/data/providers/transaksi_provider.dart';
import 'package:sampah_point_app/shared/themes/app_theme.dart';
import 'package:sampah_point_app/splash_screen.dart';



class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProxyProvider<AuthProvider, ProfileProvider>(
          create: (_) => ProfileProvider(),
          update: (_, authProvider, profileProvider) => 
            profileProvider!..setAuthProvider(authProvider),
        ),
        ChangeNotifierProvider(create: (_) => TransaksiProvider()),
      ],
      child: MaterialApp(
        title: 'Trash2Cash',
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.light,
        debugShowCheckedModeBanner: false,
        initialRoute: '/',
        routes: {
          '/': (context) => const SplashScreen(),
          '/register': (context) => const RegisterScreen(),
          '/login': (context) => const LoginScreen(),
        },
      ),
    );
  }
}