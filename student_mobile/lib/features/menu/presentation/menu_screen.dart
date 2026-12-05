import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/error/app_exception.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/router/route_paths.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/category_chip.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/error_state.dart';
import '../../../shared/widgets/food_card.dart';
import '../../../shared/widgets/loading_state.dart';
import '../../../shared/widgets/offline_banner.dart';
import '../../canteen/application/canteen_controller.dart';
import '../application/menu_controller.dart';
import '../domain/food_item.dart';

class MenuScreen extends ConsumerWidget {
  const MenuScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final int canteenId = ref.watch(selectedCanteenIdProvider);
    final String filter = ref.watch(categoryFilterProvider);
    final AsyncValue<List<FoodItem>> menu = ref.watch(menuProvider(canteenId));

    return Scaffold(
      appBar: AppBar(
        title: const Text("Today's Menu"),
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.search),
            tooltip: 'Search food',
            onPressed: () => context.push(RoutePaths.search),
          ),
        ],
      ),
      body: Column(
        children: <Widget>[
          OfflineBanner(isOffline: ref.watch(connectivityStreamProvider).value ?? false),
          Expanded(
            child: menu.when(
        loading: () => const Padding(
          padding: EdgeInsets.all(AppSpacing.l),
          child: LoadingState(items: 6),
        ),
        error: (Object error, StackTrace stack) => ErrorState(
          title: 'Unable to load menu',
          message: error is AppException ? error.message : 'Please try again.',
          onRetry: () => ref.invalidate(menuProvider(canteenId)),
        ),
        data: (List<FoodItem> items) {
          if (items.isEmpty) {
            return const EmptyState(
              icon: Icons.restaurant_menu,
              title: 'No food available',
              message: 'Please check again later or choose another canteen.',
            );
          }
          final List<String> categories = <String>{'All', ...items.map((FoodItem f) => f.category)}
              .toList(growable: false);
          final List<FoodItem> visible = filter == 'All'
              ? items
              : items.where((FoodItem f) => f.category == filter).toList(growable: false);
          return Column(
            children: <Widget>[
              SizedBox(
                height: 56,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l),
                  scrollDirection: Axis.horizontal,
                  itemCount: categories.length,
                  separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.s),
                  itemBuilder: (BuildContext context, int index) {
                    final String category = categories[index];
                    return CategoryChip(
                      label: category,
                      selected: category == filter,
                      onSelected: (_) =>
                          ref.read(categoryFilterProvider.notifier).select(category),
                    );
                  },
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: visible.isEmpty
                    ? const EmptyState(
                        icon: Icons.filter_list_off,
                        title: 'Nothing in this category',
                        message: 'Try a different category.',
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(AppSpacing.l),
                        itemCount: visible.length,
                        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.s),
                        itemBuilder: (BuildContext context, int index) {
                          final FoodItem food = visible[index];
                          return FoodCard(
                            food: food,
                            onTap: () => context.push(RoutePaths.foodDetails('${food.id}')),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
          ),
        ],
      ),
    );
  }
}
