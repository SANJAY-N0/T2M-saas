import '../../../shared/models/order_status.dart';

/// Small, server-owned status payload used by tracking and realtime events.
class OrderStatusSnapshot {
  const OrderStatusSnapshot({
    required this.orderId,
    required this.status,
    required this.paymentStatus,
    required this.tokenNo,
  });

  final int orderId;
  final OrderStatus status;
  final String paymentStatus;
  final int tokenNo;

  bool get isPaid => paymentStatus.toUpperCase() == 'PAID';

  factory OrderStatusSnapshot.fromJson(Map<String, dynamic> json) {
    final Object? rawId = json['orderId'] ?? json['id'];
    final Object? rawToken = json['tokenNo'] ?? json['token_no'];
    final Object? rawPayment = json['paymentStatus'] ?? json['payment_status'];
    return OrderStatusSnapshot(
      orderId: rawId is num ? rawId.toInt() : int.tryParse('$rawId') ?? 0,
      status: parseOrderStatus((json['status'] as String?) ?? 'PLACED'),
      paymentStatus: rawPayment is String ? rawPayment : 'PENDING',
      tokenNo: rawToken is num ? rawToken.toInt() : 0,
    );
  }
}
