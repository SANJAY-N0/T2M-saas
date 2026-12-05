import 'package:flutter_test/flutter_test.dart';
import 'package:student_mobile/features/ratings/domain/order_rating.dart';

void main() {
  test('maps a saved rating', () {
    final OrderRating rating = OrderRating.fromJson(<String, dynamic>{
      'id': 3,
      'order_id': 9,
      'stars': 5,
      'review': 'Great food',
      'taste': 4,
      'quality': 5,
    });
    expect(rating.stars, 5);
    expect(rating.review, 'Great food');
    expect(rating.value, isNull);
  });

  test('draft only sends fields that were set', () {
    const RatingDraft draft = RatingDraft(stars: 4);
    expect(draft.toJson()['stars'], 4);
    expect(draft.toJson()['review'], isNull);
  });
}
