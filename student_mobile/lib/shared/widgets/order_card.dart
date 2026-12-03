import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/date_formatter.dart';
import '../../features/orders/domain/order.dart';
import '../models/order_status.dart';
import 'price_text.dart';

class OrderCard extends StatelessWidget {
  const OrderCard({super.key, required this.order, this.onTap});

  final Order order;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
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
                    PriceText(order.totalPaise),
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
}
