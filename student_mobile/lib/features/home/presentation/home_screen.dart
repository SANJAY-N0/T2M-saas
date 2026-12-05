import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/core_providers.dart';
import '../../../core/router/route_paths.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/category_chip.dart';
import '../../../shared/widgets/canteen_card.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/error_state.dart';
import '../../../shared/widgets/food_card.dart';
import '../../../shared/widgets/loading_state.dart';
import '../../../shared/widgets/offline_banner.dart';
import '../../auth/application/auth_controller.dart';
import '../../canteen/application/canteen_controller.dart';
import '../../canteen/domain/canteen.dart';
import '../../menu/application/menu_controller.dart';
import '../../notifications/application/notification_controller.dart';
import '../../menu/domain/food_item.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final String? name = ref.watch(authControllerProvider).userName;
    final int unread = ref.watch(unreadCountProvider);
    final bool isOffline = ref.watch(connectivityStreamProvider).value ?? false;
    final int canteenId = ref.watch(selectedCanteenIdProvider);
    final AsyncValue<Canteen?> canteen = ref.watch(selectedCanteenProvider);
    final AsyncValue<List<FoodItem>> menu = ref.watch(menuProvider(canteenId));

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text('Hi, ${name ?? 'Student'}'),
            Text(
              'What are you eating today?',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.shopping_cart_outlined),
            tooltip: 'Cart',
            onPressed: () => context.push(RoutePaths.cart),
          ),
          Stack(
            children: <Widget>[
              IconButton(
                icon: const Icon(Icons.notifications_none),
                tooltip: 'Notifications',
                onPressed: () => context.push(RoutePaths.notifications),
              ),
              if (unread > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.error,
                    ),
                    child: Text(
                      '$unread',
                      style: const TextStyle(color: Colors.white, fontSize: 9),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: Column(
        children: <Widget>[
          OfflineBanner(isOffline: isOffline),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.l),
        children: <Widget>[
          _SectionHeader(
            title: 'Your canteen',
            action: 'Change',
            onAction: () => context.push(RoutePaths.canteens),
          ),
          const SizedBox(height: AppSpacing.s),
          canteen.when(
            loading: () => const SizedBox(
              height: 140,
              child: LoadingState(items: 1, withImage: false),
            ),
            error: (Object error, StackTrace stack) => ErrorState(
              title: 'Canteen unavailable',
              message: 'Unable to load canteen details.',
              onRetry: () => ref.invalidate(canteensProvider),
            ),
            data: (Canteen? value) => value == null
                ? const EmptyState(
                    icon: Icons.restaurant,
                    title: 'No canteen selected',
                    message: 'Select a canteen to see today’s menu.',
                  )
                : CanteenCard(
                    canteen: value,
                    selected: true,
                    onTap: () => context.push(RoutePaths.canteens),
                  ),
          ),
          const SizedBox(height: AppSpacing.l),
          _SectionHeader(title: 'Categories', action: 'View menu', onAction: () => context.push(RoutePaths.menu)),
          const SizedBox(height: AppSpacing.s),
          SizedBox(
            height: 44,
            child: menu.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => const Text('Categories unavailable'),
              data: (List<FoodItem> items) {
                final List<String> categories =
                    <String>{'All', ...items.map((FoodItem f) => f.category)}.toList();
                return ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: categories.length,
                  separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.s),
                  itemBuilder: (BuildContext context, int index) {
                    return CategoryChip(
                      label: categories[index],
                      selected: false,
                      onSelected: (_) {
                        ref.read(categoryFilterProvider.notifier).select(categories[index]);
                        context.push(RoutePaths.menu);
                      },
                    );
                  },
                );
              },
            ),
          ),
          const SizedBox(height: AppSpacing.l),
          _SectionHeader(
            title: "Today's highlights",
            action: 'See all',
            onAction: () => context.push(RoutePaths.menu),
          ),
          const SizedBox(height: AppSpacing.s),
          _MenuPreview(menu: menu, ref: ref, limit: 3),
          const SizedBox(height: AppSpacing.l),
          _SectionHeader(title: "Today's menu", action: 'Full menu', onAction: () => context.push(RoutePaths.menu)),
          const SizedBox(height: AppSpacing.s),
          _MenuPreview(menu: menu, ref: ref, limit: 6),
          const SizedBox(height: AppSpacing.l),
          _SectionHeader(title: 'Quick actions'),
          const SizedBox(height: AppSpacing.s),
          Wrap(
            spacing: AppSpacing.s,
            runSpacing: AppSpacing.s,
            children: <Widget>[
              _QuickAction(
                icon: Icons.search,
                label: 'Search',
                onTap: () => context.push(RoutePaths.search),
              ),
              _QuickAction(
                icon: Icons.receipt_long,
                label: 'Orders',
                onTap: () => context.go(RoutePaths.orders),
              ),
              _QuickAction(
                icon: Icons.favorite_border,
                label: 'Favorites',
                onTap: () => context.go(RoutePaths.favorites),
              ),
              _QuickAction(
                icon: Icons.replay,
                label: 'Reorder',
                onTap: () => context.go(RoutePaths.orders),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
        ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuPreview extends StatelessWidget {
  const _MenuPreview({required this.menu, required this.ref, required this.limit});

  final AsyncValue<List<FoodItem>> menu;
  final WidgetRef ref;
  final int limit;

  @override
  Widget build(BuildContext context) {
    return menu.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(AppSpacing.l),
        child: LoadingState(items: 3),
      ),
      error: (Object error, StackTrace stack) => ErrorState(
        title: 'Unable to load menu',
        message: 'Please try again.',
        onRetry: () => ref.invalidate(menuProvider(ref.read(selectedCanteenIdProvider))),
      ),
      data: (List<FoodItem> items) {
        if (items.isEmpty) {
          return const EmptyState(
            icon: Icons.restaurant_menu,
            title: 'Nothing on the menu',
            message: 'Please check back later.',
          );
        }
        return Column(
          children: <Widget>[
            for (final FoodItem food in items.take(limit))
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.s),
                child: FoodCard(
                  food: food,
                  compact: true,
                  onTap: () => context.push(RoutePaths.foodDetails('${food.id}')),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.action, this.onAction});

  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        if (action != null && onAction != null)
          TextButton(onPressed: onAction, child: Text(action!)),
      ],
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: SizedBox(
        width: 84,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.m),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: <Widget>[
                Icon(icon, color: Theme.of(context).colorScheme.primary),
                const SizedBox(height: AppSpacing.xs),
                Text(label, style: Theme.of(context).textTheme.labelSmall),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
