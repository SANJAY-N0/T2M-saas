import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/error/app_exception.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/router/route_paths.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/error_state.dart';
import '../../../shared/widgets/loading_state.dart';
import '../../../shared/widgets/offline_banner.dart';
import '../../../shared/models/order_status.dart';
import '../../../shared/widgets/order_card.dart';
import '../application/order_controller.dart';
import '../domain/order.dart';

class OrdersScreen extends ConsumerStatefulWidget {
  const OrdersScreen({super.key});

  @override
  ConsumerState<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends ConsumerState<OrdersScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final AsyncValue<List<Order>> orders = ref.watch(ordersProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Orders'),
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
            onPressed: () => ref.invalidate(ordersProvider),
          ),
        ],
      ),
      body: Column(
        children: <Widget>[
          OfflineBanner(isOffline: ref.watch(connectivityStreamProvider).value ?? false),
          SizedBox(
            child: Row(
              children: <Widget>[
                Expanded(
                  child: TextButton(
                    onPressed: () => setState(() => _tab = 0),
                    child: Text(
                      'Active',
                      style: TextStyle(
                        fontWeight: _tab == 0 ? FontWeight.w700 : null,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: TextButton(
                    onPressed: () => setState(() => _tab = 1),
                    child: Text(
                      'History',
                      style: TextStyle(
                        fontWeight: _tab == 1 ? FontWeight.w700 : null,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: orders.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(AppSpacing.l),
                child: LoadingState(items: 5, withImage: false),
              ),
              error: (Object error, StackTrace stack) => ErrorState(
                title: 'Unable to load orders',
                message: error is AppException ? error.message : 'Please try again.',
                onRetry: () => ref.invalidate(ordersProvider),
              ),
              data: (List<Order> list) {
                final List<Order> visible = _tab == 0
                    ? list.where((Order o) => !o.status.isTerminal).toList(growable: false)
                    : list;
                if (visible.isEmpty) {
                  return EmptyState(
                    icon: _tab == 0 ? Icons.local_shipping_outlined : Icons.history,
                    title: _tab == 0 ? 'No active orders' : 'No previous orders',
                    message: _tab == 0
                        ? 'Your live orders will appear here.'
                        : 'Orders you place will appear here.',
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.all(AppSpacing.l),
                  itemCount: visible.length,
                  separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.s),
                  itemBuilder: (BuildContext context, int index) {
                    final Order order = visible[index];
                    return OrderCard(
                      order: order,
                      onTap: () => context.push(RoutePaths.orderTracking('${order.id}')),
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
