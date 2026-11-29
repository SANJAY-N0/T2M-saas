import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/app_exception.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/widgets/app_snackbar.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/primary_button.dart';
import '../application/profile_controller.dart';

class ChangePasswordScreen extends ConsumerStatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  ConsumerState<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends ConsumerState<ChangePasswordScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _current = TextEditingController();
  final TextEditingController _next = TextEditingController();
  final TextEditingController _confirm = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _confirm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Change password')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.l),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                'Use at least 8 characters. The server verifies your current password.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: AppSpacing.l),
              AppTextField(
                label: 'Current password',
                controller: _current,
                validator: Validators.required,
                obscureText: _obscure,
              ),
              const SizedBox(height: AppSpacing.m),
              AppTextField(
                label: 'New password',
                controller: _next,
                validator: Validators.password,
                obscureText: _obscure,
                suffixIcon: IconButton(
                  onPressed: () => setState(() => _obscure = !_obscure),
                  icon: Icon(
                    _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                  ),
                  tooltip: _obscure ? 'Show passwords' : 'Hide passwords',
                ),
              ),
              const SizedBox(height: AppSpacing.m),
              AppTextField(
                label: 'Confirm new password',
                controller: _confirm,
                obscureText: _obscure,
                validator: (String? value) {
                  final String? requiredError = Validators.required(value, label: 'Confirmation');
                  if (requiredError != null) return requiredError;
                  if (value != _next.text) return 'Passwords do not match';
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.xl),
              PrimaryButton(
                label: 'Update password',
                onPressed: () async {
                  if (!_formKey.currentState!.validate()) return;
                  try {
                    await ref.read(profileRepositoryProvider).changePassword(
                          currentPassword: _current.text,
                          newPassword: _next.text,
                        );
                  } on AppException catch (error) {
                    if (context.mounted) {
                      AppSnackbar.show(context, error.message, isError: true);
                    }
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
