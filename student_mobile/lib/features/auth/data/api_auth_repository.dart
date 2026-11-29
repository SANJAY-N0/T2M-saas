import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../domain/auth_repository.dart';
import '../domain/auth_user.dart';

class ApiAuthRepository implements AuthRepository {
  const ApiAuthRepository(this._api);

  final ApiClient _api;

  @override
  Future<({AuthUser user, String token})> login({
    required String email,
    required String password,
  }) async {
    final Map<String, dynamic> json = await _api.postJson(
      ApiEndpoints.login,
      body: <String, dynamic>{'email': email.trim().toLowerCase(), 'password': password},
    );
    return _sessionFrom(json);
  }

  @override
  Future<AuthUser> currentUser() async {
    final Map<String, dynamic> json = await _api.getJson(ApiEndpoints.me);
    final Object? user = json['user'];
    if (user is! Map<String, dynamic>) {
      throw const FormatException('Malformed /auth/me response');
    }
    return AuthUser.fromJson(user);
  }

  @override
  Future<({AuthUser user, String token})> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    final Map<String, dynamic> json = await _api.postJson(
      ApiEndpoints.register,
      body: <String, dynamic>{
        'name': name.trim(),
        'email': email.trim().toLowerCase(),
        'phone': phone.trim(),
        'password': password,
      },
    );
    return _sessionFrom(json);
  }

  ({AuthUser user, String token}) _sessionFrom(Map<String, dynamic> json) {
    final Object? user = json['user'];
    final Object? token = json['token'];
    if (user is! Map<String, dynamic> || token is! String) {
      throw const FormatException('Malformed auth response');
    }
    return (user: AuthUser.fromJson(user), token: token);
  }
}
