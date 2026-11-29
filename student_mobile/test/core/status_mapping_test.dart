import 'package:flutter_test/flutter_test.dart';
import 'package:student_mobile/shared/models/availability.dart';
import 'package:student_mobile/shared/models/order_status.dart';

void main() {
  group('parseOrderStatus', () {
    test('maps every backend status string', () {
      expect(parseOrderStatus('PLACED'), OrderStatus.placed);
      expect(parseOrderStatus('ACCEPTED'), OrderStatus.accepted);
      expect(parseOrderStatus('PREPARING'), OrderStatus.preparing);
      expect(parseOrderStatus('READY'), OrderStatus.ready);
      expect(parseOrderStatus('COMPLETED'), OrderStatus.completed);
      expect(parseOrderStatus('CANCELLED'), OrderStatus.cancelled);
      expect(parseOrderStatus('REFUNDED'), OrderStatus.refunded);
    });

    test('falls back safely for unknown values', () {
      expect(parseOrderStatus('SOMETHING_NEW'), OrderStatus.placed);
    });

    test('terminal and exception classification', () {
      expect(OrderStatus.completed.isTerminal, isTrue);
      expect(OrderStatus.preparing.isTerminal, isFalse);
      expect(OrderStatus.cancelled.isException, isTrue);
      expect(OrderStatus.ready.isException, isFalse);
    });
  });

  group('availabilityFromServer', () {
    test('maps backend flags to display states', () {
      expect(
        availabilityFromServer(isAvailable: false, stockQty: 100),
        Availability.unavailable,
      );
      expect(
        availabilityFromServer(isAvailable: true, stockQty: 0),
        Availability.outOfStock,
      );
      expect(
        availabilityFromServer(isAvailable: true, stockQty: 5),
        Availability.lowStock,
      );
      expect(
        availabilityFromServer(isAvailable: true, stockQty: 50),
        Availability.available,
      );
    });

    test('only orderable states allow adding to cart', () {
      expect(Availability.available.canOrder, isTrue);
      expect(Availability.lowStock.canOrder, isTrue);
      expect(Availability.outOfStock.canOrder, isFalse);
      expect(Availability.unavailable.canOrder, isFalse);
    });
  });
}
