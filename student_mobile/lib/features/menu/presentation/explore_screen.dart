import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/route_paths.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/food_card.dart';
import '../../canteen/application/canteen_controller.dart';
import '../../canteen/domain/canteen.dart';
import '../application/menu_controller.dart';
import '../domain/food_item.dart';

class ExploreScreen extends ConsumerWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final int canteenId = ref.watch(selectedCanteenIdProvider);
    final AsyncValue<List<FoodItem>> menu = ref.watch(menuProvider(canteenId));
    final AsyncValue<Canteen?> canteen = ref.watch(selectedCanteenProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Explore')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.l),
        children: <Widget>[
          Semantics(
            button: true,
            label: 'Search food',
            child: InkWell(
              onTap: () => context.push(RoutePaths.search),
              child: InputDecorator(
                decoration: const InputDecoration(
                  hintText: 'Search food, category or canteen',
                  prefixIcon: Icon(Icons.search),
                ),
                child: const SizedBox(height: AppSpacing.m),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.l),
          canteen.when(
            loading: () => const SizedBox(height: 120),
            error: (_, _) => const SizedBox.shrink(),
            data: (Canteen? value) {
              if (value == null) return const SizedBox.shrink();
              return Card(
                child: ListTile(
                  leading: const Icon(Icons.restaurant),
                  title: Text(value.name),
                  subtitle: Text(value.isOpen ? 'Open now' : 'Closed now'),
                  trailing: TextButton(
                    onPressed: () => context.push(RoutePaths.canteens),
                    child: const Text('Change'),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: AppSpacing.l),
          Text('Popular today', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: AppSpacing.m),
          menu.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (Object error, StackTrace stack) => Text(
              error.toString(),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            data: (List<FoodItem> items) => Column(
              children: <Widget>[
                for (final FoodItem food in items.take(5))
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.s),
                    child: FoodCard(
                      food: food,
                      compact: true,
                      onTap: () => context.push(RoutePaths.foodDetails('${food.id}')),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
