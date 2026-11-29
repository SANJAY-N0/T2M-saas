import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:student_mobile/core/error/app_exception.dart';
import 'package:student_mobile/core/network/api_client.dart';
import 'package:student_mobile/features/profile/data/api_profile_repository.dart';
import 'package:student_mobile/features/profile/domain/student_profile.dart';

class MockApiClient extends Mock implements ApiClient {}

void main() {
  group('StudentProfile.fromJson', () {
    test('maps the existing /auth/me response', () {
      final StudentProfile profile = StudentProfile.fromJson(<String, dynamic>{
        'user': <String, dynamic>{
          'id': 3,
          'role': 'student',
          'name': 'Test Student1',
          'email': 'stud1@campus.test',
          'campus_id': 1,
        },
      });

      expect(profile.id, 3);
      expect(profile.name, 'Test Student1');
      expect(profile.campusId, 1);
      expect(profile.initials, 'TS');
    });

    test('leaves unavailable backend fields null instead of inventing values', () {
      final StudentProfile profile = StudentProfile.fromJson(<String, dynamic>{
        'user': <String, dynamic>{
          'id': 3,
          'name': 'Student',
          'email': 's@c.test',
        },
      });
      expect(profile.studentId, isNull);
      expect(profile.department, isNull);
      expect(profile.phone, isNull);
      expect(profile.photoUrl, isNull);
    });
  });

  group('ApiProfileRepository unimplemented actions', () {
    test('updateProfile reports the missing backend endpoint honestly', () async {
      final ApiProfileRepository repository =
          ApiProfileRepository(MockApiClient());
      expect(
        () => repository.updateProfile(
          const StudentProfileUpdate(name: 'Name', phone: '9876543210'),
        ),
        throwsA(isA<UnimplementedException>()),
      );
    });

    test('changePassword reports the missing backend endpoint honestly', () async {
      final ApiProfileRepository repository =
          ApiProfileRepository(MockApiClient());
      expect(
        () => repository.changePassword(
          currentPassword: 'old',
          newPassword: 'newpassword',
        ),
        throwsA(isA<UnimplementedException>()),
      );
    });
  });
}
