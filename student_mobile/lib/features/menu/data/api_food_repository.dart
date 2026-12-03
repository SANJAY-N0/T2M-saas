import '../../../core/error/app_exception.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../domain/food_item.dart';
import '../domain/food_repository.dart';

class ApiFoodRepository implements FoodRepository {
  const ApiFoodRepository(this._api);

  final ApiClient _api;

  @override
  Future<List<FoodItem>> menu(int canteenId) async {
    final Map<String, dynamic> json =
        await _api.getJson(ApiEndpoints.menu(canteenId));
    return _items(json['items']);
  }

  @override
  Future<FoodItem> detail(int foodId) async {
    final Map<String, dynamic> json = await _api.getJson(ApiEndpoints.food(foodId));
    final Object? item = json['item'];
    if (item is! Map<String, dynamic>) {
      throw const NotFoundException('Food item not found.');
    }
    return FoodItem.fromJson(item);
  }

  @override
  Future<List<FoodItem>> search({
    required int canteenId,
    String? category,
    String? query,
  }) async {
    final Map<String, dynamic> json = await _api.getJson(
      ApiEndpoints.foods(
        canteenId: canteenId,
        category: category,
        query: query,
      ),
    );
    return _items(json['items']);
  }

  @override
  Future<List<CategoryInfo>> categories(int canteenId) async {
    final Map<String, dynamic> json = await _api.getJson(
      '${ApiEndpoints.categories}?canteenId=$canteenId',
    );
    final Object? rows = json['categories'];
    if (rows is! List<dynamic>) return <CategoryInfo>[];
    return rows
        .whereType<Map<String, dynamic>>()
        .map(CategoryInfo.fromJson)
        .toList(growable: false);
  }

  List<FoodItem> _items(Object? raw) {
    if (raw is! List<dynamic>) return <FoodItem>[];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(FoodItem.fromJson)
        .toList(growable: false);
  }
}
