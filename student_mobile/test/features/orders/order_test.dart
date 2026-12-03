import 'package:flutter_test/flutter_test.dart';
import 'package:student_mobile/features/orders/domain/order.dart';
import 'package:student_mobile/shared/models/order_status.dart';

void main() {
  test('maps backend order response including token', () {
    final Order order = Order.fromJson(<String, dynamic>{
      'id': 124,
      'token_no': 27,
      'total_paise': 13500,
      'payment_status': 'PENDING',
      'status': 'PLACED',
      'placed_at': '2026-11-29T10:00:00.000Z',
    });

    expect(order.id, 124);
    expect(order.tokenNo, 27);
    expect(order.tokenDisplay, '027');
    expect(order.status, OrderStatus.placed);
    expect(order.isPaid, isFalse);
    expect(order.orderIdDisplay, 'TTM-2026-00124');
  });

  test('payment status is server-authoritative', () {
    final Order paid = Order.fromJson(<String, dynamic>{
      'id': 1,
      'token_no': 1,
      'total_paise': 100,
      'payment_status': 'PAID',
      'status': 'ACCEPTED',
    });
    expect(paid.isPaid, isTrue);
    expect(paid.status, OrderStatus.accepted);
  });
}
