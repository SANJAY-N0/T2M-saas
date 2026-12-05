import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/app_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/app_snackbar.dart';
import '../../../shared/widgets/confirmation_dialog.dart';
import '../../cart/application/cart_controller.dart';
import '../../favorites/application/favorite_controller.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/availability_badge.dart';
import '../../../shared/widgets/error_state.dart';
import '../../../shared/widgets/loading_state.dart';
import '../../../shared/widgets/price_text.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/quantity_selector.dart';
import '../application/menu_controller.dart';
import '../domain/food_item.dart';

class FoodDetailsScreen extends ConsumerStatefulWidget {
  const FoodDetailsScreen({super.key, required this.foodId});

  final String foodId;

  @override
  ConsumerState<FoodDetailsScreen> createState() => _FoodDetailsScreenState();
}

class _FoodDetailsScreenState extends ConsumerState<FoodDetailsScreen> {
  int _quantity = 1;

  @override
  Widget build(BuildContext context) {
    final int? id = int.tryParse(widget.foodId);
    if (id == null) {
      return const Scaffold(
        body: Center(child: Text('Invalid food item.')),
      );
    }

    final AsyncValue<FoodItem> detail = ref.watch(foodDetailProvider(id));
    return Scaffold(
      appBar: AppBar(
        title: const Text('Food details'),
        actions: <Widget>[
          Consumer(
            builder: (BuildContext context, WidgetRef ref, Widget? child) {
              final bool isFavorite = ref.watch(isFavoriteProvider(id));
              return IconButton(
                icon: Icon(
                  isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: isFavorite ? Colors.redAccent : null,
                ),
                tooltip: isFavorite ? 'Remove from favorites' : 'Add to favorites',
                onPressed: () => ref
                    .read(favoritesProvider.notifier)
                    .toggle(id, isFavorite: !isFavorite),
              );
            },
          ),
        ],
      ),
      body: detail.when(
        loading: () => const Padding(
          padding: EdgeInsets.all(AppSpacing.l),
          child: LoadingState(items: 2),
        ),
        error: (Object error, StackTrace stack) => ErrorState(
          title: 'Unable to load food',
          message: error is AppException ? error.message : 'Please try again.',
          onRetry: () => ref.invalidate(foodDetailProvider(id)),
        ),
        data: (FoodItem food) => _FoodBody(
          food: food,
          quantity: _quantity,
          onQuantityChanged: (int value) => setState(() => _quantity = value),
        ),
      ),
    );
  }
}

class _FoodBody extends ConsumerWidget {
  const _FoodBody({
    required this.food,
    required this.quantity,
    required this.onQuantityChanged,
  });

  Future<void> _addToCart(BuildContext context, WidgetRef ref) async {
    final CartController controller = ref.read(cartProvider.notifier);
    try {
      await controller.add(food, qty: quantity);
      if (context.mounted) {
        AppSnackbar.show(context, '${food.name} added to cart');
      }
    } on CanteenConflictException catch (error) {
      if (!context.mounted) return;
      final bool? replace = await showConfirmationDialog(
        context: context,
        title: 'Cart belongs to another canteen',
        message: '${error.message} Do you want to clear it and add this item?',
        confirmLabel: 'Clear and add',
      );
      if (replace == true && context.mounted) {
        await controller.clear();
        await controller.add(food, qty: quantity);
        if (context.mounted) AppSnackbar.show(context, '${food.name} added to cart');
      }
    } on AppException catch (error) {
      if (context.mounted) AppSnackbar.show(context, error.message, isError: true);
    }
  }

  final FoodItem food;
  final int quantity;
  final ValueChanged<int> onQuantityChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final String? url = food.imageUrl;
    final Widget hero = url == null || url.isEmpty
        ? Container(
            height: 220,
            color: AppColors.primary.withValues(alpha: 0.08),
            alignment: Alignment.center,
            child: Text(food.displayEmoji, style: const TextStyle(fontSize: 80)),
          )
        : CachedNetworkImage(
            imageUrl: url,
            height: 220,
            width: double.infinity,
            fit: BoxFit.cover,
            errorWidget: (_, _, _) => Container(
              height: 220,
              color: AppColors.primary.withValues(alpha: 0.08),
              alignment: Alignment.center,
              child: Text(food.displayEmoji, style: const TextStyle(fontSize: 80)),
            ),
          );

    return Column(
      children: <Widget>[
        Expanded(
          child: ListView(
            children: <Widget>[
              ClipRRect(
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(AppRadius.lg),
                  bottomRight: Radius.circular(AppRadius.lg),
                ),
                child: hero,
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.l),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Icon(
                          food.isVeg ? Icons.circle : Icons.square,
                          color: food.isVeg ? AppColors.success : AppColors.error,
                          size: 12,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: Text(food.name, style: Theme.of(context).textTheme.headlineSmall),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.s),
                    PriceText(food.pricePaise),
                    if (food.ratingCount > 0) ...<Widget>[
                      const SizedBox(height: AppSpacing.s),
                      Row(
                        children: <Widget>[
                          const Icon(Icons.star, size: 16, color: Colors.amber),
                          Text(
                            '${food.ratingAvg?.toStringAsFixed(1) ?? '—'} '
                            '(${food.ratingCount} ratings)',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: AppSpacing.m),
                    AvailabilityBadge(food.availability),
                    const SizedBox(height: AppSpacing.m),
                    Text(food.description, style: Theme.of(context).textTheme.bodyMedium),
                    const SizedBox(height: AppSpacing.m),
                    Text(
                      'Category: ${food.category}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    Text(
                      food.prepMinutes == null
                          ? 'Preparation time: not provided'
                          : 'Preparation: ${food.prepMinutes} minutes',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: AppSpacing.l),
                    Text('Quantity', style: Theme.of(context).textTheme.titleSmall),
                    const SizedBox(height: AppSpacing.s),
                    QuantitySelector(
                      value: quantity,
                      onChanged: onQuantityChanged,
                      enabled: food.canOrder,
                    ),
                    if (!food.canOrder) ...<Widget>[
                      const SizedBox(height: AppSpacing.m),
                      Text(
                        'This item cannot be ordered right now.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context).colorScheme.error,
                            ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.l),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                PrimaryButton(
                  label: 'Add to Cart',
                  icon: Icons.add_shopping_cart,
                  onPressed: food.canOrder ? () => _addToCart(context, ref) : null,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  food.canOrder
                      ? 'Price is confirmed again at checkout.'
                      : 'This item cannot be ordered right now.',
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
