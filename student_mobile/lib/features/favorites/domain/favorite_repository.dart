import 'favorite_item.dart';

abstract interface class FavoriteRepository {
  Future<List<FavoriteItem>> getFavorites();

  Future<void> add(int foodId);

  Future<void> remove(int foodId);
}
