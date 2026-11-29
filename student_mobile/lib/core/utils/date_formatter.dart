import 'package:intl/intl.dart';

abstract final class DateFormatter {
  static String dateTime(DateTime value) =>
      DateFormat('dd MMM yyyy, h:mm a').format(value.toLocal());

  static String date(DateTime value) => DateFormat('dd MMM yyyy').format(value.toLocal());

  static String time(DateTime value) => DateFormat('h:mm a').format(value.toLocal());

  static String relative(DateTime value, {DateTime? now}) {
    final DateTime reference = now ?? DateTime.now();
    final Duration difference = reference.difference(value);
    if (difference.isNegative) return time(value);
    if (difference.inMinutes < 1) return 'Just now';
    if (difference.inMinutes < 60) return '${difference.inMinutes} min ago';
    if (difference.inHours < 24) return '${difference.inHours} h ago';
    if (difference.inDays == 1) return 'Yesterday';
    return date(value);
  }
}
