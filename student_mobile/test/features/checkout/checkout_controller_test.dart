import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:student_mobile/features/cart/application/cart_controller.dart';
import 'package:student_mobile/features/cart/domain/cart.dart';
import 'package:student_mobile/features/cart/domain/cart_item.dart';
import 'package:student_mobile/features/cart/domain/cart_repository.dart';
import 'package:student_mobile/features/checkout/application/checkout_controller.dart';
import 'package:student_mobile/features/orders/application/order_controller.dart';
import 'package:student_mobile/features/orders/domain/order.dart';
import 'package:student_mobile/features/orders/domain/order_repository.dart';
import 'package:student_mobile/shared/models/order_status.dart';

class MockCartRepository extends Mock implements CartRepository {}

class MockOrderRepository extends Mock implements OrderRepository {}

class FakeCartController extends CartController {
  FakeCartController(this.initialCart);

  final Cart initialCart;
  int clearCalls = 0;

  @override
  Future<Cart> build() async => initialCart;

  @override
  Future<void> clear() async {
    clearCalls++;
    state = AsyncData<Cart>(initialCart.clear());
  }
}

void main() {
  late MockCartRepository cartRepository;
  late MockOrderRepository orderRepository;
  late FakeCartController cartController;
  late ProviderContainer container;

  const CartItem item = CartItem(
    foodId: 2,
    canteenId: 1,
    name: 'Masala Dosa',
    pricePaise: 4500,
    qty: 2,
    category: 'Breakfast',
    isVeg: true,
  );
  final Cart cart = Cart(canteenId: 1, items: const <CartItem>[item]);

  final Order createdOrder = Order(
    id: 12,
    totalPaise: 9000,
    status: OrderStatus.placed,
    paymentStatus: 'PENDING',
    tokenNo: 27,
    placedAt: DateTime(2026, 11, 29, 10),
  );

  setUp(() {
    cartRepository = MockCartRepository();
    orderRepository = MockOrderRepository();
    cartController = FakeCartController(cart);
    container = ProviderContainer(
      overrides: [
        cartRepositoryProvider.overrideWithValue(cartRepository),
        orderRepositoryProvider.overrideWithValue(orderRepository),
        cartProvider.overrideWith(() => cartController),
      ],
    );
    addTearDown(container.dispose);
  });

  test('valid order is created and cart cleared', () async {
    when(() => cartRepository.validate(any()))
        .thenAnswer((_) async => const CartValidation(
              valid: true,
              problems: <String>[],
              canteenId: 1,
              totalPaise: 9000,
              items: <ValidatedCartItem>[],
            ));
    when(() => orderRepository.createOrder(items: any(named: 'items')))
        .thenAnswer((_) async => createdOrder);

    final Order? result = await container
        .read(checkoutControllerProvider.notifier)
        .placeOrder(cart: cart);

    expect(result, createdOrder);
    expect(cartController.clearCalls, 1);
    expect(container.read(checkoutControllerProvider).hasValue, isTrue);
    verify(() => orderRepository.createOrder(items: any(named: 'items'))).called(1);
  });

  test('invalid cart is rejected before an order is created', () async {
    when(() => cartRepository.validate(any()))
        .thenAnswer((_) async => const CartValidation(
              valid: false,
              problems: <String>['Masala Dosa is unavailable.'],
              canteenId: 1,
              totalPaise: 0,
              items: <ValidatedCartItem>[],
            ));

    final Order? result = await container
        .read(checkoutControllerProvider.notifier)
        .placeOrder(cart: cart);

    expect(result, isNull);
    expect(container.read(checkoutControllerProvider).hasError, isTrue);
    expect(cartController.clearCalls, 0);
    verifyNever(() => orderRepository.createOrder(items: any(named: 'items')));
  });
}
