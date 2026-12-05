import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/realtime_service.dart';
import '../../../core/providers/core_providers.dart';
import '../data/api_order_repository.dart';
import '../data/api_receipt_repository.dart';
import '../domain/order.dart';
import '../domain/receipt.dart';
import '../domain/receipt_repository.dart';
import '../domain/order_repository.dart';
import '../domain/order_status_snapshot.dart';

final orderRepositoryProvider = Provider<OrderRepository>((Ref ref) {
  return ApiOrderRepository(ref.read(apiClientProvider));
});

final ordersProvider = FutureProvider<List<Order>>((Ref ref) async {
  return ref.read(orderRepositoryProvider).myOrders();
});

final receiptRepositoryProvider = Provider<ReceiptRepository>((Ref ref) {
  return ApiReceiptRepository(ref.read(apiClientProvider));
});

final receiptProvider = FutureProvider.family<Receipt, int>((Ref ref, int id) {
  return ref.read(receiptRepositoryProvider).getReceipt(id);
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

/// Real-time tracking with a server-poll fallback.
/// No fake timers: polling calls GET /orders/:id/status only while the socket
/// is unavailable, and stops as soon as a real event arrives.
final orderTrackingProvider =
    StreamProvider.family<OrderStatusSnapshot, int>((Ref ref, int id) async* {
  final OrderRepository repository = ref.read(orderRepositoryProvider);
  final RealtimeService realtime = ref.read(realtimeServiceProvider);

  yield await repository.status(id);

  final StreamController<OrderStatusSnapshot> updates =
      StreamController<OrderStatusSnapshot>.broadcast();
  Timer? pollTimer;

  void publish(OrderStatusSnapshot snapshot) {
    if (!updates.isClosed) updates.add(snapshot);
  }

  void handleStatus(dynamic payload) {
    if (payload is! Map<String, dynamic>) return;
    final OrderStatusSnapshot snapshot = OrderStatusSnapshot.fromJson(payload);
    if (snapshot.orderId != id) return;
    pollTimer?.cancel();
    publish(snapshot);
    ref.invalidate(ordersProvider);
    ref.invalidate(orderProvider(id));
  }

  realtime.on('order:status', handleStatus);
  pollTimer = Timer.periodic(const Duration(seconds: 20), (Timer timer) async {
    if (realtime.isConnected) return;
    try {
      publish(await repository.status(id));
    } on Object catch (_) {
      // A failed poll is not an error state; the next poll will retry.
    }
  });

  ref.onDispose(() {
    pollTimer?.cancel();
    realtime.off('order:status', handleStatus);
    updates.close();
  });

  await for (final OrderStatusSnapshot snapshot in updates.stream) {
    yield snapshot;
  }
});
