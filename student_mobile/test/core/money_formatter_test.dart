import 'package:flutter_test/flutter_test.dart';
import 'package:student_mobile/core/utils/money_formatter.dart';
import 'package:student_mobile/shared/models/money.dart';

void main() {
  group('MoneyFormatter.inr', () {
    test('formats whole rupees without decimals', () {
      expect(MoneyFormatter.inr(13500), '₹135');
    });

    test('formats paise with two digits', () {
      expect(MoneyFormatter.inr(13550), '₹135.50');
      expect(MoneyFormatter.inr(5), '₹0.05');
    });

    test('formats zero and negative amounts', () {
      expect(MoneyFormatter.inr(0), '₹0');
      expect(MoneyFormatter.inr(-2500), '-₹25');
    });

    test('uses Indian digit grouping for large amounts', () {
      expect(MoneyFormatter.inr(123456700), '₹12,34,567');
    });
  });

  group('Money', () {
    test('adds and multiplies in paise without float math', () {
      const Money meals = Money(6000);
      const Money tea = Money(1500);
      expect((meals * 2 + tea).paise, 13500);
      expect((meals * 2 + tea).formatted, '₹135');
    });

    test('value equality', () {
      expect(const Money(100), const Money(100));
      expect(const Money(100).hashCode, const Money(100).hashCode);
    });
  });
}
