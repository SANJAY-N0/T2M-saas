import '../../../core/error/app_exception.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../domain/order_rating.dart';
import '../domain/rating_repository.dart';

class ApiRatingRepository implements RatingRepository {
  const ApiRatingRepository(this._api);

  final ApiClient _api;

  @override
  Future<OrderRating?> getForOrder(int orderId) async {
    final Map<String, dynamic> json =
        await _api.getJson(ApiEndpoints.orderRating(orderId));
    final Object? rating = json['rating'];
    if (rating is! Map<String, dynamic>) return null;
    return OrderRating.fromJson(rating);
  }

  @override
  Future<OrderRating> submit(int orderId, RatingDraft draft) async {
    final Map<String, dynamic> json = await _api.postJson(
      ApiEndpoints.orderRating(orderId),
      body: draft.toJson(),
    );
    final Object? rating = json['rating'];
    if (rating is! Map<String, dynamic>) {
      throw const ServerException('Rating could not be saved.');
    }
    return OrderRating.fromJson(rating);
  }
}
