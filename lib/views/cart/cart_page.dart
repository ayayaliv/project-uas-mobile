import 'package:flutter/material.dart';
import 'cart_data.dart';
import 'checkout_page.dart'; // Import file baru di bawah

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  int hitungTotal() {
    int total = 0;
    for (var item in globalCart) {
      total += (item['price'] as int) * (item['quantity'] as int);
    }
    return total;
  }

  void tambahJumlah(int index) {
    setState(() => globalCart[index]['quantity']++);
  }

  void kurangJumlah(int index) {
    setState(() {
      if (globalCart[index]['quantity'] > 1) {
        globalCart[index]['quantity']--;
      } else {
        globalCart.removeAt(index);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Keranjang'),
        backgroundColor: const Color(0xFF003366),
        foregroundColor: Colors.white,
      ),
      body: globalCart.isEmpty
          ? const Center(child: Text("Keranjangmu masih kosong"))
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: globalCart.length,
                    itemBuilder: (context, index) {
                      final item = globalCart[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        child: ListTile(
                          title: Text(item['name']),
                          subtitle: Text("Rp ${item['price'] * item['quantity']}"),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(icon: const Icon(Icons.remove_circle_outline, color: Colors.red), onPressed: () => kurangJumlah(index)),
                              Text("${item['quantity']}"),
                              IconButton(icon: const Icon(Icons.add_circle_outline, color: Colors.green), onPressed: () => tambahJumlah(index)),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.grey.shade300, blurRadius: 10)]),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Total: Rp ${hitungTotal()}", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF003366), foregroundColor: Colors.white),
                        onPressed: () {
                          // Navigasi ke halaman Checkout baru
                          Navigator.push(context, MaterialPageRoute(builder: (context) => const CheckoutPage()));
                        },
                        child: const Text("Bayar"),
                      )
                    ],
                  ),
                )
              ],
            ),
    );
  }
}