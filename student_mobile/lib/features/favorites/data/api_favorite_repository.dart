import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../domain/favorite_item.dart';
import '../domain/favorite_repository.dart';

class ApiFavoriteRepository implements FavoriteRepository {
  const ApiFavoriteRepository(this._api);

  final ApiClient _api;

  @override
  Future<List<FavoriteItem>> getFavorites() async {
    final Map<String, dynamic> json = await _api.getJson(ApiEndpoints.favorites);
    final Object? rows = json['favorites'];
    if (rows is! List<dynamic>) return <FavoriteItem>[];
    return rows
        .whereType<Map<String, dynamic>>()
        .map(FavoriteItem.fromJson)
        .toList(growable: false);
  }

  @override
  Future<void> add(int foodId) async {
    await _api.postJson(ApiEndpoints.favorite(foodId));
  }

  @override
  Future<void> remove(int foodId) async {
    await _api.deleteJson(ApiEndpoints.favorite(foodId));
  }
}
