import 'package:flutter/material.dart';

import '../../../shared/widgets/coming_soon_screen.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ComingSoonScreen(
      title: 'Orders',
      featureName: 'Order history and tracking',
      icon: Icons.receipt_long_outlined,
    );
  }
}
