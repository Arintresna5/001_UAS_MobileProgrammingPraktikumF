
import 'package:flutter/material.dart';

import 'main.dart';
import 'notification_service.dart';

class NotificationPage extends StatelessWidget {
  const NotificationPage({super.key});

  IconData getNotificationIcon(String type) {
    switch (type) {
      case 'promo':
        return Icons.local_offer_outlined;
      case 'product':
        return Icons.auto_awesome_outlined;
      case 'order':
        return Icons.shopping_bag_outlined;
      default:
        return Icons.notifications_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifikasi'),
        actions: [
          TextButton(
            onPressed: () {
              NotificationService.markAllAsRead();
            },
            child: const Text(
              'Baca semua',
              style: TextStyle(color: glowDarkPink),
            ),
          ),
        ],
      ),
      body: ValueListenableBuilder<List<Map<String, dynamic>>>(
        valueListenable: NotificationService.notifications,
        builder: (context, items, child) {
          if (items.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.notifications_off_outlined,
                    size: 65,
                    color: glowPink,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Belum ada notifikasi',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: glowText,
                    ),
                  ),
                  Text(
                    'Informasi promo akan muncul di sini.',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              final isRead = item['read'] == true;

              return Card(
                elevation: 0,
                color: isRead ? Colors.white : glowSoftPink,
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                  side: BorderSide(
                    color: glowSoftPink,
                  ),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(12),
                  leading: CircleAvatar(
                    backgroundColor: Colors.white,
                    child: Icon(
                      getNotificationIcon(
                        item['type']?.toString() ?? 'info',
                      ),
                      color: glowDarkPink,
                    ),
                  ),
                  title: Text(
                    item['title']?.toString() ?? '',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: glowText,
                    ),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      item['message']?.toString() ?? '',
                      style: const TextStyle(
                        color: glowText,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  trailing: isRead
                      ? const Icon(
                    Icons.check_circle_outline,
                    color: Colors.grey,
                  )
                      : const Icon(
                    Icons.circle,
                    color: glowDarkPink,
                    size: 10,
                  ),
                  onTap: () {
                    NotificationService.markAsRead(index);
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
