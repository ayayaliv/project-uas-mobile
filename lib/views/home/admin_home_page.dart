import 'dart:convert';
import 'dart:io'; 
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import '../../helpers/config.dart';

class AdminHomePage extends StatefulWidget {
  final String userId;
  const AdminHomePage({super.key, required this.userId});

  @override
  State<AdminHomePage> createState() => _AdminHomePageState();
}

class _AdminHomePageState extends State<AdminHomePage> {
  List<Map<String, dynamic>> products = [];
  final ImagePicker _picker = ImagePicker();
  XFile? _selectedImage;

  // Helper untuk membersihkan URL agar tidak ada double slash
  String _buildImageUrl(String? fileName) {
    String base = Config.baseUrl.replaceAll(RegExp(r'/$'), '');
    return "$base/uploads/${fileName ?? 'placeholder.png'}";
  }

  @override
  void initState() {
    super.initState();
    fetchProducts();
  }

  Future<void> fetchProducts() async {
    final url = Uri.parse("${Config.baseUrl}products.php?action=read");
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final result = json.decode(response.body);
        if (result['status'] == "success") {
          setState(() {
            products = List<Map<String, dynamic>>.from(result['data']);
          });
        }
      }
    } catch (e) {
      debugPrint("Error fetching: $e");
    }
  }

  Future<void> _saveProduct({Map<String, dynamic>? product, required String nama, required String harga, required String stok}) async {
    final url = Uri.parse("${Config.baseUrl}products.php");
    
    var request = http.MultipartRequest('POST', url);
    request.fields['action'] = product == null ? "add" : "edit";
    if (product != null) request.fields['id'] = product['id'].toString();
    request.fields['name'] = nama;
    request.fields['price'] = harga;
    request.fields['stock'] = stok;
    request.fields['category'] = "Umum";

    if (_selectedImage != null) {
      request.files.add(await http.MultipartFile.fromPath('image', _selectedImage!.path));
    }

    try {
      var response = await request.send();
      if (response.statusCode == 200) {
        fetchProducts();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Berhasil disimpan!")));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() => _selectedImage = image);
    }
  }

  void _showProductForm({Map<String, dynamic>? product}) {
    _selectedImage = null;
    final TextEditingController namaController = TextEditingController(text: product?['name']);
    final TextEditingController hargaController = TextEditingController(text: product?['price']?.toString());
    final TextEditingController stokController = TextEditingController(text: product?['stock']?.toString());

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(product == null ? "Tambah Barang" : "Edit Barang"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                GestureDetector(
                  onTap: () async {
                    await _pickImage();
                    setDialogState(() {});
                  },
                  child: Container(
                    height: 100, width: 100,
                    color: Colors.grey[200],
                    child: _selectedImage != null
                        ? Image.file(File(_selectedImage!.path), fit: BoxFit.cover)
                        : (product != null && product['image_url'] != null)
                            ? Image.network(
                                _buildImageUrl(product['image_url']),
                                errorBuilder: (c, o, s) => const Icon(Icons.broken_image),
                              )
                            : const Icon(Icons.camera_alt),
                  ),
                ),
                TextField(controller: namaController, decoration: const InputDecoration(labelText: "Nama")),
                TextField(controller: hargaController, decoration: const InputDecoration(labelText: "Harga"), keyboardType: TextInputType.number),
                TextField(controller: stokController, decoration: const InputDecoration(labelText: "Stok"), keyboardType: TextInputType.number),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("Batal")),
            ElevatedButton(
              onPressed: () {
                _saveProduct(product: product, nama: namaController.text, harga: hargaController.text, stok: stokController.text);
                Navigator.pop(context);
              }, 
              child: const Text("Simpan")
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(Map<String, dynamic> item) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Hapus?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Batal")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              _deleteProduct(int.parse(item['id'].toString()));
              Navigator.pop(context);
            }, 
            child: const Text("Hapus", style: TextStyle(color: Colors.white))
          ),
        ],
      ),
    );
  }

  Future<void> _deleteProduct(int id) async {
    final url = Uri.parse("${Config.baseUrl}products.php");
    await http.post(url, body: {"action": "delete", "id": id.toString()});
    fetchProducts();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Admin Dashboard")),
      body: ListView.builder(
        itemCount: products.length,
        itemBuilder: (context, index) {
          final item = products[index];
          return ListTile(
            leading: Image.network(
              _buildImageUrl(item['image_url']),
              width: 50, height: 50, fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => const Icon(Icons.broken_image),
            ),
            title: Text(item['name'] ?? "No Name"),
            subtitle: Text("Rp ${item['price']} | Stok: ${item['stock']}"),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(icon: const Icon(Icons.edit), onPressed: () => _showProductForm(product: item)),
                IconButton(icon: const Icon(Icons.delete), onPressed: () => _confirmDelete(item)),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showProductForm(),
        child: const Icon(Icons.add),
      ),
    );
  }
}