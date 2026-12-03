import '../../cart/domain/cart_item.dart';
import 'order.dart';
import 'order_status_snapshot.dart';

abstract interface class OrderRepository {
  /// Prices are re-read by the backend; only ids and quantities are sent.
  Future<Order> createOrder({required List<CartItem> items});

  Future<List<Order>> myOrders();

  /// Lightweight status poll used when a socket is unavailable.
  Future<OrderStatusSnapshot> status(int id);
}
