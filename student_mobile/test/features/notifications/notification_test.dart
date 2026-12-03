import 'package:flutter_test/flutter_test.dart';
import 'package:student_mobile/features/notifications/domain/app_notification.dart';

void main() {
  test('maps a backend notification and its type', () {
    final AppNotification notification = AppNotification.fromJson(<String, dynamic>{
      'id': 5,
      'type': 'ready',
      'title': 'Ready for pickup',
      'body': 'Your order A27 is ready for pickup.',
      'is_read': false,
      'related_order_id': 12,
      'created_at': '2026-11-29T10:00:00.000Z',
    });

    expect(notification.type, NotificationType.ready);
    expect(notification.type.label, 'Pickup');
    expect(notification.isRead, isFalse);
    expect(notification.relatedOrderId, 12);
  });

  test('unknown types fall back to system', () {
    final AppNotification notification = AppNotification.fromJson(<String, dynamic>{
      'id': 1,
      'type': 'future_type',
      'title': 'Hello',
      'body': 'World',
      'is_read': true,
    });
    expect(notification.type, NotificationType.system);
    expect(notification.isRead, isTrue);
  });
}
