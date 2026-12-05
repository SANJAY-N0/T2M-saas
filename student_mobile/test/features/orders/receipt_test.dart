import 'package:flutter_test/flutter_test.dart';
import 'package:student_mobile/features/orders/domain/receipt.dart';
import 'package:student_mobile/shared/models/order_status.dart';

void main() {
  test('maps receipt from backend and computes line totals', () {
    final Receipt receipt = Receipt.fromJson(<String, dynamic>{
      'orderId': 124,
      'canteenName': 'Main Canteen',
      'studentName': 'Test Student',
      'placedAt': '2026-11-29T10:00:00.000Z',
      'tokenNo': 27,
      'status': 'COMPLETED',
      'paymentStatus': 'PAID',
      'items': <dynamic>[
        <String, dynamic>{
          'menu_item_id': 2,
          'qty': 2,
          'price_paise_snapshot': 4500,
          'name': 'Masala Dosa',
        },
      ],
      'totalPaise': 9000,
    });

    expect(receipt.orderIdDisplay, 'TTM-2026-00124');
    expect(receipt.items.single.lineTotalPaise, 9000);
    expect(receipt.status, OrderStatus.completed);
    expect(receipt.tokenNo, 27);
  });
}
