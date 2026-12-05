import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/error/app_exception.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/utils/money_formatter.dart';
import '../../../shared/models/order_status.dart';
import '../../../shared/widgets/error_state.dart';
import '../../../shared/widgets/loading_state.dart';
import '../../../shared/widgets/primary_button.dart';
import '../application/order_controller.dart';
import '../domain/receipt.dart';

class ReceiptScreen extends ConsumerWidget {
  const ReceiptScreen({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final int? id = int.tryParse(orderId);
    if (id == null) {
      return const Scaffold(body: Center(child: Text('Invalid order.')));
    }
    final AsyncValue<Receipt> receipt = ref.watch(receiptProvider(id));

    return Scaffold(
      appBar: AppBar(title: const Text('Digital receipt')),
      body: receipt.when(
        loading: () => const Padding(
          padding: EdgeInsets.all(AppSpacing.l),
          child: LoadingState(items: 5, withImage: false),
        ),
        error: (Object error, StackTrace stack) => ErrorState(
          title: 'Unable to load receipt',
          message: error is AppException ? error.message : 'Please try again.',
          onRetry: () => ref.invalidate(receiptProvider(id)),
        ),
        data: (Receipt data) => _ReceiptBody(receipt: data),
      ),
    );
  }
}

class _ReceiptBody extends StatelessWidget {
  const _ReceiptBody({required this.receipt});

  final Receipt receipt;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.l),
      children: <Widget>[
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              children: <Widget>[
                Text(
                  'TimeToMeal',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: AppSpacing.s),
                Text(
                  'Digital Receipt',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: AppSpacing.l),
                const Divider(),
                _ReceiptRow(label: 'Order ID', value: receipt.orderIdDisplay),
                _ReceiptRow(label: 'Canteen', value: receipt.canteenName),
                _ReceiptRow(label: 'Student', value: receipt.studentName),
                _ReceiptRow(label: 'Date', value: DateFormatter.dateTime(receipt.placedAt)),
                const Divider(),
                for (final item in receipt.items)
                  _ReceiptRow(
                    label: '${item.name} × ${item.qty}',
                    value: MoneyFormatter.inr(item.lineTotalPaise),
                  ),
                const Divider(),
                _ReceiptRow(
                  label: 'Total',
                  value: MoneyFormatter.inr(receipt.totalPaise),
                  bold: true,
                ),
                _ReceiptRow(label: 'Pickup token', value: receipt.tokenNo.toString().padLeft(3, '0')),
                _ReceiptRow(label: 'Status', value: receipt.status.label),
                _ReceiptRow(label: 'Payment', value: receipt.paymentStatus),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.l),
        PrimaryButton(
          label: 'Share receipt',
          icon: Icons.share,
          onPressed: () => SharePlus.instance.share(
                ShareParams(text: _asText(receipt), subject: 'TimeToMeal receipt'),
              ),
        ),
        const SizedBox(height: AppSpacing.s),
        Text(
          'PDF export can be added behind a ReceiptExporter without changing this screen.',
          style: Theme.of(context).textTheme.labelSmall,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  String _asText(Receipt r) {
    final StringBuffer buffer = StringBuffer()
      ..writeln('TimeToMeal')
      ..writeln('Order ID: ${r.orderIdDisplay}')
      ..writeln('Canteen: ${r.canteenName}')
      ..writeln('Date: ${DateFormatter.dateTime(r.placedAt)}')
      ..writeln('Items:');
    for (final item in r.items) {
      buffer.writeln('${item.name} x${item.qty}  ${MoneyFormatter.inr(item.lineTotalPaise)}');
    }
    buffer
      ..writeln('Total: ${MoneyFormatter.inr(r.totalPaise)}')
      ..writeln('Pickup Token: ${r.tokenNo.toString().padLeft(3, '0')}')
      ..writeln('Status: ${r.status.label}');
    return buffer.toString();
  }
}

class _ReceiptRow extends StatelessWidget {
  const _ReceiptRow({required this.label, required this.value, this.bold = false});

  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final TextStyle? style = bold ? Theme.of(context).textTheme.titleMedium : null;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Expanded(child: Text(label, style: style)),
          Text(value, style: style, textAlign: TextAlign.end),
        ],
      ),
    );
  }
}
