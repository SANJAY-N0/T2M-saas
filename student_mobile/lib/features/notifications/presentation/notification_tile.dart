import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/date_formatter.dart';
import '../domain/app_notification.dart';

class NotificationTile extends StatelessWidget {
  const NotificationTile({
    super.key,
    required this.notification,
    this.onTap,
    this.onMarkRead,
  });

  final AppNotification notification;
  final VoidCallback? onTap;
  final VoidCallback? onMarkRead;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '${notification.title}. ${notification.body}. '
          '${notification.isRead ? "read" : "unread"}',
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: notification.isRead
              ? Theme.of(context).colorScheme.surfaceContainerHighest
              : AppColors.primary.withValues(alpha: 0.12),
          child: Icon(_icon(notification.type), size: 18),
        ),
        title: Row(
          children: <Widget>[
            Expanded(
              child: Text(
                notification.title,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: notification.isRead ? null : FontWeight.w700,
                    ),
              ),
            ),
            if (!notification.isRead)
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primary,
                ),
              ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const SizedBox(height: AppSpacing.xs),
            Text(notification.body, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: AppSpacing.xs),
            Text(
              '${notification.type.label} · ${DateFormatter.relative(notification.createdAt)}',
              style: Theme.of(context).textTheme.labelSmall,
            ),
          ],
        ),
        trailing: notification.isRead
            ? null
            : IconButton(
                icon: const Icon(Icons.mark_as_unread_outlined, size: 18),
                tooltip: 'Mark as read',
                onPressed: onMarkRead,
              ),
        isThreeLine: true,
      ),
    );
  }

  IconData _icon(NotificationType type) => switch (type) {
        NotificationType.orderAccepted => Icons.check_circle_outline,
        NotificationType.preparing => Icons.restaurant,
        NotificationType.ready => Icons.notification_important_outlined,
        NotificationType.completed => Icons.done_all,
        NotificationType.payment => Icons.payment_outlined,
        NotificationType.system => Icons.info_outline,
      };
}
