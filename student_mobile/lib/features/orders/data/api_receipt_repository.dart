import '../../../core/error/app_exception.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../domain/receipt.dart';
import '../domain/receipt_repository.dart';

class ApiReceiptRepository implements ReceiptRepository {
  const ApiReceiptRepository(this._api);

  final ApiClient _api;

  @override
  Future<Receipt> getReceipt(int orderId) async {
    final Map<String, dynamic> json =
        await _api.getJson(ApiEndpoints.orderReceipt(orderId));
    final Object? receipt = json['receipt'];
    if (receipt is! Map<String, dynamic>) {
      throw const NotFoundException('Receipt not found.');
    }
    return Receipt.fromJson(receipt);
  }
}
