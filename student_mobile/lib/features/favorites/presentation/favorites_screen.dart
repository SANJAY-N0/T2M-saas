import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/error/app_exception.dart';
import '../../../core/router/route_paths.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/error_state.dart';
import '../../../shared/widgets/food_card.dart';
import '../../../shared/widgets/loading_state.dart';
import '../../canteen/application/canteen_controller.dart';
import '../application/favorite_controller.dart';
import '../domain/favorite_item.dart';

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<FavoriteItem>> favorites = ref.watch(favoritesProvider);
    final int canteenId = ref.watch(selectedCanteenIdProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Favorites')),
      body: favorites.when(
        loading: () => const Padding(
          padding: EdgeInsets.all(AppSpacing.l),
          child: LoadingState(items: 5),
        ),
        error: (Object error, StackTrace stack) => ErrorState(
          title: 'Unable to load favorites',
          message: error is AppException ? error.message : 'Please try again.',
          onRetry: () => ref.read(favoritesProvider.notifier).refresh(),
        ),
        data: (List<FavoriteItem> items) {
          if (items.isEmpty) {
            return const EmptyState(
              icon: Icons.favorite_border,
              title: 'No favorites yet',
              message: 'Tap the heart on a food item to save it here.',
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.l),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.s),
            itemBuilder: (BuildContext context, int index) {
              final FavoriteItem item = items[index];
              if (item.name.isEmpty) {
                return const SizedBox(height: 72, child: Center(child: CircularProgressIndicator()));
              }
              return Stack(
                children: <Widget>[
                  FoodCard(
                    food: item.toFoodItem(canteenId),
                    onTap: () => context.push(RoutePaths.foodDetails('${item.foodId}')),
                  ),
                  Positioned(
                    right: AppSpacing.m + 16,
                    top: AppSpacing.m,
                    child: IconButton(
                      icon: const Icon(Icons.favorite, color: Colors.redAccent),
                      tooltip: 'Remove from favorites',
                      onPressed: () => ref
                          .read(favoritesProvider.notifier)
                          .toggle(item.foodId, isFavorite: false),
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
