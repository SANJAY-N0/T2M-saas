enum NotificationType {
  orderAccepted,
  preparing,
  ready,
  completed,
  payment,
  system,
}

NotificationType parseNotificationType(String value) => switch (value) {
      'order_accepted' => NotificationType.orderAccepted,
      'preparing' => NotificationType.preparing,
      'ready' => NotificationType.ready,
      'completed' => NotificationType.completed,
      'payment' => NotificationType.payment,
      _ => NotificationType.system,
    };

extension NotificationTypeX on NotificationType {
  String get label => switch (this) {
        NotificationType.orderAccepted => 'Order update',
        NotificationType.preparing => 'Preparation',
        NotificationType.ready => 'Pickup',
        NotificationType.completed => 'Completed',
        NotificationType.payment => 'Payment',
        NotificationType.system => 'System',
      };
}

class AppNotification {
  const AppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.isRead,
    required this.createdAt,
    this.relatedOrderId,
  });

  final int id;
  final NotificationType type;
  final String title;
  final String body;
  final bool isRead;
  final int? relatedOrderId;
  final DateTime createdAt;

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    final Object? created = json['created_at'];
    return AppNotification(
      id: (json['id'] as num).toInt(),
      type: parseNotificationType((json['type'] as String?) ?? ''),
      title: (json['title'] as String?) ?? '',
      body: (json['body'] as String?) ?? '',
      isRead: json['is_read'] as bool? ?? false,
      relatedOrderId: (json['related_order_id'] as num?)?.toInt(),
      createdAt: created is String
          ? (DateTime.tryParse(created) ?? DateTime.now())
          : DateTime.now(),
    );
  }
}
