import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/app_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/error_state.dart';
import '../../../shared/widgets/loading_state.dart';
import '../../../shared/models/order_status.dart';
import '../../../shared/widgets/order_status_timeline.dart';
import '../application/order_controller.dart';
import '../domain/order_status_snapshot.dart';

class OrderTrackingScreen extends ConsumerWidget {
  const OrderTrackingScreen({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final int? id = int.tryParse(orderId);
    if (id == null) {
      return const Scaffold(body: Center(child: Text('Invalid order.')));
    }

    final AsyncValue<OrderStatusSnapshot> tracking =
        ref.watch(orderTrackingProvider(id));

    return Scaffold(
      appBar: AppBar(title: const Text('Track order')),
      body: tracking.when(
        loading: () => const Padding(
          padding: EdgeInsets.all(AppSpacing.l),
          child: LoadingState(items: 3, withImage: false),
        ),
        error: (Object error, StackTrace stack) => ErrorState(
          title: 'Unable to track order',
          message: error is AppException ? error.message : 'Please try again.',
          onRetry: () => ref.invalidate(orderTrackingProvider(id)),
        ),
        data: (OrderStatusSnapshot snapshot) {
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.l),
            children: <Widget>[
              Card(
                color: AppColors.primary.withValues(alpha: 0.08),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.l),
                  child: Column(
                    children: <Widget>[
                      Text('PICKUP TOKEN', style: Theme.of(context).textTheme.labelSmall),
                      const SizedBox(height: AppSpacing.s),
                      Semantics(
                        label: 'Pickup token ${snapshot.tokenNo.toString().padLeft(3, '0')}',
                        child: Text(
                          snapshot.tokenNo.toString().padLeft(3, '0'),
                          style: Theme.of(context).textTheme.displaySmall?.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 6,
                              ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s),
                      Text(
                        snapshot.status.label,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        snapshot.isPaid ? 'Payment confirmed' : 'Payment pending',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.l),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.l),
                  child: OrderStatusTimeline(status: snapshot.status),
                ),
              ),
              const SizedBox(height: AppSpacing.l),
              Text(
                'Status updates arrive live from the canteen. '
                'If the connection drops, the app checks the server periodically.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: AppSpacing.xl),
            ],
          );
        },
      ),
    );
  }
}
