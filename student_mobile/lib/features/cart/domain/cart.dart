import '../../../core/constants/app_constants.dart';
import '../../../core/error/app_exception.dart';
import '../../menu/domain/food_item.dart';
import 'cart_item.dart';

/// Immutable cart with one strict invariant: all items belong to one canteen.
/// Prices here are display snapshots only — checkout always revalidates server-side.
class Cart {
  const Cart({required this.canteenId, required this.items});

  static const Cart empty = Cart(canteenId: 0, items: <CartItem>[]);

  final int canteenId;
  final List<CartItem> items;

  bool get isEmpty => items.isEmpty;
  int get totalQuantity => items.fold<int>(0, (int sum, CartItem i) => sum + i.qty);
  int get totalPaise => items.fold<int>(0, (int sum, CartItem i) => sum + i.lineTotalPaise);

  Cart add(FoodItem food, {int qty = 1}) {
    if (qty < AppConstants.minQuantityPerItem || qty > AppConstants.maxQuantityPerItem) {
      throw const ValidationException('Quantity must be between 1 and 10.');
    }
    if (!food.canOrder) {
      throw const ValidationException('This item is not available right now.');
    }
    if (canteenId != 0 && food.canteenId != canteenId) {
      throw const CanteenConflictException();
    }

    final int targetCanteen = canteenId == 0 ? food.canteenId : canteenId;
    final List<CartItem> updated = List<CartItem>.from(items);
    final int index = updated.indexWhere((CartItem i) => i.foodId == food.id);
    if (index == -1) {
      updated.add(CartItem.fromFood(food, qty: qty));
    } else {
      final int nextQty = updated[index].qty + qty;
      if (nextQty > AppConstants.maxQuantityPerItem) {
        throw const ValidationException('Maximum 10 per item. Remove some first.');
      }
      updated[index] = updated[index].copyWith(qty: nextQty);
    }
    return Cart(canteenId: targetCanteen, items: updated);
  }

  Cart setQuantity(int foodId, int qty) {
    if (qty < 1) return remove(foodId);
    if (qty > AppConstants.maxQuantityPerItem) {
      throw const ValidationException('Maximum 10 per item.');
    }
    final List<CartItem> updated = items
        .map((CartItem i) => i.foodId == foodId ? i.copyWith(qty: qty) : i)
        .toList(growable: false);
    return Cart(canteenId: canteenId, items: updated);
  }

  Cart remove(int foodId) => Cart(
        canteenId: canteenId,
        items: items.where((CartItem i) => i.foodId != foodId).toList(growable: false),
      );

  Cart clear() => Cart(canteenId: canteenId, items: const <CartItem>[]);

  /// Switching canteen with a non-empty cart discards incompatible items.
  Cart forCanteen(int newCanteenId) =>
      newCanteenId == canteenId ? this : Cart(canteenId: newCanteenId, items: const <CartItem>[]);

  Map<String, dynamic> toJson() => <String, dynamic>{
        'canteenId': canteenId,
        'items': items.map((CartItem i) => i.toJson()).toList(growable: false),
      };

  factory Cart.fromJson(Map<String, dynamic> json) {
    final Object? raw = json['items'];
    final List<CartItem> parsed = raw is List<dynamic>
        ? raw
            .whereType<Map<String, dynamic>>()
            .map(CartItem.fromJson)
            .toList(growable: false)
        : <CartItem>[];
    return Cart(
      canteenId: (json['canteenId'] as num?)?.toInt() ?? 0,
      items: parsed,
    );
  }
}
