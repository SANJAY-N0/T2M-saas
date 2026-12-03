import '../../../core/constants/api_constants.dart';

class PaymentSession {
  const PaymentSession({
    required this.orderId,
    required this.cfOrderId,
    required this.sessionId,
    required this.amountRupees,
  });

  final int orderId;
  final String cfOrderId;
  final String sessionId;
  final int amountRupees;

  String get checkoutUrl =>
      '${ApiConstants.cashfreeCheckoutBase}/$sessionId';
}

abstract interface class PaymentRepository {
  Future<PaymentSession> create(int orderId);

  /// Server-verified status: webhook is the authority, never the redirect.
  Future<String> status(int orderId);
}
