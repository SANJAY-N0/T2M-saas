import 'package:flutter/material.dart';

import '../../../shared/widgets/coming_soon_screen.dart';

class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ComingSoonScreen(
      title: 'Explore',
      featureName: 'Menu and search',
      icon: Icons.explore_outlined,
    );
  }
}
