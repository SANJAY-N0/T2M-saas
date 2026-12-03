import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../domain/cart_item.dart';
import '../domain/cart_repository.dart';

class ApiCartRepository implements CartRepository {
  const ApiCartRepository(this._api);

  final ApiClient _api;

  @override
  Future<CartValidation> validate(List<CartItem> items) async {
    final Map<String, dynamic> json = await _api.postJson(
      ApiEndpoints.cartValidate,
      body: <String, dynamic>{
        'items': items
            .map((CartItem i) => <String, dynamic>{
                  'menuItemId': i.foodId,
                  'qty': i.qty,
                })
            .toList(growable: false),
      },
    );
    return CartValidation.fromJson(json);
  }
}
