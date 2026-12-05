import '../../menu/domain/food_item.dart';

class FavoriteItem {
  const FavoriteItem({
    required this.foodId,
    required this.name,
    required this.pricePaise,
    required this.category,
    required this.isVeg,
    required this.isAvailable,
    required this.stockQty,
    required this.createdAt,
    this.imageUrl,
  });

  final int foodId;
  final String name;
  final int pricePaise;
  final String category;
  final bool isVeg;
  final bool isAvailable;
  final int stockQty;
  final String? imageUrl;
  final DateTime createdAt;

  /// Canteen id is not stored in favorites; it is resolved from the selected
  /// canteen when the student opens or reorders the item.
  FoodItem toFoodItem(int canteenId) => FoodItem(
        id: foodId,
        canteenId: canteenId,
        name: name,
        description: '',
        pricePaise: pricePaise,
        category: category,
        isVeg: isVeg,
        isAvailable: isAvailable,
        stockQty: stockQty,
        imageUrl: imageUrl,
      );

  factory FavoriteItem.fromJson(Map<String, dynamic> json) {
    final Object? created = json['created_at'];
    return FavoriteItem(
      foodId: (json['food_id'] as num).toInt(),
      name: (json['name'] as String?) ?? '',
      pricePaise: (json['price_paise'] as num).toInt(),
      category: (json['category'] as String?) ?? '',
      isVeg: json['is_veg'] as bool? ?? true,
      isAvailable: json['is_available'] as bool? ?? false,
      stockQty: (json['stock_qty'] as num?)?.toInt() ?? 0,
      imageUrl: json['image_url'] as String?,
      createdAt: created is String
          ? (DateTime.tryParse(created) ?? DateTime.now())
          : DateTime.now(),
    );
  }
}
