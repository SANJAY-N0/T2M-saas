import 'package:flutter/material.dart';

import 'empty_state.dart';

/// Honest placeholder used only in Phase 1 so the shell and routing can be
/// verified. Feature phases replace each usage with real screens.
class ComingSoonScreen extends StatelessWidget {
  const ComingSoonScreen({
    super.key,
    required this.title,
    required this.featureName,
    required this.icon,
  });

  final String title;
  final String featureName;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title), centerTitle: false),
      body: EmptyState(
        icon: icon,
        title: '$featureName is coming next',
        message: 'This screen is scaffolded in Phase 1 and implemented in a later phase.',
      ),
    );
  }
}
