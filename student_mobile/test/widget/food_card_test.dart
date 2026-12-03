import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:student_mobile/features/menu/domain/food_item.dart';
import 'package:student_mobile/shared/widgets/food_card.dart';

FoodItem buildFood({bool available = true, int stock = 50}) => FoodItem(
      id: 1,
      canteenId: 1,
      name: 'Veg Meals',
      description: 'Rice, roti, dal',
      pricePaise: 6000,
      category: 'Lunch',
      isVeg: true,
      isAvailable: available,
      stockQty: stock,
    );

void main() {
  testWidgets('FoodCard shows name, price and availability label',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: FoodCard(food: buildFood()))),
    );

    expect(find.text('Veg Meals'), findsOneWidget);
    expect(find.text('₹60'), findsOneWidget);
    expect(find.text('Available'), findsOneWidget);
  });

  testWidgets('FoodCard reports out-of-stock state', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: FoodCard(food: buildFood(stock: 0))),
      ),
    );

    expect(find.text('Out of stock'), findsOneWidget);
  });

  testWidgets('FoodCard invokes tap callback', (WidgetTester tester) async {
    bool tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FoodCard(food: buildFood(), onTap: () => tapped = true),
        ),
      ),
    );

    await tester.tap(find.text('Veg Meals'));
    expect(tapped, isTrue);
  });
}
