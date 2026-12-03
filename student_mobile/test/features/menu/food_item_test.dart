import 'package:flutter_test/flutter_test.dart';
import 'package:student_mobile/features/menu/domain/food_item.dart';
import 'package:student_mobile/shared/models/availability.dart';

FoodItem foodFrom(Map<String, dynamic> overrides) {
  return FoodItem.fromJson(<String, dynamic>{
    'id': 2,
    'canteen_id': 1,
    'name': 'Masala Dosa',
    'description': 'Crispy crepe',
    'price_paise': 4500,
    'category': 'Breakfast',
    'is_veg': true,
    'is_available': true,
    'stock_qty': 80,
    ...overrides,
  });
}

void main() {
  test('maps backend menu item', () {
    final FoodItem food = foodFrom(<String, dynamic>{});
    expect(food.pricePaise, 4500);
    expect(food.category, 'Breakfast');
    expect(food.availability, Availability.available);
    expect(food.canOrder, isTrue);
  });

  test('out of stock items cannot be ordered', () {
    final FoodItem food = foodFrom(<String, dynamic>{
      'stock_qty': 0,
    });
    expect(food.availability, Availability.outOfStock);
    expect(food.canOrder, isFalse);
  });

  test('unavailable flag wins even when stock is positive', () {
    final FoodItem food = foodFrom(<String, dynamic>{
      'is_available': false,
    });
    expect(food.availability, Availability.unavailable);
    expect(food.canOrder, isFalse);
  });

  test('rating values are optional until the backend has ratings', () {
    final FoodItem food = foodFrom(<String, dynamic>{});
    expect(food.ratingAvg, isNull);
    expect(food.ratingCount, 0);
  });
}
