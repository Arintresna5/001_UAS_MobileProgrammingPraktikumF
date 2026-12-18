
import 'package:flutter/material.dart';

import 'main.dart';
import 'cart_service.dart';
import 'order_service.dart';

class CheckoutPage extends StatefulWidget {
  final Map<String, dynamic> user;

  const CheckoutPage({
    super.key,
    required this.user,
  });

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final addressController = TextEditingController();

  bool isLoading = false;

  Future<void> processCheckout() async {
    if (addressController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Alamat pengiriman wajib diisi.'),
        ),
      );
      return;
    }

    if (CartService.cart.value.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Keranjang masih kosong.'),
        ),
      );
      return;
    }

    final customerEmail =
        widget.user['email']?.toString().trim() ?? '';

    if (customerEmail.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Email akun tidak ditemukan. Silakan login ulang.'),
        ),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final products = CartService.cart.value.values
          .map((item) => Map<String, dynamic>.from(item))
          .toList();

      final total = CartService.totalPrice;

      await OrderService.saveOrder(
        products: products,
        total: total,
        customerName:
        widget.user['name']?.toString() ?? 'Pengguna',
        customerEmail: customerEmail,
        address: addressController.text.trim(),
      );

      await CartService.clearCart();

      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return AlertDialog(
            title: const Text('Checkout Berhasil!'),
            content: const Text(
              'Pesanan berhasil disimpan. '
                  'Kamu dapat melihatnya di halaman riwayat pesanan.',
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                  Navigator.pop(context, true);
                },
                child: const Text('Selesai'),
              ),
            ],
          );
        },
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Checkout gagal: $e'),
        ),
      );
    }
  }

  @override
  void dispose() {
    addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final items = CartService.cart.value.values.toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Checkout'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Text(
            'Ringkasan Pesanan',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),

          ...items.map((item) {
            final quantity = item['quantity'] as int? ?? 1;
            final price = (item['priceValue'] as num?) ?? 0;

            return Card(
              color: Colors.white,
              child: ListTile(
                title: Text(item['name']?.toString() ?? ''),
                subtitle: Text('$quantity produk'),
                trailing: Text(
                  formatRupiah(price * quantity),
                ),
              ),
            );
          }),

          const SizedBox(height: 18),

          const Text(
            'Alamat Pengiriman',
            style: TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),

          TextField(
            controller: addressController,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: 'Masukkan alamat lengkap...',
              filled: true,
              fillColor: glowSoftPink,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),

          const SizedBox(height: 20),

          Card(
            color: glowSoftPink,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total Pembayaran',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    formatRupiah(CartService.totalPrice),
                    style: const TextStyle(
                      color: glowDarkPink,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          SizedBox(
            height: 50,
            child: ElevatedButton(
              onPressed: isLoading ? null : processCheckout,
              style: ElevatedButton.styleFrom(
                backgroundColor: glowPink,
                foregroundColor: Colors.white,
              ),
              child: isLoading
                  ? const CircularProgressIndicator(
                color: Colors.white,
              )
                  : const Text('Konfirmasi Pesanan'),
            ),
          ),

          const SizedBox(height: 10),

          const Text(
            'Pembayaran dan pengiriman hanya simulasi '
                'untuk demonstrasi aplikasi.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              color: Colors.black54,
            ),
          ),
        ],
      ),
    );
  }
}
