import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/error/app_exception.dart';
import '../../core/router/route_paths.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/date_formatter.dart';
import '../../features/orders/application/reorder_controller.dart';
import '../../features/orders/domain/order.dart';
import '../models/order_status.dart';
import 'app_snackbar.dart';
import 'price_text.dart';

class OrderCard extends ConsumerWidget {
  const OrderCard({super.key, required this.order, this.onTap});

  final Order order;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Color statusColor = order.status.isException
        ? AppColors.error
        : order.status == OrderStatus.ready
            ? AppColors.success
            : Theme.of(context).colorScheme.primary;

    return Semantics(
      button: true,
      label: 'Order ${order.orderIdDisplay}, ${order.status.label}, '
          'token ${order.tokenDisplay}',
      child: Card(
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.l),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text(order.orderIdDisplay, style: Theme.of(context).textTheme.titleSmall),
                    Row(
                      children: <Widget>[
                        PriceText(order.totalPaise),
                        PopupMenuButton<String>(
                          tooltip: 'Order actions',
                          onSelected: (String value) => _handleAction(
                            context,
                            ref,
                            value,
                          ),
                          itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                            const PopupMenuItem<String>(
                              value: 'track',
                              child: Text('Track order'),
                            ),
                            const PopupMenuItem<String>(
                              value: 'reorder',
                              child: Text('Reorder'),
                            ),
                            if (order.status == OrderStatus.completed) ...<PopupMenuEntry<String>>[
                              const PopupMenuItem<String>(
                                value: 'rate',
                                child: Text('Rate order'),
                              ),
                              const PopupMenuItem<String>(
                                value: 'receipt',
                                child: Text('View receipt'),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.s),
                Text(DateFormatter.dateTime(order.placedAt), style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: AppSpacing.m),
                Row(
                  children: <Widget>[
                    Icon(Icons.confirmation_number_outlined, size: 16, color: statusColor),
                    const SizedBox(width: AppSpacing.xs),
                    Text('Token ${order.tokenDisplay}', style: Theme.of(context).textTheme.bodyMedium),
                    const SizedBox(width: AppSpacing.m),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.s,
                        vertical: AppSpacing.xs,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        order.status.label,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(color: statusColor),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _handleAction(BuildContext context, WidgetRef ref, String action) async {
    switch (action) {
      case 'track':
        context.push(RoutePaths.orderTracking('${order.id}'));
      case 'rate':
        context.push(RoutePaths.orderRating('${order.id}'));
      case 'receipt':
        context.push(RoutePaths.orderReceipt('${order.id}'));
      case 'reorder':
        final ReorderResult? result = await ref
            .read(reorderControllerProvider.notifier)
            .reorder(order);
        if (!context.mounted) return;
        final AsyncValue<ReorderResult?> state = ref.read(reorderControllerProvider);
        if (state.hasError) {
          final Object error = state.error!;
          AppSnackbar.show(
            context,
            error is AppException ? error.message : 'Reorder failed. Please try again.',
            isError: true,
          );
          return;
        }
        if (result == null) return;
        final StringBuffer message = StringBuffer('${result.added} items added to cart.');
        if (result.priceChanges.isNotEmpty) {
          message.write(' Prices changed: ${result.priceChanges.join('; ')}');
        }
        if (result.skipped.isNotEmpty) {
          message.write(' Skipped: ${result.skipped.join('; ')}');
        }
        AppSnackbar.show(context, message.toString());
        context.go(RoutePaths.cart);
    }
  }
}
