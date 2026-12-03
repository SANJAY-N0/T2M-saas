import 'package:flutter_test/flutter_test.dart';
import 'package:student_mobile/core/error/app_exception.dart';
import 'package:student_mobile/features/cart/domain/cart.dart';
import 'package:student_mobile/features/menu/domain/food_item.dart';

FoodItem food({required int id, required int canteenId, int price = 6000}) => FoodItem(
      id: id,
      canteenId: canteenId,
      name: 'Item $id',
      description: '',
      pricePaise: price,
      category: 'Lunch',
      isVeg: true,
      isAvailable: true,
      stockQty: 50,
    );

void main() {
  test('add, quantity and totals use integer paise', () {
    Cart cart = Cart.empty.add(food(id: 1, canteenId: 1));
    cart = cart.add(food(id: 1, canteenId: 1), qty: 2);
    cart = cart.add(food(id: 2, canteenId: 1, price: 1500));

    expect(cart.totalQuantity, 4);
    expect(cart.totalPaise, 19500);
    expect(cart.items.length, 2);
  });

  test('items from another canteen are rejected', () {
    final Cart cart = Cart.empty.add(food(id: 1, canteenId: 1));
    expect(
      () => cart.add(food(id: 2, canteenId: 2)),
      throwsA(isA<CanteenConflictException>()),
    );
  });

  test('unavailable food cannot be added', () {
    final FoodItem outOfStock = FoodItem(
      id: 9,
      canteenId: 1,
      name: 'Out',
      description: '',
      pricePaise: 100,
      category: 'Lunch',
      isVeg: true,
      isAvailable: true,
      stockQty: 0,
    );
    expect(outOfStock.canOrder, isFalse);
    expect(() => Cart.empty.add(outOfStock), throwsA(isA<ValidationException>()));
  });

  test('decreasing to zero removes the item', () {
    final Cart cart = Cart.empty.add(food(id: 1, canteenId: 1));
    expect(cart.setQuantity(1, 0).isEmpty, isTrue);
  });

  test('switching canteen discards incompatible items', () {
    final Cart cart = Cart.empty.add(food(id: 1, canteenId: 1));
    expect(cart.forCanteen(2).isEmpty, isTrue);
    expect(cart.forCanteen(1).items.length, 1);
  });

  test('cart survives JSON round-trip', () {
    final Cart cart = Cart.empty.add(food(id: 1, canteenId: 1));
    final Cart restored = Cart.fromJson(cart.toJson());
    expect(restored.canteenId, 1);
    expect(restored.totalPaise, 6000);
  });
}
