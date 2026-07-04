import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../helpers/config.dart';
import 'package:image_picker/image_picker.dart';

class ProfilePage extends StatefulWidget {
  // 🛠️ Menerima userId secara dinamis dari halaman Login
  final String userId;

  const ProfilePage({super.key, required this.userId});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  Map<String, dynamic>? userData;
  bool isLoading = true;

  // Controller untuk Form Edit
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();

  // Variabel untuk menampung data foto di Flutter Web
  XFile? _pickedFile;
  Uint8List? _webImage;

  // Ubah Base URL ke IP aktif milikmu jika berganti jaringan WiFi (misal: 192.168.18.132 atau 192.168.1.43)
  final url = Uri.parse("${Config.baseUrl}auth.php");

  @override
  void initState() {
    super.initState();
    fetchProfileData();
  }

  // 1. Fungsi Mengambil Data Profil dari Backend (SOLUSI STUCK LOADING)
  Future<void> fetchProfileData() async {
    if (!mounted) return;
    setState(() => isLoading = true);

    try {
      final response = await http.get(
        Uri.parse("${Config.baseUrl}get_profile.php?user_id=${widget.userId}"),
      ).timeout(const Duration(seconds: 10)); // Menghindari request menggantung selamanya

      if (response.statusCode == 200) {
        final result = json.decode(response.body);
        if (result['success'] == true) {
          setState(() {
            userData = result['user'];
            _nameController.text = userData?['nama'] ?? '';
            _phoneController.text = userData?['telepon'] == "Belum diatur" ? "" : (userData?['telepon'] ?? '');
            _addressController.text = userData?['alamat'] == "Belum diatur" ? "" : (userData?['alamat'] ?? '');
          });
        } else {
          _showSnackBar("Gagal memuat: ${result['message'] ?? 'Respons server tidak valid'}");
        }
      } else {
        _showSnackBar("Server Error: Kode status ${response.statusCode}");
      }
    } catch (e) {
      _showSnackBar("Gagal terhubung ke server: $e");
    } finally {
      // PENTING: isLoading harus di-set ke false di blok finally agar loading pasti berhenti apa pun yang terjadi
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  // Helper untuk menampilkan SnackBar dengan aman lintas async
  void _showSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // Dialog Pilihan Sumber Gambar (Kamera atau Galeri)
  void _showImageSourceOptions(BuildContext context, VoidCallback onImagePicked) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library, color: Color(0xFF0A3966)),
              title: const Text("Pilih dari Galeri"),
              onTap: () async {
                Navigator.pop(context);
                await _pickImage(ImageSource.gallery);
                onImagePicked();
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera, color: Color(0xFF0A3966)),
              title: const Text("Ambil dari Kamera"),
              onTap: () async {
                Navigator.pop(context);
                await _pickImage(ImageSource.camera);
                onImagePicked();
              },
            ),
          ],
        ),
      ),
    );
  }

  // 2. Fitur Memilih Foto Profil
  Future<void> _pickImage(ImageSource source) async {
    final ImagePicker picker = ImagePicker();
    XFile? image = await picker.pickImage(source: source);
    if (image != null) {
      var f = await image.readAsBytes();
      setState(() {
        _webImage = f;
        _pickedFile = image;
      });
    }
  }

  // 3. Fungsi Menyimpan Hasil Edit ke Server
  Future<void> _updateProfile() async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse("${Config.baseUrl}update_profile.php"),
      );

      request.fields['user_id'] = widget.userId;
      request.fields['name'] = _nameController.text;
      request.fields['telepon'] = _phoneController.text;
      request.fields['alamat'] = _addressController.text;

      if (_pickedFile != null && _webImage != null) {
        request.files.add(http.MultipartFile.fromBytes(
          'foto',
          _webImage!,
          filename: _pickedFile!.name,
        ));
      }

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (!mounted) return;
      Navigator.pop(context); // Tutup Loading Dialog

      final result = json.decode(response.body);
      if (result['status'] == 'success') {
        setState(() {
          _webImage = null;
          _pickedFile = null;
        });
        _showSnackBar(result['message'] ?? "Profil berhasil diperbarui!");
        fetchProfileData();
      } else {
        _showSnackBar("Gagal: ${result['message']}");
      }
    } catch (e) {
      if (!mounted) return;
      Navigator.pop(context); // Tutup Loading Dialog
      _showSnackBar("Terjadi kesalahan sistem: $e");
    }
  }

  // 4. Dialog Pop-up Form Edit Profil
  void _showEditDialog() {
    String fotoUrl = "${Config.baseUrl}uploads/${userData?['foto'] ?? ""}";
    // FIX: Gunakan perbandingan '== true' untuk menghindari komplain tipe bool? dari analizer Dart
    bool isServerFotoExist = (userData?['foto'] != null && userData?['foto'].toString().trim().isNotEmpty == true);

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: const Text("Edit Profil Saya"),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GestureDetector(
                    onTap: () {
                      _showImageSourceOptions(context, () {
                        setDialogState(() {});
                      });
                    },
                    child: CircleAvatar(
                      radius: 40,
                      backgroundColor: Colors.grey[300],
                      backgroundImage: _webImage != null
                          ? MemoryImage(_webImage!)
                          : (isServerFotoExist ? NetworkImage(fotoUrl) : null) as ImageProvider?,
                      child: _webImage == null && !isServerFotoExist
                          ? const Icon(Icons.camera_alt, size: 30, color: Colors.white)
                          : null,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text("Klik lingkaran untuk ubah foto", style: TextStyle(fontSize: 12)),
                  const SizedBox(height: 15),
                  TextField(
                    controller: _nameController,
                    decoration: const InputDecoration(labelText: "Nama Lengkap", border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _phoneController,
                    decoration: const InputDecoration(labelText: "Nomor Telepon", border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _addressController,
                    maxLines: 2,
                    decoration: const InputDecoration(labelText: "Alamat Tinggal", border: OutlineInputBorder()),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Batal", style: TextStyle(color: Colors.grey)),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  _updateProfile();
                },
                child: const Text("Simpan"),
              ),
            ],
          );
        },
      ),
    );
  }

  // 5. Fungsi Logika Keluar Akun (Logout)
  void _logout() {
    _showSnackBar("Berhasil keluar dari akun");
    
    // Memastikan tidak memicu eror 'generator route' hantu di main.dart dengan memanggil rute statis
    Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    String fotoUrl = "${Config.baseUrl}uploads/${userData?['foto'] ?? ""}";
    // FIX: Gunakan perbandingan '== true' untuk mengatasi error "A nullable expression of type bool?"
    bool isFotoValid = (userData?['foto'] != null && userData?['foto'].toString().trim().isNotEmpty == true);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Profil Saya"),
        backgroundColor: const Color(0xFF0A3966),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: _showEditDialog,
          )
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 30),
              color: const Color(0xFF0A3966),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: Colors.white,
                    backgroundImage: isFotoValid ? NetworkImage(fotoUrl) : null,
                    child: !isFotoValid
                        ? const Icon(Icons.person, size: 50, color: Color(0xFF0A3966))
                        : null,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    userData?['nama'] ?? 'User',
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    userData?['email'] ?? 'email@example.com',
                    style: const TextStyle(fontSize: 14, color: Colors.white70),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Card Detail Data Informasi Pengguna (FIX: Sintaks & Penempatan Kurung Berantakan)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Card(
                elevation: 3,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _buildProfileItem(Icons.badge, "Nama Lengkap", userData?['nama'] ?? '-'),
                      const Divider(),
                      _buildProfileItem(Icons.phone, "Nomor Telepon", userData?['telepon'] ?? 'Belum diatur'),
                      const Divider(),
                      _buildProfileItem(Icons.location_on, "Alamat Tinggal", userData?['alamat'] ?? 'Belum diatur'),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 30),

            // SECTION 3: TOMBOL LOGOUT
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.logout),
                  label: const Text("Keluar Akun", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red.shade700,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: _logout,
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileItem(IconData icon, String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF0A3966), size: 28),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                const SizedBox(height: 2),
                Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}