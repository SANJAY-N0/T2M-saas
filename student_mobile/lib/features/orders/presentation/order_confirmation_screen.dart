import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/error/app_exception.dart';
import '../../../core/router/route_paths.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../shared/models/money.dart';
import '../../../shared/models/order_status.dart';
import '../../../shared/widgets/app_snackbar.dart';
import '../../../shared/widgets/error_state.dart';
import '../../../shared/widgets/loading_state.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/secondary_button.dart';
import '../../checkout/application/checkout_controller.dart';
import '../application/order_controller.dart';
import '../domain/order.dart';

class OrderConfirmationScreen extends ConsumerStatefulWidget {
  const OrderConfirmationScreen({super.key, required this.orderId});

  final String orderId;

  @override
  ConsumerState<OrderConfirmationScreen> createState() => _OrderConfirmationScreenState();
}

class _OrderConfirmationScreenState extends ConsumerState<OrderConfirmationScreen> {
  bool _checkingPayment = false;

  @override
  Widget build(BuildContext context) {
    final int? id = int.tryParse(widget.orderId);
    if (id == null) {
      return const Scaffold(body: Center(child: Text('Invalid order.')));
    }

    final AsyncValue<Order> order = ref.watch(orderProvider(id));
    return Scaffold(
      appBar: AppBar(title: const Text('Order confirmed')),
      body: order.when(
        loading: () => const Padding(
          padding: EdgeInsets.all(AppSpacing.l),
          child: LoadingState(items: 3, withImage: false),
        ),
        error: (Object error, StackTrace stack) => ErrorState(
          title: 'Unable to load order',
          message: error is AppException ? error.message : 'Please try again.',
          onRetry: () => ref.invalidate(orderProvider(id)),
        ),
        data: (Order data) => _ConfirmationBody(order: data, state: this),
      ),
    );
  }

  Future<void> pay(Order order) async {
    try {
      final session = await ref.read(paymentRepositoryProvider).create(order.id);
      if (session.sessionId.isEmpty) {
        throw const ServerException('Payment session could not be created.');
      }
      final Uri url = Uri.parse(session.checkoutUrl);
      if (!await launchUrl(url, mode: LaunchMode.externalApplication) && mounted) {
        AppSnackbar.show(context, 'Could not open the payment page.', isError: true);
      }
    } on AppException catch (error) {
      if (mounted) AppSnackbar.show(context, error.message, isError: true);
    }
  }

  Future<void> verifyPayment(Order order) async {
    setState(() => _checkingPayment = true);
    try {
      final String status =
          await ref.read(paymentRepositoryProvider).status(order.id);
      ref.invalidate(orderProvider(order.id));
      if (mounted) {
        AppSnackbar.show(
          context,
          status == 'PAID' ? 'Payment confirmed.' : 'Payment is still pending.',
          isError: status != 'PAID',
        );
      }
    } on AppException catch (error) {
      if (mounted) AppSnackbar.show(context, error.message, isError: true);
    } finally {
      if (mounted) setState(() => _checkingPayment = false);
    }
  }
}

class _ConfirmationBody extends StatelessWidget {
  const _ConfirmationBody({required this.order, required this.state});

  final Order order;
  final _OrderConfirmationScreenState state;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.l),
      children: <Widget>[
        Card(
          color: AppColors.primary.withValues(alpha: 0.08),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              children: <Widget>[
                const Icon(Icons.check_circle, size: 48, color: AppColors.primary),
                const SizedBox(height: AppSpacing.m),
                Text('Order Confirmed', style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: AppSpacing.xl),
                Text('PICKUP TOKEN', style: Theme.of(context).textTheme.labelSmall),
                const SizedBox(height: AppSpacing.s),
                Semantics(
                  label: 'Pickup token ${order.tokenDisplay}',
                  child: Text(
                    order.tokenDisplay,
                    style: Theme.of(context).textTheme.displaySmall?.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 6,
                        ),
                  ),
                ),
                const SizedBox(height: AppSpacing.m),
                Text(
                  'Show this token at the canteen counter.',
                  style: Theme.of(context).textTheme.bodySmall,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.l),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.l),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                _Row(label: 'Order ID', value: order.orderIdDisplay),
                _Row(label: 'Date', value: DateFormatter.dateTime(order.placedAt)),
                _Row(label: 'Status', value: order.status.label),
                _Row(label: 'Total', value: Money(order.totalPaise).formatted),
                _Row(
                  label: 'Payment',
                  value: order.isPaid ? 'PAID' : 'PENDING',
                ),
                _Row(
                  label: 'Estimated ready',
                  value: 'Preparation time not provided yet',
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.l),
        if (!order.isPaid) ...<Widget>[
          PrimaryButton(
            label: 'Pay ${Money(order.totalPaise).formatted}',
            icon: Icons.payment,
            onPressed: () => state.pay(order),
          ),
          const SizedBox(height: AppSpacing.s),
          SecondaryButton(
            label: state._checkingPayment ? 'Checking…' : "I've completed payment",
            expanded: true,
            onPressed: state._checkingPayment ? null : () => state.verifyPayment(order),
          ),
          const SizedBox(height: AppSpacing.s),
          Text(
            'Payment is confirmed by the server after the gateway webhook — '
            'not by returning to this screen.',
            style: Theme.of(context).textTheme.labelSmall,
            textAlign: TextAlign.center,
          ),
        ],
        const SizedBox(height: AppSpacing.l),
        OutlinedButton.icon(
          onPressed: () => context.push(RoutePaths.orderTracking('${order.id}')),
          icon: const Icon(Icons.local_shipping_outlined),
          label: const Text('Track Order'),
        ),
        const SizedBox(height: AppSpacing.xl),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Text(label, style: Theme.of(context).textTheme.bodySmall),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}
