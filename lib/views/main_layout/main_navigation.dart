import 'package:flutter/material.dart';
import '../home/home_page.dart';
import '../home/admin_home_page.dart'; // 🛠️ TAMBAHAN IMPORT UNTUK HALAMAN ADMIN
import '../home/search_page.dart'; 
import '../history/history_page.dart';
import '../profile/profile_page.dart';

class MainNavigation extends StatefulWidget {
  // 🛠️ Menerima userId secara dinamis dari LoginPage
  final String userId;
  // 🛠️ TAMBAHAN: Menerima role user
  final String userRole;

  const MainNavigation({super.key, required this.userId, required this.userRole}); 

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    // 🛠️ PERBAIKAN WAJIB UAS: List halaman dipindah ke dalam build 
    // Ini menjamin ProfilePage SELALU membaca userId terbaru tanpa risiko caching data lama
    final List<Widget> pages = [
      // 🛠️ LOGIKA PEMISAH: Jika role = 'admin', buka AdminHomePage. Jika bukan, buka HomePage
      widget.userRole == 'admin' ? AdminHomePage(userId: widget.userId) : const HomePage(),
      
      const SearchPage(), 
      const HistoryPage(),
      ProfilePage(userId: widget.userId), // 🛠️ Meneruskan userId ke ProfilePage
    ];

    return Scaffold(
      body: pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF0A3966), // Samakan birunya dengan Header
        unselectedItemColor: Colors.grey,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Cari'),
          BottomNavigationBarItem(icon: Icon(Icons.receipt_long), label: 'Transaksi'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profil'),
        ],
      ),
    );
  }
}