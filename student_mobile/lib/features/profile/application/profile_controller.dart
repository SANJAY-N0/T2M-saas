import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_providers.dart';
import '../data/api_profile_repository.dart';
import '../domain/profile_repository.dart';
import '../domain/student_profile.dart';

final profileRepositoryProvider = Provider<ProfileRepository>((Ref ref) {
  return ApiProfileRepository(ref.read(apiClientProvider));
});

final profileProvider =
    AsyncNotifierProvider<ProfileController, StudentProfile>(ProfileController.new);

class ProfileController extends AsyncNotifier<StudentProfile> {
  @override
  Future<StudentProfile> build() =>
      ref.read(profileRepositoryProvider).getProfile();

  Future<void> refresh() async => ref.invalidateSelf();
}
