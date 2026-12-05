import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_providers.dart';
import '../data/api_rating_repository.dart';
import '../domain/order_rating.dart';
import '../domain/rating_repository.dart';

final ratingRepositoryProvider = Provider<RatingRepository>((Ref ref) {
  return ApiRatingRepository(ref.read(apiClientProvider));
});

final existingRatingProvider =
    FutureProvider.family<OrderRating?, int>((Ref ref, int orderId) {
  return ref.read(ratingRepositoryProvider).getForOrder(orderId);
});
