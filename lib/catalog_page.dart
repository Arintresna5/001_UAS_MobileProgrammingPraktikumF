
import 'package:flutter/material.dart';

import 'main.dart';
import 'detail_page.dart';
import 'favorite_service.dart';
import 'product_image.dart';

class CatalogPage extends StatefulWidget {
  final List<Map<String, dynamic>> products;
  final Future<void> Function()? onRefresh;
  final String? initialCategory;

  const CatalogPage({
    super.key,
    required this.products,
    this.onRefresh,
    this.initialCategory,
  });

  @override
  State<CatalogPage> createState() => _CatalogPageState();
}

class _CatalogPageState extends State<CatalogPage> {
  final TextEditingController searchController =
  TextEditingController();

  String selectedCategory = 'Semua';

  final List<String> categories = const [
    'Semua',
    'Skincare',
    'Cleanser',
    'Makeup Remover',
    'Moisturizer',
    'Serum',
    'Sunscreen',
    'Lip Care',
    'Lip Makeup',
    'Makeup',
  ];

  final List<String> skincareCategories = const [
    'Cleanser',
    'Makeup Remover',
    'Moisturizer',
    'Serum',
    'Sunscreen',
  ];

  @override
  void initState() {
    super.initState();

    if (categories.contains(widget.initialCategory)) {
      selectedCategory = widget.initialCategory!;
    }
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> get filteredProducts {
    final query = searchController.text.toLowerCase();

    return widget.products.where((product) {
      final name =
      (product['name'] ?? '').toString().toLowerCase();

      final brand =
      (product['brand'] ?? '').toString().toLowerCase();

      final category =
      (product['category'] ?? '').toString();

      final matchesQuery =
          name.contains(query) || brand.contains(query);

      final matchesCategory =
          selectedCategory == 'Semua' ||
              (selectedCategory == 'Skincare' &&
                  skincareCategories.contains(category)) ||
              category == selectedCategory;

      return matchesQuery && matchesCategory;
    }).toList();
  }

  void openDetail(Map<String, dynamic> product) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetailPage(product: product),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = filteredProducts;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Katalog Produk',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: RefreshIndicator(
        color: glowPink,
        onRefresh: widget.onRefresh ?? () async {},
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
          children: [
            // Banner katalog
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFFFFDDE7),
                    Color(0xFFFFF0F4),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Temukan produk pilihanmu!',
                          style: TextStyle(
                            color: glowDarkPink,
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Jelajahi koleksi Wardah untuk perawatan dan kecantikan sehari-hari.',
                          style: TextStyle(
                            fontSize: 11,
                            height: 1.5,
                            color: glowText,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 8),
                  Icon(
                    Icons.spa_outlined,
                    color: glowDarkPink,
                    size: 48,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 17),

            // Kolom pencarian
            TextField(
              controller: searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Cari produk Wardah...',
                prefixIcon: const Icon(
                  Icons.search,
                  color: glowPink,
                ),
                suffixIcon: searchController.text.isNotEmpty
                    ? IconButton(
                  onPressed: () {
                    searchController.clear();
                    setState(() {});
                  },
                  icon: const Icon(Icons.close),
                )
                    : null,
                filled: true,
                fillColor: Colors.white,
                contentPadding:
                const EdgeInsets.symmetric(vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),

            const SizedBox(height: 18),

            // Judul kategori
            const Text(
              'Kategori Produk',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: glowText,
              ),
            ),

            const SizedBox(height: 10),

            // Filter kategori
            SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: categories.length,
                separatorBuilder: (_, __) =>
                const SizedBox(width: 7),
                itemBuilder: (context, index) {
                  final category = categories[index];
                  final active =
                      selectedCategory == category;

                  return ChoiceChip(
                    label: Text(category),
                    selected: active,
                    onSelected: (_) {
                      setState(() {
                        selectedCategory = category;
                      });
                    },
                    selectedColor: glowPink,
                    backgroundColor: Colors.white,
                    labelStyle: TextStyle(
                      color: active
                          ? Colors.white
                          : glowText,
                      fontSize: 11,
                      fontWeight: active
                          ? FontWeight.w600
                          : FontWeight.normal,
                    ),
                    side: BorderSide(
                      color: active
                          ? glowPink
                          : Colors.black12,
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 19),

            // Judul daftar produk
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Pilihan Produk',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                      color: glowText,
                    ),
                  ),
                ),
                Text(
                  '${items.length} produk',
                  style: const TextStyle(
                    color: Colors.black45,
                    fontSize: 11,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Grid produk
            if (items.isEmpty)
              Container(
                padding: const EdgeInsets.all(30),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Column(
                  children: [
                    Icon(
                      Icons.search_off,
                      size: 45,
                      color: glowPink,
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Produk tidak ditemukan',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: glowText,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Coba kata kunci atau kategori lainnya.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.black45,
                      ),
                    ),
                  ],
                ),
              )
            else
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: items.length,
                gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: .66,
                ),
                itemBuilder: (context, index) {
                  return _productCard(items[index]);
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _productCard(Map<String, dynamic> product) {
    final id = product['id'].toString();

    return InkWell(
      borderRadius: BorderRadius.circular(19),
      onTap: () => openDetail(product),
      child: Container(
        padding: const EdgeInsets.all(9),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(19),
          boxShadow: [
            BoxShadow(
              color: glowPink.withOpacity(.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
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
                      child: Container(
                        color: glowSoftPink,
                        child: ProductImage(
                          path: product['image'] ?? '',
                        ),
                      ),
                    ),
                  ),

                  // Tombol favorit
                  Positioned(
                    right: 5,
                    top: 5,
                    child: ValueListenableBuilder(
                      valueListenable: FavoriteService.favorites,
                      builder: (context, favorites, _) {
                        final isFavorite =
                        favorites.containsKey(id);

                        return InkWell(
                          onTap: () {
                            FavoriteService.toggleFavorite(
                              product,
                            );
                          },
                          child: CircleAvatar(
                            radius: 16,
                            backgroundColor: Colors.white,
                            child: Icon(
                              isFavorite
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              size: 17,
                              color: glowPink,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 7),

            Text(
              product['brand'] ?? 'Wardah',
              style: const TextStyle(
                fontSize: 10,
                color: glowPink,
              ),
            ),

            const SizedBox(height: 3),

            Text(
              product['name'] ?? '',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: glowText,
              ),
            ),

            const SizedBox(height: 4),

            Row(
              children: [
                const Icon(
                  Icons.star,
                  size: 13,
                  color: Colors.amber,
                ),
                const SizedBox(width: 3),
                Text(
                  '${product['rating'] ?? '-'}',
                  style: const TextStyle(
                    fontSize: 10,
                    color: Colors.black54,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 4),

            Text(
              formatRupiah(product['priceValue'] ?? 0),
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: glowDarkPink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
