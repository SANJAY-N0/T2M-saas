import 'package:flutter_test/flutter_test.dart';
import 'package:student_mobile/features/favorites/domain/favorite_item.dart';

void main() {
  test('maps backend favorite row', () {
    final FavoriteItem favorite = FavoriteItem.fromJson(<String, dynamic>{
      'food_id': 2,
      'name': 'Masala Dosa',
      'price_paise': 4500,
      'category': 'Breakfast',
      'is_veg': true,
      'image_url': null,
      'is_available': true,
      'stock_qty': 80,
      'created_at': '2026-12-03T10:00:00.000Z',
    });

    expect(favorite.foodId, 2);
    expect(favorite.pricePaise, 4500);
    expect(favorite.isVeg, isTrue);
    final food = favorite.toFoodItem(1);
    expect(food.canteenId, 1);
    expect(food.pricePaise, 4500);
  });
}
