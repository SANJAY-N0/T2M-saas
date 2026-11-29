import 'package:intl/intl.dart';

/// All money in the app is integer paise (matching the backend).
/// Formatting happens here only — never in models or widgets directly.
abstract final class MoneyFormatter {
  static final NumberFormat _grouping = NumberFormat('#,##,##0', 'en_IN');

  static String inr(int paise) {
    final int whole = paise.abs() ~/ 100;
    final int fraction = paise.abs() % 100;
    final String prefix = paise < 0 ? '-' : '';
    final String rupees = _grouping.format(whole);
    if (fraction == 0) return '$prefix₹$rupees';
    return '$prefix₹$rupees.${fraction.toString().padLeft(2, '0')}';
  }
}
