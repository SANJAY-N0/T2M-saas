import 'order_rating.dart';

abstract interface class RatingRepository {
  Future<OrderRating?> getForOrder(int orderId);

  Future<OrderRating> submit(int orderId, RatingDraft draft);
}
