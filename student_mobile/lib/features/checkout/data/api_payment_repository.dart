import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../domain/payment_repository.dart';

class ApiPaymentRepository implements PaymentRepository {
  const ApiPaymentRepository(this._api);

  final ApiClient _api;

  @override
  Future<PaymentSession> create(int orderId) async {
    final Map<String, dynamic> json = await _api.postJson(
      ApiEndpoints.createPayment,
      body: <String, dynamic>{'orderId': orderId},
    );
    return PaymentSession(
      orderId: (json['orderId'] as num?)?.toInt() ?? orderId,
      cfOrderId: (json['cfOrderId'] as String?) ?? '',
      sessionId: (json['paymentSessionId'] as String?) ?? '',
      amountRupees: (json['amountRupees'] as num?)?.toInt() ?? 0,
    );
  }

  @override
  Future<String> status(int orderId) async {
    final Map<String, dynamic> json =
        await _api.getJson(ApiEndpoints.paymentStatus(orderId));
    return (json['paymentStatus'] as String?) ?? 'PENDING';
  }
}
