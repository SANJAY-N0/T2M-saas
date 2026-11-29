import 'package:flutter/material.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/coming_soon_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ComingSoonScreen(
      title: 'Home',
      featureName: 'Home dashboard',
      icon: Icons.dashboard_outlined,
    );
  }
}

// Kept as a separate widget so Phase 3 can grow the dashboard incrementally
// without touching routing.
class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key, required this.greeting});

  final String greeting;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.l),
      child: Text(greeting, style: Theme.of(context).textTheme.headlineSmall),
    );
  }
}
