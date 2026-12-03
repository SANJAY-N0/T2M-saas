import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_providers.dart';
import '../data/api_notification_repository.dart';
import '../domain/app_notification.dart';
import '../domain/notification_repository.dart';

final notificationRepositoryProvider = Provider<NotificationRepository>((Ref ref) {
  return ApiNotificationRepository(ref.read(apiClientProvider));
});

final notificationsProvider = AsyncNotifierProvider<NotificationController, NotificationPage>(
  NotificationController.new,
);

final unreadCountProvider = Provider<int>((Ref ref) {
  return ref.watch(notificationsProvider).value?.unreadCount ?? 0;
});

class NotificationController extends AsyncNotifier<NotificationPage> {
  @override
  Future<NotificationPage> build() =>
      ref.read(notificationRepositoryProvider).getNotifications();

  Future<void> refresh() async => ref.invalidateSelf();

  Future<void> markRead(int id) async {
    final NotificationPage current = state.value ?? const NotificationPage(
          notifications: <AppNotification>[],
          unreadCount: 0,
        );
    final List<AppNotification> updated = current.notifications
        .map((AppNotification n) => n.id == id
            ? AppNotification(
                id: n.id,
                type: n.type,
                title: n.title,
                body: n.body,
                isRead: true,
                relatedOrderId: n.relatedOrderId,
                createdAt: n.createdAt,
              )
            : n)
        .toList(growable: false);
    state = AsyncData<NotificationPage>(
      NotificationPage(
        notifications: updated,
        unreadCount: updated.where((AppNotification n) => !n.isRead).length,
      ),
    );
    try {
      await ref.read(notificationRepositoryProvider).markRead(id);
    } on Object catch (_) {
      // Roll back optimistic read on failure.
      ref.invalidateSelf();
    }
  }

  void handleRealtimeNotification(Map<String, dynamic> payload) {
    final NotificationPage? current = state.value;
    if (current == null) return;
    try {
      final AppNotification notification = AppNotification.fromJson(payload);
      if (current.notifications.any((AppNotification n) => n.id == notification.id)) return;
      state = AsyncData<NotificationPage>(
        NotificationPage(
          notifications: <AppNotification>[notification, ...current.notifications],
          unreadCount: current.unreadCount + (notification.isRead ? 0 : 1),
        ),
      );
    } on Object catch (_) {
      // Ignore malformed realtime payloads; a refresh will reconcile.
    }
  }
}
