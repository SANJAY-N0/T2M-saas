import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/error/app_exception.dart';
import '../../../core/router/route_paths.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/app_snackbar.dart';
import '../../../shared/widgets/confirmation_dialog.dart';
import '../../../shared/widgets/error_state.dart';
import '../../../shared/widgets/loading_state.dart';
import '../../auth/application/auth_controller.dart';
import '../application/profile_controller.dart';
import '../domain/student_profile.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<StudentProfile> profile = ref.watch(profileProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: profile.when(
        loading: () => const Padding(
          padding: EdgeInsets.all(AppSpacing.l),
          child: LoadingState(items: 5, withImage: false),
        ),
        error: (Object error, StackTrace stack) => ErrorState(
          title: 'Unable to load profile',
          message: error is AppException ? error.message : 'Please try again.',
          onRetry: () => ref.read(profileProvider.notifier).refresh(),
        ),
        data: (StudentProfile data) => _ProfileBody(profile: data),
      ),
    );
  }
}

class _ProfileBody extends ConsumerWidget {
  const _ProfileBody({required this.profile});

  final StudentProfile profile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return RefreshIndicator(
      onRefresh: () => ref.read(profileProvider.notifier).refresh(),
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.l),
        children: <Widget>[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.l),
              child: Row(
                children: <Widget>[
                  CircleAvatar(
                    radius: 32,
                    backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                    child: Text(
                      profile.initials,
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(color: AppColors.primary),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.l),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(profile.name, style: Theme.of(context).textTheme.titleLarge),
                        const SizedBox(height: AppSpacing.xs),
                        Text(profile.email, style: Theme.of(context).textTheme.bodySmall),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.l),
          Card(
            child: Column(
              children: <Widget>[
                _InfoTile(icon: Icons.badge_outlined, label: 'Student ID', value: profile.studentId),
                _InfoTile(icon: Icons.school_outlined, label: 'Department', value: profile.department),
                _InfoTile(icon: Icons.calendar_today_outlined, label: 'Year', value: profile.year),
                _InfoTile(icon: Icons.groups_outlined, label: 'Section', value: profile.section),
                _InfoTile(icon: Icons.phone_outlined, label: 'Phone', value: profile.phone),
                _InfoTile(
                  icon: Icons.domain_outlined,
                  label: 'Campus ID',
                  value: profile.campusId?.toString(),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.l),
          Card(
            child: Column(
              children: <Widget>[
                _ActionTile(
                  icon: Icons.edit_outlined,
                  label: 'Edit profile',
                  onTap: () => context.push(RoutePaths.profileEdit),
                ),
                _ActionTile(
                  icon: Icons.lock_outline,
                  label: 'Change password',
                  onTap: () => context.push(RoutePaths.changePassword),
                ),
                _ActionTile(
                  icon: Icons.settings_outlined,
                  label: 'Settings',
                  onTap: () => context.push(RoutePaths.settings),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.l),
          OutlinedButton.icon(
            onPressed: () async {
              final bool? confirmed = await showConfirmationDialog(
                context: context,
                title: 'Sign out?',
                message: 'You will need to sign in again to place orders.',
                confirmLabel: 'Sign out',
                isDestructive: true,
              );
              if (confirmed == true && context.mounted) {
                await ref.read(authControllerProvider.notifier).signOut();
                if (context.mounted) {
                  AppSnackbar.show(context, 'Signed out successfully');
                }
              }
            },
            icon: const Icon(Icons.logout),
            label: const Text('Sign out'),
          ),
          const SizedBox(height: AppSpacing.xl),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, size: 20),
      title: Text(label, style: Theme.of(context).textTheme.bodySmall),
      trailing: Text(
        value ?? '—',
        style: Theme.of(context).textTheme.bodyMedium,
        overflow: TextOverflow.ellipsis,
      ),
      dense: true,
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: ListTile(leading: Icon(icon, size: 20), title: Text(label), onTap: onTap),
    );
  }
}
