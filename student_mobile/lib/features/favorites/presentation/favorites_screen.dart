import 'package:flutter/material.dart';

import '../../../shared/widgets/coming_soon_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ComingSoonScreen(
      title: 'Favorites',
      featureName: 'Favorite foods',
      icon: Icons.favorite_border,
    );
  }
}
