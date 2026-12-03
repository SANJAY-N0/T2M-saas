import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_providers.dart';
import '../data/api_food_repository.dart';
import '../domain/food_item.dart';
import '../domain/food_repository.dart';

final foodRepositoryProvider = Provider<FoodRepository>((Ref ref) {
  return ApiFoodRepository(ref.read(apiClientProvider));
});

final menuProvider = FutureProvider.family<List<FoodItem>, int>((Ref ref, int canteenId) {
  return ref.read(foodRepositoryProvider).menu(canteenId);
});

/// Local filter state — changing it must not trigger a backend request.
/// Riverpod 3 has no StateProvider, so a tiny Notifier owns the value.
class CategoryFilterController extends Notifier<String> {
  @override
  String build() => 'All';

  void select(String category) => state = category;
}

final categoryFilterProvider =
    NotifierProvider<CategoryFilterController, String>(CategoryFilterController.new);

final foodDetailProvider = FutureProvider.family<FoodItem, int>((Ref ref, int id) {
  return ref.read(foodRepositoryProvider).detail(id);
});

class SearchQueryController extends Notifier<String> {
  @override
  String build() => '';

  void set(String value) => state = value;
}

final searchQueryProvider =
    NotifierProvider<SearchQueryController, String>(SearchQueryController.new);

/// Family key is "canteenId|category|query" so the UI can change one input
/// without manually invalidating unrelated results.
final searchResultsProvider = FutureProvider.family<List<FoodItem>, String>((Ref ref, String key) {
  final List<String> parts = key.split('|');
  final int canteenId = int.tryParse(parts.first) ?? 1;
  final String category = parts.length > 1 ? parts[1] : '';
  final String query = parts.length > 2 ? parts[2] : '';
  return ref.read(foodRepositoryProvider).search(
        canteenId: canteenId,
        category: category.isEmpty || category == 'All' ? null : category,
        query: query.trim().isEmpty ? null : query.trim(),
      );
});

final categoriesProvider = FutureProvider.family<List<CategoryInfo>, int>((Ref ref, int canteenId) {
  return ref.read(foodRepositoryProvider).categories(canteenId);
});
