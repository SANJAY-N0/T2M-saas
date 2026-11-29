import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/error/app_exception.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/widgets/app_snackbar.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/error_state.dart';
import '../../../shared/widgets/loading_state.dart';
import '../../../shared/widgets/primary_button.dart';
import '../application/profile_controller.dart';
import '../domain/student_profile.dart';

class EditProfileScreen extends ConsumerWidget {
  const EditProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit profile')),
      body: ref.watch(profileProvider).when(
            loading: () => const Padding(
              padding: EdgeInsets.all(AppSpacing.l),
              child: LoadingState(items: 4, withImage: false),
            ),
            error: (Object error, StackTrace stack) => ErrorState(
              title: 'Unable to load profile',
              message: error is AppException ? error.message : 'Please try again.',
              onRetry: () => ref.read(profileProvider.notifier).refresh(),
            ),
            data: (StudentProfile profile) => _EditProfileForm(profile: profile),
          ),
    );
  }
}

class _EditProfileForm extends ConsumerStatefulWidget {
  const _EditProfileForm({required this.profile});

  final StudentProfile profile;

  @override
  ConsumerState<_EditProfileForm> createState() => _EditProfileFormState();
}

class _EditProfileFormState extends ConsumerState<_EditProfileForm> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _phone;
  late final TextEditingController _studentId;
  late final TextEditingController _department;
  late final TextEditingController _year;
  late final TextEditingController _section;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.profile.name);
    _phone = TextEditingController(text: widget.profile.phone ?? '');
    _studentId = TextEditingController(text: widget.profile.studentId ?? '');
    _department = TextEditingController(text: widget.profile.department ?? '');
    _year = TextEditingController(text: widget.profile.year ?? '');
    _section = TextEditingController(text: widget.profile.section ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _studentId.dispose();
    _department.dispose();
    _year.dispose();
    _section.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.l),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(AppSpacing.m),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Profile fields are read-only until the server endpoint is deployed. '
                'Your details are shown exactly as the backend provides them.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
            const SizedBox(height: AppSpacing.l),
            AppTextField(label: 'Full name', controller: _name, validator: Validators.name),
            const SizedBox(height: AppSpacing.m),
            AppTextField(
              label: 'Phone number',
              controller: _phone,
              validator: Validators.phone,
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: AppSpacing.m),
            AppTextField(label: 'Student ID', controller: _studentId, enabled: false),
            const SizedBox(height: AppSpacing.m),
            AppTextField(label: 'Department', controller: _department, enabled: false),
            const SizedBox(height: AppSpacing.m),
            AppTextField(label: 'Year', controller: _year, enabled: false),
            const SizedBox(height: AppSpacing.m),
            AppTextField(label: 'Section', controller: _section, enabled: false),
            const SizedBox(height: AppSpacing.xl),
            PrimaryButton(
              label: 'Save changes',
              onPressed: () async {
                if (!_formKey.currentState!.validate()) return;
                try {
                  await ref.read(profileRepositoryProvider).updateProfile(
                        StudentProfileUpdate(
                          name: _name.text,
                          phone: _phone.text,
                          studentId: _studentId.text.isEmpty ? null : _studentId.text,
                          department: _department.text.isEmpty ? null : _department.text,
                          year: _year.text.isEmpty ? null : _year.text,
                          section: _section.text.isEmpty ? null : _section.text,
                        ),
                      );
                } on AppException catch (error) {
                  if (context.mounted) {
                    AppSnackbar.show(context, error.message, isError: true);
                  }
                }
              },
            ),
            const SizedBox(height: AppSpacing.s),
            TextButton(
              onPressed: () => context.pop(),
              child: const Text('Back'),
            ),
          ],
        ),
      ),
    );
  }
}
