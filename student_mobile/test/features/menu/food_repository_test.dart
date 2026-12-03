import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:student_mobile/core/error/app_exception.dart';
import 'package:student_mobile/core/network/api_client.dart';
import 'package:student_mobile/features/menu/data/api_food_repository.dart';
import 'package:student_mobile/features/menu/domain/food_item.dart';

class MockApiClient extends Mock implements ApiClient {}

void main() {
  late MockApiClient api;
  late ApiFoodRepository repository;

  setUp(() {
    api = MockApiClient();
    repository = ApiFoodRepository(api);
  });

  const Map<String, dynamic> rawItem = <String, dynamic>{
    'id': 4,
    'canteen_id': 1,
    'name': 'Tea',
    'description': '',
    'price_paise': 1500,
    'category': 'Beverages',
    'is_veg': true,
    'is_available': true,
    'stock_qty': 40,
  };

  test('menu uses the existing /menu/:canteenId route', () async {
    when(() => api.getJson('/menu/3', queryParameters: any(named: 'queryParameters')))
        .thenAnswer((_) async => <String, dynamic>{'items': <dynamic>[rawItem]});

    final List<FoodItem> items = await repository.menu(3);

    expect(items.single.name, 'Tea');
    verify(() => api.getJson('/menu/3', queryParameters: null)).called(1);
  });

  test('detail maps a missing item to NotFoundException', () async {
    when(() => api.getJson('/foods/99', queryParameters: any(named: 'queryParameters')))
        .thenAnswer((_) async => <String, dynamic>{});

    expect(() => repository.detail(99), throwsA(isA<NotFoundException>()));
  });

  test('search encodes category and query in the path', () async {
    when(() => api.getJson(
          any(that: startsWithPath('/foods?')),
          queryParameters: any(named: 'queryParameters'),
        )).thenAnswer((_) async => <String, dynamic>{'items': <dynamic>[rawItem]});

    await repository.search(canteenId: 1, category: 'Lunch', query: 'chicken biryani');

    verify(() => api.getJson(
          '/foods?canteenId=1&category=Lunch&q=chicken%20biryani',
          queryParameters: null,
        )).called(1);
  });

  test('categories maps counts', () async {
    when(() => api.getJson('/categories?canteenId=1', queryParameters: any(named: 'queryParameters')))
        .thenAnswer((_) async => <String, dynamic>{
              'categories': <dynamic>[
                <String, dynamic>{'name': 'Lunch', 'itemCount': 5},
              ],
            });

    final List<CategoryInfo> categories = await repository.categories(1);
    expect(categories.single.name, 'Lunch');
    expect(categories.single.itemCount, 5);
  });
}

Matcher startsWithPath(String prefix) => predicate<String>(
      (String value) => value.startsWith(prefix),
      'starts with "$prefix"',
    );
