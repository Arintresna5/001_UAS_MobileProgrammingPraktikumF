
import 'package:flutter/material.dart';

import 'main.dart';
import 'order_service.dart';

class OrderHistoryPage extends StatefulWidget {
  final Map<String, dynamic> user;

  const OrderHistoryPage({
    super.key,
    required this.user,
  });

  @override
  State<OrderHistoryPage> createState() =>
      _OrderHistoryPageState();
}

class _OrderHistoryPageState extends State<OrderHistoryPage> {
  late Future<List<Map<String, dynamic>>> ordersFuture;

  @override
  void initState() {
    super.initState();
    loadOrders();
  }

  void loadOrders() {
    ordersFuture = OrderService.getOrders(
      userEmail: widget.user['email']?.toString() ?? '',
      userName: widget.user['name']?.toString() ?? '',
    );
  }

  Future<void> refreshOrders() async {
    setState(() {
      loadOrders();
    });

    await ordersFuture;
  }

  String formatDate(String? value) {
    if (value == null) return '-';

    final date = DateTime.tryParse(value);
    if (date == null) return '-';

    final local = date.toLocal();

    return '${local.day.toString().padLeft(2, '0')}/'
        '${local.month.toString().padLeft(2, '0')}/'
        '${local.year} '
        '${local.hour.toString().padLeft(2, '0')}:'
        '${local.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Pesanan'),
        actions: [
          IconButton(
            onPressed: refreshOrders,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: ordersFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: glowPink,
              ),
            );
          }

          if (snapshot.hasError) {
            return const Center(
              child: Text('Gagal memuat riwayat pesanan.'),
            );
          }

          final orders = snapshot.data ?? [];

          if (orders.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.receipt_long,
                    size: 65,
                    color: glowPink,
                  ),
                  SizedBox(height: 12),
                  Text('Belum ada riwayat pesanan.'),
                  SizedBox(height: 5),
                  Text(
                    'Pesanan yang kamu checkout akan muncul di sini.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            color: glowPink,
            onRefresh: refreshOrders,
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: orders.length,
              itemBuilder: (context, index) {
                final order = orders[index];

                final products =
                (order['products'] as List? ?? [])
                    .map(
                      (item) =>
                  Map<String, dynamic>.from(item),
                )
                    .toList();

                return Card(
                  color: Colors.white,
                  margin: const EdgeInsets.only(bottom: 14),
                  child: Padding(
                    padding: const EdgeInsets.all(15),
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.receipt_long,
                              color: glowPink,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Pesanan #${order['id']}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 6),

                        Text(
                          'Tanggal: ${formatDate(order['date']?.toString())}',
                        ),
                        Text(
                          'Penerima: ${order['customerName'] ?? '-'}',
                        ),
                        Text(
                          'Alamat: ${order['address'] ?? '-'}',
                        ),

                        const Divider(height: 22),

                        ...products.map((product) {
                          final quantity =
                              product['quantity'] as int? ?? 1;

                          final price =
                              (product['priceValue'] as num?) ?? 0;

                          return Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: 4,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    '${product['name']} x$quantity',
                                  ),
                                ),
                                Text(
                                  formatRupiah(price * quantity),
                                ),
                              ],
                            ),
                          );
                        }),

                        const Divider(height: 22),

                        Row(
                          mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Total',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              formatRupiah(
                                (order['total'] as num?) ?? 0,
                              ),
                              style: const TextStyle(
                                color: glowDarkPink,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 8),

                        Text(
                          order['status']?.toString() ??
                              'Pesanan tersimpan',
                          style: const TextStyle(
                            color: Colors.green,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
