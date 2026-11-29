import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../constants/api_constants.dart';

/// Abstraction so tests can inject an in-memory fake and no widget ever
/// touches platform storage directly.
abstract interface class TokenStorage {
  Future<String?> readToken();
  Future<void> saveToken(String token);
  Future<void> clearToken();
}

class SecureTokenStorage implements TokenStorage {
  const SecureTokenStorage(this._storage);

  final FlutterSecureStorage _storage;

  @override
  Future<String?> readToken() => _storage.read(key: ApiConstants.tokenStorageKey);

  @override
  Future<void> saveToken(String token) =>
      _storage.write(key: ApiConstants.tokenStorageKey, value: token);

  @override
  Future<void> clearToken() => _storage.delete(key: ApiConstants.tokenStorageKey);
}
