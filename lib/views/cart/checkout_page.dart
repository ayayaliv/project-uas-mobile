import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../helpers/config.dart';
import 'dart:convert';
import 'cart_data.dart';
// NOTE: Import home_page.dart sudah dihapus karena kita pakai trik popUntil yang lebih aman

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  String _selectedMethod = "Transfer Bank";

  int hitungTotal() {
    int total = 0;
    for (var item in globalCart) {
      total += (item['price'] as int) * (item['quantity'] as int);
    }
    return total;
  }

  Future<void> _processCheckout() async {
    final String apiUrl = "${Config.baseUrl}checkout.php";
    try {
      final response = await http.post(Uri.parse(apiUrl), body: {
        "user_id": "1", 
        "total_price": hitungTotal().toString(), 
        "payment_method": _selectedMethod,
      });
      
      // --- PERBAIKAN 1: Gunakan !mounted ---
      if (!mounted) return;
      // -------------------------------------
      
      final data = jsonDecode(response.body);
      
      // Update data global & bersihkan keranjang
      setState(() {
        globalHistory.add({
          "invoice": "INV/${DateTime.now().millisecondsSinceEpoch}",
          "method": _selectedMethod,
          "total": hitungTotal(),
          "items": List.from(globalCart),
        });
        globalCart.clear(); 
      });

      // Tampilkan notifikasi sukses
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(data['message'] ?? "Pembayaran Berhasil!"), backgroundColor: Colors.green),
      );

      // --- PERBAIKAN NAVIGASI NAVBAR BAWAH ---
      // Daripada push halaman baru yang bikin tumpuk, kita pop (tutup) semua halaman 
      // sampai kembali ke halaman utama (root) yang pasti ada BottomNavigationBar-nya.
      Navigator.popUntil(context, (route) => route.isFirst);
      // ---------------------------------------
      
    } catch (e) {
      debugPrint("Error: $e");
      
      // --- PERBAIKAN 2: Tambahkan !mounted sebelum akses context di dalam catch ---
      if (!mounted) return;
      // ---------------------------------------------------------------------------
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Gagal memproses pembayaran"), backgroundColor: Colors.red)
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Checkout"), 
        backgroundColor: const Color(0xFF003366), 
        foregroundColor: Colors.white
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text("Ringkasan Pesanan", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                ...globalCart.map((item) => ListTile(
                  title: Text(item['name']),
                  subtitle: Text("x${item['quantity']}"),
                  trailing: Text("Rp ${item['price'] * item['quantity']}"),
                )),
                const Divider(),
                const Text("Pilih Metode Pembayaran", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                
                // --- PERBAIKAN RADIO BUTTON (MENGHILANGKAN GARIS BIRU) ---
                RadioListTile<String>(
                  title: const Text("Transfer Bank"),
                  value: "Transfer Bank",
                  // ignore: deprecated_member_use
                  groupValue: _selectedMethod,
                  // ignore: deprecated_member_use
                  onChanged: (val) {
                    if (val != null) {
                      setState(() => _selectedMethod = val);
                    }
                  },
                ),
                RadioListTile<String>(
                  title: const Text("E-Wallet"),
                  value: "E-Wallet",
                  // ignore: deprecated_member_use
                  groupValue: _selectedMethod,
                  // ignore: deprecated_member_use
                  onChanged: (val) {
                    if (val != null) {
                      setState(() => _selectedMethod = val);
                    }
                  },
                ),
                // ---------------------------------------------------------
              ],
            ),
          ),
          // Bagian Container Total Tagihan & Tombol Bayar
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [BoxShadow(color: Colors.grey.shade300, blurRadius: 10)],
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Total Tagihan:", style: TextStyle(fontSize: 16)),
                    Text(
                      "Rp ${hitungTotal()}", 
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF003366))
                    ),
                  ],
                ),
                const SizedBox(height: 15),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                    backgroundColor: const Color(0xFF003366),
                    foregroundColor: Colors.white,
                  ),
                  onPressed: _processCheckout,
                  child: const Text("Bayar Sekarang"),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}