import 'package:flutter_test/flutter_test.dart';
import 'package:student_mobile/features/canteen/domain/canteen.dart';
import 'package:student_mobile/shared/models/availability.dart';

Canteen canteenFrom(Map<String, dynamic> overrides) {
  return Canteen.fromJson(<String, dynamic>{
    'id': 1,
    'campus_id': 1,
    'name': 'Main Canteen',
    'is_active': true,
    'opens_at': '08:00',
    'closes_at': '20:00',
    'is_open': true,
    'ordering_enabled': true,
    'food_availability': 'available',
    'available_item_count': 17,
    ...overrides,
  });
}

void main() {
  test('maps backend canteen response', () {
    final Canteen canteen = canteenFrom(<String, dynamic>{});
    expect(canteen.name, 'Main Canteen');
    expect(canteen.hours, '08:00 – 20:00');
    expect(canteen.isOpen, isTrue);
    expect(canteen.canOrder, isTrue);
    expect(canteen.availability, Availability.available);
  });

  test('closed canteen cannot order even with food available', () {
    final Canteen canteen = canteenFrom(<String, dynamic>{
      'is_open': false,
      'ordering_enabled': false,
    });
    expect(canteen.isOpen, isFalse);
    expect(canteen.canOrder, isFalse);
  });

  test('null prep time is reported honestly', () {
    expect(canteenFrom(<String, dynamic>{}).estimatedPrepMinutes, isNull);
  });
}
