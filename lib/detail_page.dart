
import 'package:flutter/material.dart';

import 'main.dart';
import 'cart_service.dart';
import 'favorite_service.dart';
import 'product_image.dart';

class DetailPage extends StatelessWidget {
  final Map<String, dynamic> product;

  const DetailPage({
    super.key,
    required this.product,
  });

  @override
  Widget build(BuildContext context) {
    final id = product['id'].toString();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Produk'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 280,
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFFFFE8EF),
                    Color(0xFFFFF6F8),
                  ],
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: ProductImage(
                path: product['image'] ?? '',
              ),
            ),

            const SizedBox(height: 18),

            Row(
              children: [
                Expanded(
                  child: Text(
                    product['brand'] ?? 'Wardah',
                    style: const TextStyle(
                      color: glowPink,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                ValueListenableBuilder(
                  valueListenable: FavoriteService.favorites,
                  builder: (_, favorites, __) {
                    return IconButton(
                      onPressed: () {
                        FavoriteService.toggleFavorite(product);
                      },
                      icon: Icon(
                        favorites.containsKey(id)
                            ? Icons.favorite
                            : Icons.favorite_border,
                        color: glowPink,
                      ),
                    );
                  },
                ),
              ],
            ),

            Text(
              product['name'] ?? '',
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: glowText,
              ),
            ),

            const SizedBox(height: 8),

            Row(
              children: [
                const Icon(
                  Icons.star,
                  color: Colors.amber,
                  size: 18,
                ),
                const SizedBox(width: 4),
                Text('${product['rating'] ?? '-'}'),
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: glowSoftPink,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    product['category'] ?? 'Skincare',
                    style: const TextStyle(
                      color: glowDarkPink,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            Text(
              formatRupiah(product['priceValue'] ?? 0),
              style: const TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: glowDarkPink,
              ),
            ),

            const Text(
              'Harga contoh untuk keperluan demonstrasi aplikasi',
              style: TextStyle(
                fontSize: 10,
                color: Colors.black45,
              ),
            ),

            const SizedBox(height: 18),

            const Text(
              'Deskripsi Produk',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: glowText,
              ),
            ),

            const SizedBox(height: 7),

            Text(
              product['description'] ??
                  'Deskripsi belum tersedia.',
              style: const TextStyle(
                height: 1.55,
                color: Colors.black87,
              ),
            ),

            const SizedBox(height: 14),

            const Text(
              'Rekomendasi jenis kulit',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: glowText,
              ),
            ),

            const SizedBox(height: 6),

            Text(
              product['skin'] ??
                  'Periksa informasi produk pada kemasan.',
            ),

            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: glowPink,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    vertical: 15,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                onPressed: () async {
                  await CartService.addToCart(product);

                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Produk ditambahkan ke keranjang',
                        ),
                      ),
                    );
                  }
                },
                icon: const Icon(
                  Icons.shopping_bag_outlined,
                ),
                label: const Text('Tambah ke Keranjang'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
