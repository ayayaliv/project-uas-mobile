import 'package:flutter/material.dart';
import 'views/auth/login_page.dart';

void main() {
  runApp(const KMerchApp());
}

class KMerchApp extends StatelessWidget {
  const KMerchApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'K-Merch Hub',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFF003366),
        scaffoldBackgroundColor: Colors.grey[100],
        colorScheme: ColorScheme.fromSwatch().copyWith(
          secondary: const Color(0xFFFFD700),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF003366),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
      ),
      home: const LoginPage(),
      // 🛠️ TAMBAHAN: Mendaftarkan rute nama agar fungsi Navigator.pushNamedAndRemoveUntil tidak eror lagi
      routes: {
        '/login': (context) => const LoginPage(),
      },
    );
  }
}