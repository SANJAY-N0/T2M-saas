import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/app_snackbar.dart';
import '../../../shared/widgets/confirmation_dialog.dart';
import '../../auth/application/auth_controller.dart';
import '../application/theme_controller.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeMode themeMode = ref.watch(themeModeProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.l),
        children: <Widget>[
          Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.l,
                    AppSpacing.m,
                    AppSpacing.l,
                    AppSpacing.s,
                  ),
                  child: Text('Appearance', style: Theme.of(context).textTheme.titleSmall),
                ),
                RadioGroup<ThemeMode>(
                  groupValue: themeMode,
                  onChanged: (ThemeMode? value) {
                    if (value != null) {
                      ref.read(themeModeProvider.notifier).setThemeMode(value);
                    }
                  },
                  child: Column(
                    children: <Widget>[
                      for (final ThemeMode mode in ThemeMode.values)
                        RadioListTile<ThemeMode>(
                          value: mode,
                          title: Text(_themeLabel(mode)),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.l),
          Card(
            child: Column(
              children: <Widget>[
                _SettingsTile(
                  icon: Icons.notifications_none,
                  label: 'Notifications',
                  onTap: () => AppSnackbar.show(context, 'Notification settings arrive in Phase 5'),
                ),
                _SettingsTile(
                  icon: Icons.language_outlined,
                  label: 'Language',
                  onTap: () => AppSnackbar.show(context, 'Language selection arrives later'),
                ),
                _SettingsTile(
                  icon: Icons.privacy_tip_outlined,
                  label: 'Privacy',
                  onTap: () => AppSnackbar.show(context, 'Privacy screen arrives later'),
                ),
                _SettingsTile(
                  icon: Icons.help_outline,
                  label: 'Help & support',
                  onTap: () => AppSnackbar.show(context, 'Help & support arrives later'),
                ),
                _SettingsTile(
                  icon: Icons.info_outline,
                  label: 'About TimeToMeal',
                  onTap: () => AppSnackbar.show(context, 'Order ahead. Skip the queue.'),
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
              if (confirmed == true) {
                await ref.read(authControllerProvider.notifier).signOut();
              }
            },
            icon: const Icon(Icons.logout),
            label: const Text('Sign out'),
          ),
        ],
      ),
    );
  }

  String _themeLabel(ThemeMode mode) => switch (mode) {
        ThemeMode.system => 'System',
        ThemeMode.light => 'Light',
        ThemeMode.dark => 'Dark',
      };
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({required this.icon, required this.label, required this.onTap});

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
