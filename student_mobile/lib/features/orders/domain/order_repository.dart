import '../../cart/domain/cart_item.dart';
import 'order.dart';

abstract interface class OrderRepository {
  /// Prices are re-read by the backend; only ids and quantities are sent.
  Future<Order> createOrder({required List<CartItem> items});

  Future<List<Order>> myOrders();
}
