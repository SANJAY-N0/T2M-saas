import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/empty_state.dart';

/// Phase 1 placeholder: proves the auth guard and themed shell work.
/// Phase 2 replaces this with the real college-email/password form.
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              const Icon(Icons.restaurant, size: 72, color: AppColors.primary),
              const SizedBox(height: AppSpacing.l),
              Text(AppConstants.appName, style: Theme.of(context).textTheme.displaySmall),
              const SizedBox(height: AppSpacing.s),
              Text(
                'Order ahead. Skip the queue.',
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xxxl),
              const EmptyState(
                icon: Icons.login_outlined,
                title: 'Sign-in form arrives in Phase 2',
                message: 'This screen is a themed placeholder for the foundation phase.',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
