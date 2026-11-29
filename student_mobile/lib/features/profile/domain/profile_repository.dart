import 'student_profile.dart';

abstract interface class ProfileRepository {
  /// Uses `/auth/me` until `/students/me` is deployed.
  Future<StudentProfile> getProfile();

  Future<StudentProfile> updateProfile(StudentProfileUpdate data);

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  });
}
