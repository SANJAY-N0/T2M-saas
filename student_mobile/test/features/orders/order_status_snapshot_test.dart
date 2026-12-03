import 'package:flutter_test/flutter_test.dart';
import 'package:student_mobile/features/orders/domain/order_status_snapshot.dart';
import 'package:student_mobile/shared/models/order_status.dart';

void main() {
  test('maps poll response', () {
    final OrderStatusSnapshot snapshot = OrderStatusSnapshot.fromJson(<String, dynamic>{
      'orderId': 12,
      'status': 'PREPARING',
      'paymentStatus': 'PAID',
      'tokenNo': 27,
    });
    expect(snapshot.orderId, 12);
    expect(snapshot.status, OrderStatus.preparing);
    expect(snapshot.isPaid, isTrue);
  });

  test('maps socket event payload with snake_case fields', () {
    final OrderStatusSnapshot snapshot = OrderStatusSnapshot.fromJson(<String, dynamic>{
      'id': 9,
      'status': 'READY',
      'payment_status': 'PENDING',
      'token_no': 4,
    });
    expect(snapshot.orderId, 9);
    expect(snapshot.status, OrderStatus.ready);
    expect(snapshot.tokenNo, 4);
    expect(snapshot.isPaid, isFalse);
  });
}
