import '../../../shared/models/order_status.dart';

class Order {
  const Order({
    required this.id,
    required this.totalPaise,
    required this.status,
    required this.paymentStatus,
    required this.tokenNo,
    required this.placedAt,
    this.canteenId = 0,
    this.qrCode = '',
  });

  final int id;
  final int canteenId;
  final int totalPaise;
  final OrderStatus status;
  final String paymentStatus;
  final int tokenNo;
  final String qrCode;
  final DateTime placedAt;

  String get orderIdDisplay => 'TTM-${placedAt.year}-${id.toString().padLeft(5, '0')}';

  String get tokenDisplay => tokenNo.toString().padLeft(3, '0');

  bool get isPaid => paymentStatus.toUpperCase() == 'PAID';

  factory Order.fromJson(Map<String, dynamic> json) {
    final Object? placed = json['placed_at'];
    return Order(
      id: (json['id'] as num).toInt(),
      canteenId: (json['canteen_id'] as num?)?.toInt() ?? 0,
      totalPaise: (json['total_paise'] as num).toInt(),
      status: parseOrderStatus((json['status'] as String?) ?? 'PLACED'),
      paymentStatus: (json['payment_status'] as String?) ?? 'PENDING',
      tokenNo: (json['token_no'] as num?)?.toInt() ?? 0,
      qrCode: (json['qr_code'] as String?) ?? '',
      placedAt: placed is String
          ? (DateTime.tryParse(placed) ?? DateTime.now())
          : DateTime.now(),
    );
  }
}
