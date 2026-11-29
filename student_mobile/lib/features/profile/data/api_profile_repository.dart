import '../../../core/error/app_exception.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../domain/profile_repository.dart';
import '../domain/student_profile.dart';

class ApiProfileRepository implements ProfileRepository {
  const ApiProfileRepository(this._api);

  final ApiClient _api;

  @override
  Future<StudentProfile> getProfile() async {
    final Map<String, dynamic> json = await _api.getJson(ApiEndpoints.me);
    return StudentProfile.fromJson(json);
  }

  @override
  Future<StudentProfile> updateProfile(StudentProfileUpdate data) {
    // TODO(backend): PATCH /api/students/me — endpoint not deployed yet.
    throw const UnimplementedException(
      'Editing your profile will be available once the server endpoint is deployed.',
    );
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) {
    // TODO(backend): POST /api/students/change-password — not deployed yet.
    throw const UnimplementedException(
      'Changing your password will be available once the server endpoint is deployed.',
    );
  }
}
