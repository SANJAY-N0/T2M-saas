import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_providers.dart';
import '../../../core/storage/app_preferences.dart';
import '../../menu/domain/food_item.dart';
import '../data/api_cart_repository.dart';
import '../data/preferences_cart_storage.dart';
import '../domain/cart.dart';
import '../domain/cart_repository.dart';
import '../domain/cart_storage.dart';

final cartStorageProvider = FutureProvider<CartStorage>((Ref ref) async {
  final PreferencesStorage prefs = await ref.read(preferencesProvider.future);
  return PreferencesCartStorage(prefs);
});

final cartRepositoryProvider = Provider<CartRepository>((Ref ref) {
  return ApiCartRepository(ref.read(apiClientProvider));
});

final cartProvider = AsyncNotifierProvider<CartController, Cart>(CartController.new);

class CartController extends AsyncNotifier<Cart> {
  @override
  Future<Cart> build() async {
    final CartStorage storage = await ref.read(cartStorageProvider.future);
    return storage.read();
  }

  Future<void> add(FoodItem food, {int qty = 1}) => _update((Cart cart) => cart.add(food, qty: qty));

  Future<void> setQuantity(int foodId, int qty) =>
      _update((Cart cart) => cart.setQuantity(foodId, qty));

  Future<void> remove(int foodId) => _update((Cart cart) => cart.remove(foodId));

  Future<void> clear() => _update((Cart cart) => cart.clear());

  /// Called when the student changes canteen. Incompatible items are discarded.
  Future<void> syncCanteen(int canteenId) =>
      _update((Cart cart) => cart.forCanteen(canteenId));

  Future<void> _update(Cart Function(Cart cart) change) async {
    final Cart current = state.value ?? Cart.empty;
    final Cart next = change(current);
    final CartStorage storage = await ref.read(cartStorageProvider.future);
    await storage.write(next);
    state = AsyncData<Cart>(next);
  }
}
