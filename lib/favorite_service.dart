
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FavoriteService {
  static const String _storageKey = 'glowcare_wardah_favorites';

  static final ValueNotifier<Map<String, Map<String, dynamic>>>
  favorites = ValueNotifier({});

  static Future<void> loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);

    if (raw == null) return;

    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;

      favorites.value = decoded.map(
            (key, value) => MapEntry(
          key,
          Map<String, dynamic>.from(value as Map),
        ),
      );
    } catch (_) {
      favorites.value = {};
    }
  }

  static Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      _storageKey,
      jsonEncode(favorites.value),
    );
  }

  static bool isFavorite(Map<String, dynamic> product) {
    return favorites.value.containsKey(product['id'].toString());
  }

  static Future<void> toggleFavorite(
      Map<String, dynamic> product,
      ) async {
    final updated =
    Map<String, Map<String, dynamic>>.from(favorites.value);

    final key = product['id'].toString();

    if (updated.containsKey(key)) {
      updated.remove(key);
    } else {
      updated[key] = Map<String, dynamic>.from(product);
    }

    favorites.value = updated;
    await _save();
  }
}
