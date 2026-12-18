
import 'package:flutter/material.dart';

import 'main.dart';
import 'detail_page.dart';
import 'favorite_service.dart';
import 'product_image.dart';

class FavoritePage extends StatelessWidget {
  const FavoritePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Produk Favorit',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: ValueListenableBuilder(
        valueListenable: FavoriteService.favorites,
        builder: (context, favorites, _) {
          final items = favorites.values.toList();

          if (items.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.favorite_border,
                    size: 58,
                    color: glowPink,
                  ),
                  SizedBox(height: 10),
                  Text(
                    'Belum ada produk favorit',
                    style: TextStyle(
                      color: glowText,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    'Tekan ikon hati pada produk untuk menyimpannya.',
                    style: TextStyle(
                      color: Colors.black45,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            );
          }

          return GridView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            gridDelegate:
            const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: .68,
            ),
            itemBuilder: (context, index) {
              final product = items[index];

              return InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => DetailPage(
                        product: product,
                      ),
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Stack(
                          children: [
                            Positioned.fill(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(14),
                                child: ProductImage(
                                  path: product['image'] ?? '',
                                ),
                              ),
                            ),
                            Positioned(
                              right: 4,
                              top: 4,
                              child: IconButton(
                                onPressed: () {
                                  FavoriteService.toggleFavorite(
                                    product,
                                  );
                                },
                                icon: const Icon(
                                  Icons.favorite,
                                  color: glowPink,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        product['name'] ?? '',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        formatRupiah(
                          product['priceValue'] ?? 0,
                        ),
                        style: const TextStyle(
                          color: glowDarkPink,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
