import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_providers.dart';
import '../data/api_favorite_repository.dart';
import '../domain/favorite_item.dart';
import '../domain/favorite_repository.dart';

final favoriteRepositoryProvider = Provider<FavoriteRepository>((Ref ref) {
  return ApiFavoriteRepository(ref.read(apiClientProvider));
});

final favoritesProvider =
    AsyncNotifierProvider<FavoriteController, List<FavoriteItem>>(FavoriteController.new);

final isFavoriteProvider = Provider.family<bool, int>((Ref ref, int foodId) {
  final List<FavoriteItem> favorites = ref.watch(favoritesProvider).value ?? <FavoriteItem>[];
  return favorites.any((FavoriteItem item) => item.foodId == foodId);
});

class FavoriteController extends AsyncNotifier<List<FavoriteItem>> {
  @override
  Future<List<FavoriteItem>> build() =>
      ref.read(favoriteRepositoryProvider).getFavorites();

  Future<void> refresh() async => ref.invalidateSelf();

  Future<void> toggle(int foodId, {required bool isFavorite}) async {
    final List<FavoriteItem> current = state.value ?? <FavoriteItem>[];
    final bool wasFavorite = current.any((FavoriteItem f) => f.foodId == foodId);
    if (wasFavorite == isFavorite) return;

    if (isFavorite) {
      // Optimistic placeholder until refresh; the backend remains authoritative.
      state = AsyncData<List<FavoriteItem>>(<FavoriteItem>[
        ...current,
        FavoriteItem(
          foodId: foodId,
          name: '',
          pricePaise: 0,
          category: '',
          isVeg: true,
          isAvailable: true,
          stockQty: 0,
          createdAt: DateTime.now(),
        ),
      ]);
    } else {
      state = AsyncData<List<FavoriteItem>>(
        current.where((FavoriteItem f) => f.foodId != foodId).toList(growable: false),
      );
    }

    try {
      final FavoriteRepository repository = ref.read(favoriteRepositoryProvider);
      if (isFavorite) {
        await repository.add(foodId);
      } else {
        await repository.remove(foodId);
      }
      ref.invalidateSelf();
    } on Object catch (_) {
      state = AsyncData<List<FavoriteItem>>(current);
      ref.invalidateSelf();
    }
  }
}
