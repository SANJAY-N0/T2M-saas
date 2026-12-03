import '../../menu/domain/food_item.dart';

class CartItem {
  const CartItem({
    required this.foodId,
    required this.canteenId,
    required this.name,
    required this.pricePaise,
    required this.qty,
    required this.category,
    required this.isVeg,
    this.imageUrl,
  });

  final int foodId;
  final int canteenId;
  final String name;
  final int pricePaise;
  final int qty;
  final String category;
  final bool isVeg;
  final String? imageUrl;

  int get lineTotalPaise => pricePaise * qty;

  factory CartItem.fromFood(FoodItem food, {int qty = 1}) => CartItem(
        foodId: food.id,
        canteenId: food.canteenId,
        name: food.name,
        pricePaise: food.pricePaise,
        qty: qty,
        category: food.category,
        isVeg: food.isVeg,
        imageUrl: food.imageUrl,
      );

  CartItem copyWith({int? qty}) => CartItem(
        foodId: foodId,
        canteenId: canteenId,
        name: name,
        pricePaise: pricePaise,
        qty: qty ?? this.qty,
        category: category,
        isVeg: isVeg,
        imageUrl: imageUrl,
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'foodId': foodId,
        'canteenId': canteenId,
        'name': name,
        'pricePaise': pricePaise,
        'qty': qty,
        'category': category,
        'isVeg': isVeg,
        'imageUrl': imageUrl,
      };

  factory CartItem.fromJson(Map<String, dynamic> json) => CartItem(
        foodId: (json['foodId'] as num).toInt(),
        canteenId: (json['canteenId'] as num).toInt(),
        name: (json['name'] as String?) ?? '',
        pricePaise: (json['pricePaise'] as num).toInt(),
        qty: (json['qty'] as num).toInt(),
        category: (json['category'] as String?) ?? '',
        isVeg: json['isVeg'] as bool? ?? true,
        imageUrl: json['imageUrl'] as String?,
      );
}
