import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/app_exception.dart';
import '../../../core/providers/core_providers.dart';
import '../../cart/application/cart_controller.dart';
import '../../cart/domain/cart.dart';
import '../../cart/domain/cart_repository.dart';
import '../../orders/application/order_controller.dart';
import '../../orders/domain/order.dart';
import '../data/api_payment_repository.dart';
import '../domain/payment_repository.dart';

final paymentRepositoryProvider = Provider<PaymentRepository>((Ref ref) {
  return ApiPaymentRepository(ref.read(apiClientProvider));
});

final checkoutControllerProvider =
    NotifierProvider<CheckoutController, AsyncValue<Order?>>(CheckoutController.new);

/// Guards against duplicate submits through loading state and a single
/// in-flight guard. The cart is cleared only after the backend accepts the order.
class CheckoutController extends Notifier<AsyncValue<Order?>> {
  bool _inFlight = false;

  @override
  AsyncValue<Order?> build() => const AsyncData<Order?>(null);

  Future<Order?> placeOrder({required Cart cart}) async {
    if (_inFlight) return null;
    if (cart.isEmpty) {
      state = AsyncError<Order?>(
        const ValidationException('Your cart is empty.'),
        StackTrace.current,
      );
      return null;
    }

    _inFlight = true;
    state = const AsyncLoading<Order?>();
    state = await AsyncValue.guard<Order?>(() async {
      final CartValidation validation =
          await ref.read(cartRepositoryProvider).validate(cart.items);
      if (!validation.valid) {
        throw ConflictException(
          validation.problems.isEmpty
              ? 'Your cart changed. Please review it and try again.'
              : validation.problems.join(' '),
        );
      }

      final Order order = await ref
          .read(orderRepositoryProvider)
          .createOrder(items: cart.items);
      await ref.read(cartProvider.notifier).clear();
      return order;
    });
    _inFlight = false;
    return state.value;
  }
}
