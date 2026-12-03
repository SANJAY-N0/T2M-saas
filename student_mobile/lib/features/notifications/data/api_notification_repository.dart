import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../domain/app_notification.dart';
import '../domain/notification_repository.dart';

class ApiNotificationRepository implements NotificationRepository {
  const ApiNotificationRepository(this._api);

  final ApiClient _api;

  @override
  Future<NotificationPage> getNotifications() async {
    final Map<String, dynamic> json =
        await _api.getJson(ApiEndpoints.notifications);
    final Object? rows = json['notifications'];
    return NotificationPage(
      notifications: rows is List<dynamic>
          ? rows
              .whereType<Map<String, dynamic>>()
              .map(AppNotification.fromJson)
              .toList(growable: false)
          : <AppNotification>[],
      unreadCount: (json['unreadCount'] as num?)?.toInt() ?? 0,
    );
  }

  @override
  Future<void> markRead(int id) async {
    await _api.patchJson(ApiEndpoints.markNotificationRead(id));
  }
}
