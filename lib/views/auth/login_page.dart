import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../main_layout/main_navigation.dart';
import 'register_page.dart'; 
import '../../helpers/config.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  
  bool _isLoading = false;
  // Variabel untuk mengontrol visibilitas password
  bool _obscurePassword = true; 

  Future<void> _login() async {
    setState(() => _isLoading = true);
    
    // GANTI IP INI SESUAI HASIL 'ipconfig' DI LAPTOPMU
    final String apiUrl = "${Config.baseUrl}auth.php";

    try {
      final response = await http.post(Uri.parse(apiUrl), body: {
        "action": "login",
        "email": _emailController.text,
        "password": _passwordController.text,
      });

      final data = jsonDecode(response.body);
      
      if (data['status'] == 'success') {
        if (!mounted) return;

        // 🛠️ PERBAIKAN UTAMA: Deteksi ID berlapis (Antisipasi salah penamaan key di PHP)
        String loggedInUserId = "";
        
        if (data['user_id'] != null) {
          loggedInUserId = data['user_id'].toString();
        } else if (data['id'] != null) {
          loggedInUserId = data['id'].toString();
        } else if (data['user'] != null && data['user']['id'] != null) {
          loggedInUserId = data['user']['id'].toString();
        }

        // 🔍 Validasi: Jika ID tetap tidak ketemu atau bernilai "null"
        if (loggedInUserId.isEmpty || loggedInUserId == "null") {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Eror: ID Pengguna gagal diekstrak. Cek struktur JSON auth.php!"),
              backgroundColor: Colors.orange,
            ),
          );
          return;
        }

        // 🛠️ TAMBAHAN BARU: Tangkap role dari respon database (default ke 'customer' jika kosong)
        String userRole = 'customer';
        if (data['data'] != null && data['data']['role'] != null) {
          userRole = data['data']['role'].toString();
        }

        // Cetak di log untuk memastikan ID dan Role yang dikirim valid
        print("DEBUG LOGIN: Berhasil masuk, mengoper ID -> $loggedInUserId | ROLE -> $userRole");

        // 🛠️ PERUBAHAN: Oper loggedInUserId DAN userRole ke MainNavigation
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => MainNavigation(userId: loggedInUserId, userRole: userRole),
          ),
        );
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(data['message'])));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Koneksi ke server gagal: $e")),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.library_music, size: 80, color: Color(0xFF003366)),
              const SizedBox(height: 16),
              const Text("Login K-Merch Hub", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              const SizedBox(height: 32),
              TextField(
                controller: _emailController,
                decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 16),
              
              // TEXTFIELD PASSWORD YANG SUDAH DIPERBARUI
              TextField(
                controller: _passwordController,
                obscureText: _obscurePassword, // Menggunakan variabel boolean
                decoration: InputDecoration(
                  labelText: 'Password', 
                  border: const OutlineInputBorder(),
                  // Tambahan tombol ikon mata
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword ? Icons.visibility_off : Icons.visibility,
                      color: Colors.grey,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                  ),
                ),
              ),
              // ---------------------------------------

              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF003366), foregroundColor: Colors.white),
                  onPressed: _isLoading ? null : _login,
                  child: _isLoading ? const CircularProgressIndicator(color: Colors.white) : const Text("Login", style: TextStyle(fontSize: 18)),
                ),
              ),
              const SizedBox(height: 10),
              // TOMBOL NAVIGASI KE REGISTER
              TextButton(
                onPressed: () {
                  Navigator.push(
                    context, 
                    MaterialPageRoute(builder: (context) => const RegisterPage())
                  );
                },
                child: const Text(
                  "Belum punya akun? Daftar di sini",
                  style: TextStyle(color: Color(0xFF003366), fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}