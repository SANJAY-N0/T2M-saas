import '../../../shared/models/order_status.dart';

class ReceiptItem {
  const ReceiptItem({
    required this.foodId,
    required this.name,
    required this.qty,
    required this.pricePaise,
    required this.lineTotalPaise,
  });

  final int foodId;
  final String name;
  final int qty;
  final int pricePaise;
  final int lineTotalPaise;

  factory ReceiptItem.fromJson(Map<String, dynamic> json) {
    final int qty = (json['qty'] as num).toInt();
    final int price = (json['price_paise_snapshot'] as num).toInt();
    return ReceiptItem(
      foodId: (json['menu_item_id'] as num).toInt(),
      name: (json['name'] as String?) ?? '',
      qty: qty,
      pricePaise: price,
      lineTotalPaise: price * qty,
    );
  }
}

class Receipt {
  const Receipt({
    required this.orderId,
    required this.canteenName,
    required this.studentName,
    required this.placedAt,
    required this.tokenNo,
    required this.status,
    required this.paymentStatus,
    required this.items,
    required this.totalPaise,
  });

  final int orderId;
  final String canteenName;
  final String studentName;
  final DateTime placedAt;
  final int tokenNo;
  final OrderStatus status;
  final String paymentStatus;
  final List<ReceiptItem> items;
  final int totalPaise;

  String get orderIdDisplay => 'TTM-${placedAt.year}-${orderId.toString().padLeft(5, '0')}';

  factory Receipt.fromJson(Map<String, dynamic> json) {
    final Object? placed = json['placedAt'];
    final Object? rawItems = json['items'];
    return Receipt(
      orderId: (json['orderId'] as num).toInt(),
      canteenName: (json['canteenName'] as String?) ?? '',
      studentName: (json['studentName'] as String?) ?? '',
      placedAt: placed is String
          ? (DateTime.tryParse(placed) ?? DateTime.now())
          : DateTime.now(),
      tokenNo: (json['tokenNo'] as num).toInt(),
      status: parseOrderStatus((json['status'] as String?) ?? 'PLACED'),
      paymentStatus: (json['paymentStatus'] as String?) ?? 'PENDING',
      items: rawItems is List<dynamic>
          ? rawItems
              .whereType<Map<String, dynamic>>()
              .map(ReceiptItem.fromJson)
              .toList(growable: false)
          : <ReceiptItem>[],
      totalPaise: (json['totalPaise'] as num).toInt(),
    );
  }
}
