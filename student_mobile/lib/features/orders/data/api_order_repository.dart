import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../cart/domain/cart_item.dart';
import '../domain/order.dart';
import '../domain/order_repository.dart';
import '../domain/order_status_snapshot.dart';

class ApiOrderRepository implements OrderRepository {
  const ApiOrderRepository(this._api);

  final ApiClient _api;

  @override
  Future<Order> createOrder({required List<CartItem> items}) async {
    final Map<String, dynamic> json = await _api.postJson(
      ApiEndpoints.orders,
      body: <String, dynamic>{
        'items': items
            .map((CartItem i) => <String, dynamic>{
                  'menuItemId': i.foodId,
                  'qty': i.qty,
                })
            .toList(growable: false),
      },
    );
    final Object? order = json['order'];
    if (order is! Map<String, dynamic>) {
      throw const FormatException('Malformed order response');
    }
    return Order.fromJson(order);
  }

  @override
  Future<List<Order>> myOrders() async {
    final Map<String, dynamic> json = await _api.getJson(ApiEndpoints.orders);
    final Object? orders = json['orders'];
    if (orders is! List<dynamic>) return <Order>[];
    return orders
        .whereType<Map<String, dynamic>>()
        .map(Order.fromJson)
        .toList(growable: false);
  }

  @override
  Future<OrderStatusSnapshot> status(int id) async {
    final Map<String, dynamic> json =
        await _api.getJson(ApiEndpoints.orderStatus(id));
    return OrderStatusSnapshot.fromJson(json);
  }
}
