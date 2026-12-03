import 'app_notification.dart';

class NotificationPage {
  const NotificationPage({
    required this.notifications,
    required this.unreadCount,
  });

  final List<AppNotification> notifications;
  final int unreadCount;
}

abstract interface class NotificationRepository {
  Future<NotificationPage> getNotifications();

  Future<void> markRead(int id);
}
