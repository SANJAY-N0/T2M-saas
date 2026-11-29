import 'package:dio/dio.dart';

import '../storage/secure_token_storage.dart';
import 'auth_event_bus.dart';

/// Adds the JWT to every request and reacts centrally to session expiry.
/// A 401 clears the stored token and notifies the auth controller.
class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._tokenStorage, this._eventBus);

  final TokenStorage _tokenStorage;
  final AuthEventBus _eventBus;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final String? token = await _tokenStorage.readToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401) {
      await _tokenStorage.clearToken();
      _eventBus.emit(AuthEvent.unauthorized);
    }
    handler.next(err);
  }
}
