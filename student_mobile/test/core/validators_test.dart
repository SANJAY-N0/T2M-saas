import 'package:flutter_test/flutter_test.dart';
import 'package:student_mobile/core/utils/validators.dart';

void main() {
  group('Validators.email', () {
    test('accepts a valid college-style email', () {
      expect(Validators.email('student@college.edu'), isNull);
    });

    test('rejects empty and malformed values', () {
      expect(Validators.email(''), isNotNull);
      expect(Validators.email('student-at-college'), isNotNull);
    });
  });

  group('Validators.phone', () {
    test('accepts exactly 10 digits', () {
      expect(Validators.phone('9876543210'), isNull);
    });

    test('rejects shorter or non-numeric values', () {
      expect(Validators.phone('12345'), isNotNull);
      expect(Validators.phone('abcdefghij'), isNotNull);
    });
  });

  group('Validators.password', () {
    test('requires at least 8 characters', () {
      expect(Validators.password('short'), isNotNull);
      expect(Validators.password('longenough'), isNull);
    });
  });

  group('Validators.quantity', () {
    test('enforces backend limits of 1-10', () {
      expect(Validators.quantity(0), isNotNull);
      expect(Validators.quantity(11), isNotNull);
      expect(Validators.quantity(1), isNull);
      expect(Validators.quantity(10), isNull);
    });
  });
}
