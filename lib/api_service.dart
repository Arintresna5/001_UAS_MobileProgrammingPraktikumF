
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

class ApiService {
  // Kosongkan jika menggunakan JSON lokal.
  // Jika nanti menggunakan API online, isi dengan URL API.
  static const String remoteJsonUrl = '';

  static const String localJsonAsset =
      'assets/data/wardah_products.json';

  // Daftar promo simulasi GlowCare.
  static const Map<String, int> promotions = {
    'wardah_001': 15,
    'wardah_002': 10,
    'wardah_007': 20,
    'wardah_008': 15,
    'wardah_009': 10,
  };

  static Future<List<Map<String, dynamic>>> fetchProducts() async {
    try {
      late String body;

      if (remoteJsonUrl.trim().isNotEmpty) {
        final response = await http
            .get(Uri.parse(remoteJsonUrl))
            .timeout(const Duration(seconds: 20));

        if (response.statusCode != 200) {
          throw Exception(
            'Gagal mengambil data produk. '
                'HTTP ${response.statusCode}',
          );
        }

        body = response.body;
      } else {
        body = await rootBundle.loadString(localJsonAsset);
      }

      final decoded = jsonDecode(body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception('Format JSON produk tidak valid.');
      }

      final rawProducts = decoded['products'];

      if (rawProducts is! List) {
        throw Exception('Data products tidak ditemukan di JSON.');
      }

      return rawProducts.map<Map<String, dynamic>>((item) {
        final product = Map<String, dynamic>.from(item as Map);

        final id = product['id'].toString();

        final originalPrice =
            (product['priceValue'] as num?)?.toDouble() ??
                (product['price'] as num?)?.toDouble() ??
                0;

        final discountPercent = promotions[id] ?? 0;

        final discountedPrice = discountPercent > 0
            ? originalPrice * (100 - discountPercent) / 100
            : originalPrice;

        product['originalPrice'] = originalPrice.round();
        product['discountPercent'] = discountPercent;
        product['priceValue'] = discountedPrice.round();
        product['price'] = discountedPrice.round();

        return product;
      }).toList();
    } catch (e) {
      throw Exception('Gagal memuat produk GlowCare: $e');
    }
  }
}
