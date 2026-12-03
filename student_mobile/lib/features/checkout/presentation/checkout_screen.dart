import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/error/app_exception.dart';
import '../../../core/router/route_paths.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/app_snackbar.dart';
import '../../../shared/widgets/confirmation_dialog.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/error_state.dart';
import '../../../shared/widgets/loading_state.dart';
import '../../../shared/widgets/price_text.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/models/money.dart';
import '../../auth/application/auth_controller.dart';
import '../../cart/application/cart_controller.dart';
import '../../cart/domain/cart.dart';
import '../../canteen/application/canteen_controller.dart';
import '../../canteen/domain/canteen.dart';
import '../../orders/domain/order.dart';
import '../application/checkout_controller.dart';

class CheckoutScreen extends ConsumerWidget {
  const CheckoutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<Cart> cart = ref.watch(cartProvider);
    final AsyncValue<Canteen?> canteen = ref.watch(selectedCanteenProvider);
    final AsyncValue<Order?> checkout = ref.watch(checkoutControllerProvider);
    final String? studentName = ref.watch(authControllerProvider).userName;

    ref.listen<AsyncValue<Order?>>(checkoutControllerProvider, (_, AsyncValue<Order?> next) {
      final Object? error = next.error;
      if (error != null && context.mounted) {
        AppSnackbar.show(
          context,
          error is AppException ? error.message : 'Order could not be placed. Please try again.',
          isError: true,
        );
      }
    });

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: cart.when(
        loading: () => const Padding(
          padding: EdgeInsets.all(AppSpacing.l),
          child: LoadingState(items: 4, withImage: false),
        ),
        error: (Object error, StackTrace stack) => ErrorState(
          title: 'Unable to load cart',
          message: 'Please try again.',
          onRetry: () => ref.invalidate(cartProvider),
        ),
        data: (Cart data) {
          if (data.isEmpty) {
            return const EmptyState(
              icon: Icons.shopping_cart_outlined,
              title: 'Nothing to check out',
              message: 'Add food to your cart first.',
            );
          }

          return Column(
            children: <Widget>[
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(AppSpacing.l),
                  children: <Widget>[
                    _CheckoutCard(
                      title: 'Canteen',
                      child: Text(
                        canteen.value?.name ?? 'Canteen #${data.canteenId}',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.m),
                    _CheckoutCard(
                      title: 'Items',
                      child: Column(
                        children: <Widget>[
                          for (final item in data.items)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: <Widget>[
                                  Expanded(child: Text('${item.name} × ${item.qty}')),
                                  PriceText(item.lineTotalPaise),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.m),
                    _CheckoutCard(
                      title: 'Student',
                      child: Text(
                        studentName ?? 'Signed-in student',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.m),
                    _CheckoutCard(
                      title: 'Pickup',
                      child: Text(
                        'Collect at ${canteen.value?.name ?? "the canteen counter"}. '
                        'Show your pickup token at the counter.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.m),
                    _CheckoutCard(
                      title: 'Payment',
                      child: Text(
                        'Cashfree UPI — you will pay after the order is created. '
                        'The backend verifies payment before confirming it.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.m),
                    _CheckoutCard(
                      title: 'Total',
                      child: PriceText(data.totalPaise),
                    ),
                  ],
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.l),
                  child: PrimaryButton(
                    label: 'Place Order',
                    isLoading: checkout.isLoading,
                    onPressed: checkout.isLoading
                        ? null
                        : () async {
                            final bool? confirmed = await showConfirmationDialog(
                              context: context,
                              title: 'Place this order?',
                              message: '${data.totalQuantity} items, '
                                  '${Money(data.totalPaise).formatted}. '
                                  'Prices will be checked again with the server.',
                              confirmLabel: 'Place order',
                            );
                            if (confirmed != true || !context.mounted) return;
                            final Order? order = await ref
                                .read(checkoutControllerProvider.notifier)
                                .placeOrder(cart: data);
                            if (order != null && context.mounted) {
                              context.go(RoutePaths.orderConfirmation('${order.id}'));
                            }
                          },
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

class _CheckoutCard extends StatelessWidget {
  const _CheckoutCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.l),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(title, style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: AppSpacing.s),
            child,
          ],
        ),
      ),
    );
  }
}
