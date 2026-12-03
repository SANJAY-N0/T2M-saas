import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_providers.dart';
import '../data/api_order_repository.dart';
import '../domain/order.dart';
import '../domain/order_repository.dart';

final orderRepositoryProvider = Provider<OrderRepository>((Ref ref) {
  return ApiOrderRepository(ref.read(apiClientProvider));
});

final ordersProvider = FutureProvider<List<Order>>((Ref ref) async {
  return ref.read(orderRepositoryProvider).myOrders();
});

final orderProvider = FutureProvider.family<Order, int>((Ref ref, int id) async {
  final List<Order> orders = await ref.read(orderRepositoryProvider).myOrders();
  for (final Order order in orders) {
    if (order.id == id) return order;
  }
  // The create response is not in history until a refetch, but history is
  // refreshed right after placement, so this is a rare fallback.
  throw StateError('Order not found');
});
