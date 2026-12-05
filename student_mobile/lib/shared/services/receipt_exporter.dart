import 'package:share_plus/share_plus.dart';

import '../../core/utils/date_formatter.dart';
import '../../core/utils/money_formatter.dart';
import '../../features/orders/domain/receipt.dart';
import '../models/order_status.dart';

/// Interface so PDF/file export can be added later without touching the UI.
abstract interface class ReceiptExporter {
  Future<void> export(Receipt receipt);
}

class ShareReceiptExporter implements ReceiptExporter {
  const ShareReceiptExporter();

  @override
  Future<void> export(Receipt receipt) => SharePlus.instance.share(
        ShareParams(text: receiptAsText(receipt), subject: 'TimeToMeal receipt'),
      );

  String receiptAsText(Receipt r) {
    final StringBuffer buffer = StringBuffer()
      ..writeln('TimeToMeal')
      ..writeln('Order ID: ${r.orderIdDisplay}')
      ..writeln('Canteen: ${r.canteenName}')
      ..writeln('Date: ${DateFormatter.dateTime(r.placedAt)}')
      ..writeln('Items:');
    for (final ReceiptItem item in r.items) {
      buffer.writeln('${item.name} x${item.qty}  ${MoneyFormatter.inr(item.lineTotalPaise)}');
    }
    buffer
      ..writeln('Total: ${MoneyFormatter.inr(r.totalPaise)}')
      ..writeln('Pickup Token: ${r.tokenNo.toString().padLeft(3, '0')}')
      ..writeln('Status: ${r.status.label}');
    return buffer.toString();
  }
}
