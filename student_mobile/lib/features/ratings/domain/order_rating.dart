class OrderRating {
  const OrderRating({
    required this.id,
    required this.orderId,
    required this.stars,
    this.review,
    this.taste,
    this.quality,
    this.value,
  });

  final int id;
  final int orderId;
  final int stars;
  final String? review;
  final int? taste;
  final int? quality;
  final int? value;

  factory OrderRating.fromJson(Map<String, dynamic> json) => OrderRating(
        id: (json['id'] as num).toInt(),
        orderId: (json['order_id'] as num).toInt(),
        stars: (json['stars'] as num).toInt(),
        review: json['review'] as String?,
        taste: (json['taste'] as num?)?.toInt(),
        quality: (json['quality'] as num?)?.toInt(),
        value: (json['value'] as num?)?.toInt(),
      );
}

class RatingDraft {
  const RatingDraft({
    required this.stars,
    this.review,
    this.taste,
    this.quality,
    this.value,
  });

  final int stars;
  final String? review;
  final int? taste;
  final int? quality;
  final int? value;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'stars': stars,
        'review': review,
        'taste': taste,
        'quality': quality,
        'value': value,
      };
}
