
import 'package:flutter/material.dart';

import 'api_service.dart';
import 'auth_service.dart';
import 'login_page.dart';
import 'catalog_page.dart';
import 'cart_page.dart';
import 'detail_page.dart';
import 'favorite_page.dart';
import 'favorite_service.dart';
import 'cart_service.dart';
import 'product_image.dart';
import 'order_history_page.dart';
import 'notification_service.dart';
import 'notification_page.dart';

// ======================================================
// WARNA GLOWCARE
// ======================================================

const Color glowPink = Color(0xFFD96F91);
const Color glowDarkPink = Color(0xFFB94F78);
const Color glowSoftPink = Color(0xFFFFE8EF);
const Color glowCream = Color(0xFFFFFAFC);
const Color glowText = Color(0xFF493B40);

// ======================================================
// FORMAT HARGA
// ======================================================

String formatRupiah(num value) {
  final number = value.round().toString();
  final buffer = StringBuffer();

  for (int i = 0; i < number.length; i++) {
    buffer.write(number[i]);

    final remaining = number.length - i - 1;

    if (remaining > 0 && remaining % 3 == 0) {
      buffer.write('.');
    }
  }

  return 'Rp$buffer';
}

// ======================================================
// MAIN
// ======================================================

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await FavoriteService.loadFavorites();
  await CartService.loadCart();
  await NotificationService.loadNotifications();

  runApp(const GlowCareApp());
}

// ======================================================
// APLIKASI UTAMA
// ======================================================

class GlowCareApp extends StatelessWidget {
  const GlowCareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'GlowCare',
      theme: ThemeData(
        scaffoldBackgroundColor: glowCream,
        primaryColor: glowPink,
        colorScheme: ColorScheme.fromSeed(
          seedColor: glowPink,
          primary: glowPink,
          secondary: glowDarkPink,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: glowCream,
          foregroundColor: glowText,
          elevation: 0,
        ),
        useMaterial3: true,
      ),
      home: const AuthGate(),
    );
  }
}

// ======================================================
// AUTH GATE
// ======================================================

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late Future<Map<String, dynamic>?> userFuture;

  bool showPromoAfterLogin = false;

  @override
  void initState() {
    super.initState();
    userFuture = AuthService.getCurrentUser();
  }

  void handleLoginSuccess() {
    setState(() {
      showPromoAfterLogin = true;
      userFuture = AuthService.getCurrentUser();
    });
  }

  void handleLogout() {
    setState(() {
      showPromoAfterLogin = false;
      userFuture = AuthService.getCurrentUser();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>?>(
      future: userFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(
                color: glowPink,
              ),
            ),
          );
        }

        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Gagal memuat akun.'),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        userFuture = AuthService.getCurrentUser();
                      });
                    },
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            ),
          );
        }

        final user = snapshot.data;

        if (user == null) {
          return LoginPage(
            onLoginSuccess: handleLoginSuccess,
          );
        }

        return HomePage(
          key: ValueKey(user['email']),
          user: user,
          onLogout: handleLogout,
          showPromoAfterLogin: showPromoAfterLogin,
        );
      },
    );
  }
}

// ======================================================
// HOME PAGE
// ======================================================

class HomePage extends StatefulWidget {
  final Map<String, dynamic> user;
  final VoidCallback onLogout;
  final bool showPromoAfterLogin;

  const HomePage({
    super.key,
    required this.user,
    required this.onLogout,
    this.showPromoAfterLogin = false,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int selectedIndex = 0;

  bool isLoading = true;
  bool promoDialogShown = false;

  String? errorMessage;

  List<Map<String, dynamic>> products = [];

  @override
  void initState() {
    super.initState();
    loadProducts();
  }

  // ====================================================
  // MEMUAT PRODUK
  // ====================================================

  Future<void> loadProducts() async {
    if (mounted) {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });
    }

    try {
      final result = await ApiService.fetchProducts();

      if (!mounted) return;

      setState(() {
        products = result;
        isLoading = false;
        errorMessage = null;
      });

      await createPromoNotifications(result);

      if (!mounted) return;

      if (widget.showPromoAfterLogin && !promoDialogShown) {
        promoDialogShown = true;

        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            showPromoDialog();
          }
        });
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = e.toString();
      });
    }
  }

  // ====================================================
  // MEMBUAT NOTIFIKASI PROMO
  // ====================================================

  Future<void> createPromoNotifications(
      List<Map<String, dynamic>> items,
      ) async {
    final promoProducts = items.where((product) {
      final discount =
          (product['discountPercent'] as num?)?.toInt() ?? 0;

      return discount > 0;
    }).toList();

    if (promoProducts.isEmpty) return;

    final alreadyHasPromo =
    NotificationService.notifications.value.any(
          (item) => item['title'] == 'Promo spesial Wardah!',
    );

    if (alreadyHasPromo) return;

    await NotificationService.addNotification(
      title: 'Promo spesial Wardah!',
      message:
      'Nikmati diskon hingga 20% untuk produk Wardah pilihan. '
          'Yuk, cek katalog GlowCare!',
      type: 'promo',
    );
  }

  // ====================================================
  // NAMA PENGGUNA
  // ====================================================

  String get userName {
    final name = widget.user['name']?.toString().trim();

    if (name == null || name.isEmpty) {
      return 'Beauty Lover';
    }

    return name;
  }

  // ====================================================
  // NAVIGASI
  // ====================================================

  void changePage(int index) {
    if (index < 0 || index > 3) return;

    setState(() {
      selectedIndex = index;
    });
  }

  void openProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProfilePage(
          user: widget.user,
          onLogout: widget.onLogout,
        ),
      ),
    );
  }

  void openNotifications() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const NotificationPage(),
      ),
    );
  }

  // ====================================================
  // POP-UP PROMO
  // ====================================================

  void showPromoDialog() {
    final promoProducts = products.where((product) {
      final discount =
          (product['discountPercent'] as num?)?.toInt() ?? 0;

      return discount > 0;
    }).toList();

    if (promoProducts.isEmpty || !mounted) return;

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(25),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.celebration,
                  size: 55,
                  color: glowDarkPink,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Yeay! Ada Promo Spesial! 💕',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: glowDarkPink,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Nikmati diskon hingga 20% '
                      'untuk produk Wardah pilihan di GlowCare!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: glowText,
                  ),
                ),
                const SizedBox(height: 18),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  decoration: BoxDecoration(
                    color: glowSoftPink,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: const Column(
                    children: [
                      Text(
                        'DISKON HINGGA',
                        style: TextStyle(
                          color: glowDarkPink,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '20%',
                        style: TextStyle(
                          color: glowDarkPink,
                          fontSize: 38,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '10% • 15% • 20%',
                        style: TextStyle(
                          color: glowText,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: glowDarkPink,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: () {
                      Navigator.pop(dialogContext);
                      changePage(1);
                    },
                    child: const Text('Lihat Produk Promo'),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                  },
                  child: const Text(
                    'Nanti Saja',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ====================================================
  // MEMBANGUN HALAMAN
  // ====================================================

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      buildHomeContent(),
      CatalogPage(
        products: products,
        onRefresh: loadProducts,
      ),
      const FavoritePage(),
      const CartPage(),
    ];

    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: selectedIndex,
          children: pages,
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        onTap: changePage,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: glowDarkPink,
        unselectedItemColor: Colors.grey,
        backgroundColor: Colors.white,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Beranda',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.grid_view_outlined),
            activeIcon: Icon(Icons.grid_view),
            label: 'Katalog',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite_border),
            activeIcon: Icon(Icons.favorite),
            label: 'Favorit',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_bag_outlined),
            activeIcon: Icon(Icons.shopping_bag),
            label: 'Keranjang',
          ),
        ],
      ),
    );
  }

  // ====================================================
  // KONTEN BERANDA
  // ====================================================

  Widget buildHomeContent() {
    final categories = products
        .map((product) => product['category']?.toString() ?? '')
        .where((category) => category.isNotEmpty)
        .toSet()
        .toList();

    final recommendations = products.take(4).toList();

    return RefreshIndicator(
      color: glowPink,
      onRefresh: loadProducts,
      child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          buildHomeHeader(),
          const SizedBox(height: 25),
          Text(
            'Hai, $userName! 💕',
            style: const TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
              color: glowText,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Temukan skincare yang cocok untuk kulitmu.',
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 20),
          buildWelcomeBanner(),
          const SizedBox(height: 25),
          const Text(
            'Kategori Produk',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: glowText,
            ),
          ),
          const SizedBox(height: 12),
          if (isLoading)
            const Center(
              child: CircularProgressIndicator(color: glowPink),
            )
          else if (categories.isNotEmpty)
            Wrap(
              spacing: 9,
              runSpacing: 9,
              children: categories.map((category) {
                return ActionChip(
                  backgroundColor: glowSoftPink,
                  side: BorderSide.none,
                  label: Text(
                    category,
                    style: const TextStyle(
                      color: glowDarkPink,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onPressed: () {
                    changePage(1);
                  },
                );
              }).toList(),
            )
          else if (errorMessage != null)
              const Text('Kategori belum dapat dimuat.'),
          const SizedBox(height: 25),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Rekomendasi Untukmu',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: glowText,
                ),
              ),
              TextButton(
                onPressed: () => changePage(1),
                child: const Text(
                  'Lihat Semua',
                  style: TextStyle(color: glowDarkPink),
                ),
              ),
            ],
          ),
          if (isLoading)
            const Center(
              child: CircularProgressIndicator(color: glowPink),
            )
          else if (errorMessage != null)
            buildErrorMessage()
          else if (recommendations.isEmpty)
              const Text('Belum ada produk tersedia.')
            else
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: recommendations.length,
                gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.67,
                ),
                itemBuilder: (context, index) {
                  return buildProductCard(recommendations[index]);
                },
              ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  // ====================================================
  // HEADER BERANDA
  // ====================================================

  Widget buildHomeHeader() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: glowSoftPink,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(
            Icons.spa_outlined,
            color: glowDarkPink,
            size: 28,
          ),
        ),
        const SizedBox(width: 10),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'GlowCare',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                  color: glowDarkPink,
                ),
              ),
              Text(
                'Your Beauty, Your Glow',
                style: TextStyle(
                  fontSize: 11,
                  color: glowText,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Profil',
          onPressed: openProfile,
          icon: const Icon(
            Icons.account_circle_outlined,
            color: glowDarkPink,
          ),
        ),
        ValueListenableBuilder<List<Map<String, dynamic>>>(
          valueListenable: NotificationService.notifications,
          builder: (context, items, child) {
            final unread = NotificationService.unreadCount;

            return IconButton(
              tooltip: 'Notifikasi',
              onPressed: openNotifications,
              icon: Stack(
                clipBehavior: Clip.none,
                children: [
                  const Icon(
                    Icons.notifications_outlined,
                    color: glowDarkPink,
                  ),
                  if (unread > 0)
                    Positioned(
                      right: -5,
                      top: -5,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        constraints: const BoxConstraints(
                          minWidth: 17,
                          minHeight: 17,
                        ),
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          unread > 9 ? '9+' : '$unread',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
        IconButton(
          tooltip: 'Favorit',
          onPressed: () => changePage(2),
          icon: const Icon(
            Icons.favorite_border,
            color: glowDarkPink,
          ),
        ),
        IconButton(
          tooltip: 'Keranjang',
          onPressed: () => changePage(3),
          icon: const Icon(
            Icons.shopping_bag_outlined,
            color: glowDarkPink,
          ),
        ),
      ],
    );
  }

  // ====================================================
  // BANNER BERANDA
  // ====================================================

  Widget buildWelcomeBanner() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFFF6B8CA),
            Color(0xFFE58AA8),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Glow Your Beauty ✨',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Rawat kulitmu dan temukan produk '
                'kecantikan favoritmu bersama GlowCare.',
            style: TextStyle(
              color: Colors.white,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  // ====================================================
  // PESAN ERROR PRODUK
  // ====================================================

  Widget buildErrorMessage() {
    return Column(
      children: [
        Text(
          errorMessage ?? 'Terjadi kesalahan.',
          style: const TextStyle(color: Colors.red),
          textAlign: TextAlign.center,
        ),
        TextButton(
          onPressed: loadProducts,
          child: const Text('Coba Lagi'),
        ),
      ],
    );
  }

  // ====================================================
  // KARTU PRODUK
  // ====================================================

  Widget buildProductCard(Map<String, dynamic> product) {
    final discount =
        (product['discountPercent'] as num?)?.toInt() ?? 0;

    final originalPrice =
        (product['originalPrice'] as num?)?.toDouble() ?? 0;

    final price =
        (product['priceValue'] as num?)?.toDouble() ?? 0;

    final name = product['name']?.toString() ?? 'Produk Wardah';

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DetailPage(product: product),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: glowSoftPink),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(16),
                      ),
                      child: ProductImage(
                        path: product['image']?.toString() ?? '',
                      ),
                    ),
                  ),
                  if (discount > 0)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: glowDarkPink,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'DISKON $discount%',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    top: 3,
                    right: 3,
                    child: ValueListenableBuilder<
                        Map<String, Map<String, dynamic>>>(
                      valueListenable: FavoriteService.favorites,
                      builder: (context, favorites, child) {
                        final isFavorite =
                        FavoriteService.isFavorite(product);

                        return IconButton(
                          onPressed: () {
                            FavoriteService.toggleFavorite(product);
                          },
                          icon: Icon(
                            isFavorite
                                ? Icons.favorite
                                : Icons.favorite_border,
                            color: glowDarkPink,
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: glowText,
                    ),
                  ),
                  const SizedBox(height: 5),
                  if (discount > 0)
                    Text(
                      formatRupiah(originalPrice),
                      style: const TextStyle(
                        fontSize: 10,
                        color: Colors.grey,
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),
                  Text(
                    formatRupiah(price),
                    style: const TextStyle(
                      color: glowDarkPink,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ======================================================
// PROFILE PAGE
// ======================================================

class ProfilePage extends StatelessWidget {
  final Map<String, dynamic> user;
  final VoidCallback onLogout;

  const ProfilePage({
    super.key,
    required this.user,
    required this.onLogout,
  });

  Future<void> logout(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Keluar Akun'),
          content: const Text(
            'Apakah kamu yakin ingin keluar dari GlowCare?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Keluar'),
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      await AuthService.logout();

      onLogout();

      if (context.mounted) {
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil Saya'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const CircleAvatar(
            radius: 45,
            backgroundColor: glowSoftPink,
            child: Icon(
              Icons.person,
              size: 50,
              color: glowDarkPink,
            ),
          ),
          const SizedBox(height: 15),
          Center(
            child: Text(
              user['name']?.toString() ?? 'Pengguna GlowCare',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 20,
                color: glowText,
              ),
            ),
          ),
          const SizedBox(height: 5),
          Center(
            child: Text(
              user['email']?.toString() ?? '',
              style: const TextStyle(color: Colors.grey),
            ),
          ),
          const SizedBox(height: 30),
          ListTile(
            leading: const Icon(
              Icons.receipt_long_outlined,
              color: glowDarkPink,
            ),
            title: const Text('Riwayat Pesanan'),
            subtitle: const Text(
              'Lihat daftar pesanan sebelumnya',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => OrderHistoryPage(user: user),
                ),
              );
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(
              Icons.logout,
              color: Colors.red,
            ),
            title: const Text(
              'Keluar Akun',
              style: TextStyle(color: Colors.red),
            ),
            onTap: () => logout(context),
          ),
        ],
      ),
    );
  }
}
