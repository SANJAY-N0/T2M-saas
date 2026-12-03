import 'food_item.dart';

abstract interface class FoodRepository {
  /// Uses GET /api/menu/:canteenId — the existing backend route.
  Future<List<FoodItem>> menu(int canteenId);

  Future<FoodItem> detail(int foodId);

  Future<List<FoodItem>> search({
    required int canteenId,
    String? category,
    String? query,
  });

  Future<List<CategoryInfo>> categories(int canteenId);
}
