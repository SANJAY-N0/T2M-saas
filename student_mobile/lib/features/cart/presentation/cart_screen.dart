import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/error/app_exception.dart';
import '../../../core/router/route_paths.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/confirmation_dialog.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/error_state.dart';
import '../../../shared/widgets/loading_state.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/price_text.dart';
import '../../../shared/widgets/quantity_selector.dart';
import '../../canteen/application/canteen_controller.dart';
import '../application/cart_controller.dart';
import '../domain/cart.dart';
import '../domain/cart_item.dart';

class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<Cart> cart = ref.watch(cartProvider);
    final int selectedCanteenId = ref.watch(selectedCanteenIdProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cart'),
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Clear cart',
            onPressed: cart.value == null || cart.value!.isEmpty
                ? null
                : () async {
                    final bool? confirmed = await showConfirmationDialog(
                      context: context,
                      title: 'Clear cart?',
                      message: 'All items will be removed.',
                      confirmLabel: 'Clear',
                      isDestructive: true,
                    );
                    if (confirmed == true) {
                      await ref.read(cartProvider.notifier).clear();
                    }
                  },
          ),
        ],
      ),
      body: cart.when(
        loading: () => const Padding(
          padding: EdgeInsets.all(AppSpacing.l),
          child: LoadingState(items: 4, withImage: false),
        ),
        error: (Object error, StackTrace stack) => ErrorState(
          title: 'Unable to load cart',
          message: error is AppException ? error.message : 'Please try again.',
          onRetry: () => ref.invalidate(cartProvider),
        ),
        data: (Cart data) {
          if (data.isEmpty) {
            return const EmptyState(
              icon: Icons.shopping_cart_outlined,
              title: 'Your cart is empty',
              message: 'Browse the menu and add something delicious.',
            );
          }

          final bool incompatible = data.canteenId != 0 && data.canteenId != selectedCanteenId;
          return Column(
            children: <Widget>[
              if (incompatible)
                Container(
                  width: double.infinity,
                  color: AppColors.warning.withValues(alpha: 0.12),
                  padding: const EdgeInsets.all(AppSpacing.m),
                  child: Row(
                    children: <Widget>[
                      const Icon(Icons.warning_amber, color: AppColors.warning),
                      const SizedBox(width: AppSpacing.s),
                      const Expanded(
                        child: Text(
                          'These items belong to another canteen. '
                          'Clear the cart before ordering from this one.',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                      TextButton(
                        onPressed: () => ref.read(cartProvider.notifier).clear(),
                        child: const Text('Clear'),
                      ),
                    ],
                  ),
                ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(AppSpacing.l),
                  itemCount: data.items.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (BuildContext context, int index) {
                    final CartItem item = data.items[index];
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                        child: Text(
                          item.isVeg ? '🥗' : '🍗',
                          style: const TextStyle(fontSize: 18),
                        ),
                      ),
                      title: Text(item.name),
                      subtitle: PriceText(item.pricePaise, style: Theme.of(context).textTheme.bodySmall),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          QuantitySelector(
                            value: item.qty,
                            onChanged: (int qty) => ref
                                .read(cartProvider.notifier)
                                .setQuantity(item.foodId, qty),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close, size: 18),
                            tooltip: 'Remove ${item.name}',
                            onPressed: () => ref
                                .read(cartProvider.notifier)
                                .remove(item.foodId),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              SafeArea(
                child: Container(
                  padding: const EdgeInsets.all(AppSpacing.l),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    border: Border(top: BorderSide(color: Theme.of(context).dividerColor)),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      _SummaryRow(label: 'Total items', value: '${data.totalQuantity}'),
                      _SummaryRow(label: 'Subtotal', value: data.totalPaise),
                      const Divider(),
                      _SummaryRow(label: 'Total', value: data.totalPaise, bold: true),
                      const SizedBox(height: AppSpacing.m),
                      PrimaryButton(
                        label: 'Proceed to Checkout',
                        icon: Icons.arrow_forward,
                        onPressed: incompatible
                            ? null
                            : () => context.push(RoutePaths.checkout),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.label, required this.value, this.bold = false});

  final String label;
  final Object value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final TextStyle? style = bold ? Theme.of(context).textTheme.titleMedium : null;
    final Object summaryValue = value;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Text(label, style: style),
          if (summaryValue is int)
            PriceText(summaryValue, style: style)
          else
            Text(summaryValue as String, style: style),
        ],
      ),
    );
  }
}
