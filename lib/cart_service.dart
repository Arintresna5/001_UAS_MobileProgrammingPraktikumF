
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CartService {
  static const String _cartKey = 'glowcare_wardah_cart';

  static final ValueNotifier<Map<String, Map<String, dynamic>>> cart =
  ValueNotifier({});

  static Future<void> loadCart() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_cartKey);

    if (data == null) {
      cart.value = {};
      return;
    }

    final decoded = jsonDecode(data) as Map<String, dynamic>;

    cart.value = decoded.map(
          (key, value) => MapEntry(
        key,
        Map<String, dynamic>.from(value),
      ),
    );
  }

  static Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_cartKey, jsonEncode(cart.value));
  }

  static Future<void> addToCart(Map<String, dynamic> product) async {
    final key = product['id'].toString();
    final updated = Map<String, Map<String, dynamic>>.from(cart.value);

    if (updated.containsKey(key)) {
      updated[key]!['quantity'] =
          (updated[key]!['quantity'] as int? ?? 1) + 1;
    } else {
      updated[key] = {
        ...product,
        'quantity': 1,
      };
    }

    cart.value = updated;
    await _save();
  }

  static Future<void> decreaseQuantity(String key) async {
    final updated = Map<String, Map<String, dynamic>>.from(cart.value);

    if (!updated.containsKey(key)) return;

    final quantity = updated[key]!['quantity'] as int? ?? 1;

    if (quantity > 1) {
      updated[key]!['quantity'] = quantity - 1;
    } else {
      updated.remove(key);
    }

    cart.value = updated;
    await _save();
  }

  static Future<void> removeFromCart(String key) async {
    final updated = Map<String, Map<String, dynamic>>.from(cart.value);
    updated.remove(key);
    cart.value = updated;
    await _save();
  }

  static Future<void> clearCart() async {
    cart.value = {};
    await _save();
  }

  static int get totalItems {
    return cart.value.values.fold(
      0,
          (sum, item) => sum + ((item['quantity'] as int?) ?? 1),
    );
  }

  static num get totalPrice {
    return cart.value.values.fold(
      0,
          (sum, item) =>
      sum +
          ((item['priceValue'] as num?) ?? 0) *
              ((item['quantity'] as int?) ?? 1),
    );
  }
}
