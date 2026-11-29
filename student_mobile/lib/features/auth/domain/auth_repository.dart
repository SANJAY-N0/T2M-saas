import 'auth_user.dart';

/// Repository contract — the data layer implements it, application code only
/// depends on this abstraction.
abstract interface class AuthRepository {
  Future<({AuthUser user, String token})> login({
    required String email,
    required String password,
  });

  Future<AuthUser> currentUser();

  Future<({AuthUser user, String token})> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  });
}
