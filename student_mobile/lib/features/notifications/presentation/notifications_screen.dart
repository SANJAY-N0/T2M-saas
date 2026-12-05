import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/error/app_exception.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/router/route_paths.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/error_state.dart';
import '../../../shared/widgets/loading_state.dart';
import '../../../shared/widgets/offline_banner.dart';
import '../application/notification_controller.dart';
import '../domain/app_notification.dart';
import '../domain/notification_repository.dart';
import 'notification_tile.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<NotificationPage> page = ref.watch(notificationsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
            onPressed: () => ref.read(notificationsProvider.notifier).refresh(),
          ),
        ],
      ),
      body: Column(
        children: <Widget>[
          OfflineBanner(isOffline: ref.watch(connectivityStreamProvider).value ?? false),
          Expanded(
            child: page.when(
        loading: () => const Padding(
          padding: EdgeInsets.all(16),
          child: LoadingState(items: 5, withImage: false),
        ),
        error: (Object error, StackTrace stack) => ErrorState(
          title: 'Unable to load notifications',
          message: error is AppException ? error.message : 'Please try again.',
          onRetry: () => ref.read(notificationsProvider.notifier).refresh(),
        ),
        data: (NotificationPage data) {
          if (data.notifications.isEmpty) {
            return const EmptyState(
              icon: Icons.notifications_none,
              title: 'No notifications yet',
              message: 'Order updates will appear here.',
            );
          }
          return ListView.separated(
            itemCount: data.notifications.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (BuildContext context, int index) {
              final AppNotification item = data.notifications[index];
              return NotificationTile(
                notification: item,
                onMarkRead: item.isRead
                    ? null
                    : () => ref
                        .read(notificationsProvider.notifier)
                        .markRead(item.id),
                onTap: () {
                  if (!item.isRead) {
                    ref.read(notificationsProvider.notifier).markRead(item.id);
                  }
                  final int? orderId = item.relatedOrderId;
                  if (orderId != null && context.mounted) {
                    context.push(RoutePaths.orderTracking('$orderId'));
                  }
                },
              );
            },
          );
        },
      ),
          ),
        ],
      ),
    );
  }
}
