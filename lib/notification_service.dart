
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NotificationService {
  static const String _storageKey = 'glowcare_notifications';

  static final ValueNotifier<List<Map<String, dynamic>>> notifications =
  ValueNotifier([]);

  static Future<void> loadNotifications() async {
    final prefs = await SharedPreferences.getInstance();

    final saved = prefs.getStringList(_storageKey) ?? [];

    final loaded = saved.map((item) {
      return {
        'title': item.split('|')[0],
        'message': item.split('|')[1],
        'type': item.split('|')[2],
        'date': item.split('|')[3],
        'read': item.split('|')[4] == 'true',
      };
    }).toList();

    notifications.value = loaded;
  }

  static Future<void> addNotification({
    required String title,
    required String message,
    String type = 'info',
  }) async {
    final notification = {
      'title': title,
      'message': message,
      'type': type,
      'date': DateTime.now().toIso8601String(),
      'read': false,
    };

    final updated = [
      notification,
      ...notifications.value,
    ];

    notifications.value = updated;

    await _save();
  }

  static Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();

    final saved = notifications.value.map((item) {
      return [
        item['title'],
        item['message'],
        item['type'],
        item['date'],
        item['read'],
      ].join('|');
    }).toList();

    await prefs.setStringList(_storageKey, saved);
  }

  static int get unreadCount {
    return notifications.value
        .where((item) => item['read'] == false)
        .length;
  }

  static Future<void> markAsRead(int index) async {
    final updated = List<Map<String, dynamic>>.from(
      notifications.value,
    );

    updated[index] = {
      ...updated[index],
      'read': true,
    };

    notifications.value = updated;

    await _save();
  }

  static Future<void> markAllAsRead() async {
    notifications.value = notifications.value.map((item) {
      return {
        ...item,
        'read': true,
      };
    }).toList();

    await _save();
  }

  static Future<void> clearNotifications() async {
    notifications.value = [];

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
  }
}
