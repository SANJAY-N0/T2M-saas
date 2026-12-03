import '../../../shared/models/availability.dart';

class FoodItem {
  const FoodItem({
    required this.id,
    required this.canteenId,
    required this.name,
    required this.description,
    required this.pricePaise,
    required this.category,
    required this.isVeg,
    required this.isAvailable,
    required this.stockQty,
    this.imageUrl,
    this.ratingAvg,
    this.ratingCount = 0,
    this.prepMinutes,
  });

  final int id;
  final int canteenId;
  final String name;
  final String description;
  final int pricePaise;
  final String category;
  final bool isVeg;
  final bool isAvailable;
  final int stockQty;
  final String? imageUrl;
  final double? ratingAvg;
  final int ratingCount;
  final int? prepMinutes;

  Availability get availability => availabilityFromServer(
        isAvailable: isAvailable,
        stockQty: stockQty,
      );

  bool get canOrder => availability.canOrder;

  String get displayEmoji {
    final String lower = name.toLowerCase();
    if (lower.contains('coffee') || lower.contains('milk') || lower.contains('shake')) {
      return '🥤';
    }
    if (lower.contains('biryani') || lower.contains('rice') || lower.contains('thali')) {
      return '🍛';
    }
    if (lower.contains('sandwich') || lower.contains('burger')) return '🥪';
    if (lower.contains('dosa')) return '🥞';
    if (isVeg) return '🥗';
    return '🍗';
  }

  factory FoodItem.fromJson(Map<String, dynamic> json) {
    return FoodItem(
      id: (json['id'] as num).toInt(),
      canteenId: (json['canteen_id'] as num).toInt(),
      name: (json['name'] as String?) ?? '',
      description: (json['description'] as String?) ?? '',
      pricePaise: (json['price_paise'] as num).toInt(),
      category: (json['category'] as String?) ?? 'Other',
      isVeg: json['is_veg'] as bool? ?? true,
      isAvailable: json['is_available'] as bool? ?? false,
      stockQty: (json['stock_qty'] as num?)?.toInt() ?? 0,
      imageUrl: json['image_url'] as String?,
      ratingAvg: (json['rating_avg'] as num?)?.toDouble(),
      ratingCount: (json['rating_count'] as num?)?.toInt() ?? 0,
      prepMinutes: (json['prep_minutes'] as num?)?.toInt(),
    );
  }
}

class CategoryInfo {
  const CategoryInfo({required this.name, required this.itemCount});

  final String name;
  final int itemCount;

  factory CategoryInfo.fromJson(Map<String, dynamic> json) => CategoryInfo(
        name: (json['name'] as String?) ?? '',
        itemCount: (json['itemCount'] as num?)?.toInt() ?? 0,
      );
}
