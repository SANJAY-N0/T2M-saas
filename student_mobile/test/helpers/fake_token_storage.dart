import 'package:student_mobile/core/storage/secure_token_storage.dart';

/// In-memory token storage for tests — no platform channels involved.
class FakeTokenStorage implements TokenStorage {
  String? value;

  @override
  Future<String?> readToken() async => value;

  @override
  Future<void> saveToken(String token) async => value = token;

  @override
  Future<void> clearToken() async => value = null;
}
