import 'cart_item.dart';

class ValidatedCartItem {
  const ValidatedCartItem({
    required this.foodId,
    required this.name,
    required this.qty,
    required this.pricePaise,
    required this.lineTotalPaise,
    required this.availability,
  });

  final int foodId;
  final String name;
  final int qty;
  final int pricePaise;
  final int lineTotalPaise;
  final String availability;

  factory ValidatedCartItem.fromJson(Map<String, dynamic> json) => ValidatedCartItem(
        foodId: (json['menuItemId'] as num).toInt(),
        name: (json['name'] as String?) ?? '',
        qty: (json['qty'] as num).toInt(),
        pricePaise: (json['pricePaise'] as num).toInt(),
        lineTotalPaise: (json['lineTotalPaise'] as num).toInt(),
        availability: (json['availability'] as String?) ?? 'available',
      );
}

class CartValidation {
  const CartValidation({
    required this.valid,
    required this.problems,
    required this.canteenId,
    required this.totalPaise,
    required this.items,
  });

  final bool valid;
  final List<String> problems;
  final int? canteenId;
  final int totalPaise;
  final List<ValidatedCartItem> items;

  factory CartValidation.fromJson(Map<String, dynamic> json) {
    final Object? problems = json['problems'];
    final Object? items = json['items'];
    return CartValidation(
      valid: json['valid'] as bool? ?? false,
      problems: problems is List<dynamic>
          ? problems.whereType<String>().toList(growable: false)
          : <String>[],
      canteenId: (json['canteenId'] as num?)?.toInt(),
      totalPaise: (json['totalPaise'] as num?)?.toInt() ?? 0,
      items: items is List<dynamic>
          ? items
              .whereType<Map<String, dynamic>>()
              .map(ValidatedCartItem.fromJson)
              .toList(growable: false)
          : <ValidatedCartItem>[],
    );
  }
}

abstract interface class CartRepository {
  Future<CartValidation> validate(List<CartItem> items);
}
