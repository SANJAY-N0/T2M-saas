import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/widgets/app_snackbar.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/primary_button.dart';
import '../application/auth_providers.dart';

enum _AuthMode { login, register }

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  _AuthMode _mode = _AuthMode.login;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<void> loginState = ref.watch(loginControllerProvider);
    final AsyncValue<void> registerState = ref.watch(registerControllerProvider);
    final bool isLoading = loginState.isLoading || registerState.isLoading;

    ref.listen<AsyncValue<void>>(loginControllerProvider, (_, AsyncValue<void> next) {
      _showErrorIfAny(next);
    });
    ref.listen<AsyncValue<void>>(registerControllerProvider, (_, AsyncValue<void> next) {
      _showErrorIfAny(next);
    });

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const SizedBox(height: AppSpacing.xxl),
                const Icon(Icons.restaurant, size: 64, color: AppColors.primary),
                const SizedBox(height: AppSpacing.l),
                Text(AppConstants.appName, style: Theme.of(context).textTheme.displaySmall),
                const SizedBox(height: AppSpacing.s),
                Text(
                  _mode == _AuthMode.login
                      ? 'Sign in with your college account to order ahead.'
                      : 'Create your student account.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.xl),
                if (_mode == _AuthMode.register) ...<Widget>[
                  AppTextField(
                    label: 'Full name',
                    controller: _nameController,
                    validator: Validators.name,
                    prefixIcon: Icons.person_outline,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: AppSpacing.m),
                ],
                AppTextField(
                  label: 'College email',
                  controller: _emailController,
                  validator: Validators.email,
                  keyboardType: TextInputType.emailAddress,
                  prefixIcon: Icons.email_outlined,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: AppSpacing.m),
                if (_mode == _AuthMode.register) ...<Widget>[
                  AppTextField(
                    label: 'Phone number',
                    controller: _phoneController,
                    validator: Validators.phone,
                    keyboardType: TextInputType.phone,
                    prefixIcon: Icons.phone_outlined,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: AppSpacing.m),
                ],
                AppTextField(
                  label: 'Password',
                  controller: _passwordController,
                  validator: Validators.password,
                  obscureText: _obscurePassword,
                  prefixIcon: Icons.lock_outline,
                  textInputAction: TextInputAction.done,
                  suffixIcon: IconButton(
                    onPressed: () =>
                        setState(() => _obscurePassword = !_obscurePassword),
                    icon: Icon(
                      _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                    ),
                    tooltip: _obscurePassword ? 'Show password' : 'Hide password',
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                PrimaryButton(
                  label: _mode == _AuthMode.login ? 'Sign in' : 'Create account',
                  isLoading: isLoading,
                  onPressed: isLoading ? null : _submit,
                ),
                const SizedBox(height: AppSpacing.l),
                TextButton(
                  onPressed: isLoading
                      ? null
                      : () => setState(() {
                          _mode = _mode == _AuthMode.login
                              ? _AuthMode.register
                              : _AuthMode.login;
                          _formKey.currentState?.reset();
                        }),
                  child: Text(
                    _mode == _AuthMode.login
                        ? 'New here? Create a student account'
                        : 'Already registered? Sign in',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    if (_mode == _AuthMode.login) {
      await ref.read(loginControllerProvider.notifier).signIn(
            email: _emailController.text,
            password: _passwordController.text,
          );
    } else {
      await ref.read(registerControllerProvider.notifier).register(
            name: _nameController.text,
            email: _emailController.text,
            phone: _phoneController.text,
            password: _passwordController.text,
          );
    }
  }

  void _showErrorIfAny(AsyncValue<void> state) {
    final Object? error = state.error;
    if (error != null && mounted) {
      AppSnackbar.show(context, authErrorMessage(error), isError: true);
    }
  }
}
