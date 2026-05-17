import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum NotificationType { trip, promo, system, payment }

class AppNotification {
  final String id;
  final NotificationType type;
  final String title;
  final String body;
  final bool isRead;
  final DateTime createdAt;

  const AppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    this.isRead = false,
    required this.createdAt,
  });

  AppNotification markRead() => AppNotification(
        id: id, type: type, title: title,
        body: body, isRead: true, createdAt: createdAt,
      );

  IconData get icon {
    switch (type) {
      case NotificationType.trip:    return Icons.directions_car_rounded;
      case NotificationType.promo:   return Icons.local_offer_rounded;
      case NotificationType.system:  return Icons.info_outline_rounded;
      case NotificationType.payment: return Icons.payments_outlined;
    }
  }
}

class NotificationsNotifier extends StateNotifier<List<AppNotification>> {
  NotificationsNotifier() : super(_mockNotifications());

  static List<AppNotification> _mockNotifications() {
    final now = DateTime.now();
    return [
      AppNotification(
        id: 'n1', type: NotificationType.trip,
        title: 'Driver is on the way',
        body: 'Khaled Ibrahim accepted your ride and will arrive in 5 min.',
        createdAt: now.subtract(const Duration(minutes: 5)),
      ),
      AppNotification(
        id: 'n2', type: NotificationType.payment,
        title: 'Payment received',
        body: 'Your trip payment of 75 EGP has been processed.',
        isRead: true,
        createdAt: now.subtract(const Duration(hours: 2)),
      ),
      AppNotification(
        id: 'n3', type: NotificationType.promo,
        title: '🎉 Weekend offer!',
        body: 'Get 20% off all carpool rides this weekend. Use code: POOL20',
        createdAt: now.subtract(const Duration(hours: 5)),
      ),
      AppNotification(
        id: 'n4', type: NotificationType.system,
        title: 'Profile verified',
        body: 'Your identity has been verified. You can now book rides.',
        isRead: true,
        createdAt: now.subtract(const Duration(days: 1)),
      ),
      AppNotification(
        id: 'n5', type: NotificationType.trip,
        title: 'Trip completed',
        body: 'Your trip to Downtown Cairo is complete. Rate your driver!',
        isRead: true,
        createdAt: now.subtract(const Duration(days: 1, hours: 3)),
      ),
    ];
  }

  void markRead(String id) {
    state = state.map((n) => n.id == id ? n.markRead() : n).toList();
  }

  void markAllRead() {
    state = state.map((n) => n.markRead()).toList();
  }

  void clear() => state = [];
}

final notificationsProvider =
    StateNotifierProvider<NotificationsNotifier, List<AppNotification>>(
  (ref) => NotificationsNotifier(),
);

final unreadCountProvider = Provider<int>(
  (ref) => ref.watch(notificationsProvider).where((n) => !n.isRead).length,
);
