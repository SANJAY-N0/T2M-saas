import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/app_exception.dart';
import '../../../core/network/auth_event_bus.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/storage/secure_token_storage.dart';
import '../domain/auth_state.dart';
import '../domain/auth_user.dart';
import 'auth_providers.dart';

/// Owns the session. UI never reads/writes tokens directly.
class AuthController extends Notifier<AuthState> {
  late final StreamSubscription<AuthEvent> _subscription;

  @override
  AuthState build() {
    final AuthEventBus bus = ref.read(authEventBusProvider);
    _subscription = bus.stream.listen((AuthEvent event) {
      if (event == AuthEvent.unauthorized) {
        state = AuthState.unauthenticated;
      }
    });
    ref.onDispose(_subscription.cancel);
    return AuthState.unknown;
  }

  /// Boot restore: token from secure storage, then validate with `/auth/me`.
  Future<void> restoreSession() async {
    final TokenStorage storage = ref.read(tokenStorageProvider);
    final String? token = await storage.readToken();
    if (token == null || token.isEmpty) {
      state = AuthState.unauthenticated;
      return;
    }

    try {
      final AuthUser user = await ref.read(authRepositoryProvider).currentUser();
      state = AuthState.authenticated(user);
    } on UnauthorizedException catch (_) {
      await storage.clearToken();
      state = AuthState.unauthenticated;
    } on NetworkException catch (_) {
      // Do not log a student out because of a flaky connection. The next
      // protected request will still be rejected by the backend if invalid.
      state = AuthState.authenticatedOffline;
    } on AppException catch (_) {
      await storage.clearToken();
      state = AuthState.unauthenticated;
    }
  }

  /// Called by LoginController/RegisterController after a successful response.
  Future<void> completeSignIn({
    required String token,
    required AuthUser user,
  }) async {
    await ref.read(tokenStorageProvider).saveToken(token);
    state = AuthState.authenticated(user);
  }

  Future<void> signOut() async {
    await ref.read(tokenStorageProvider).clearToken();
    state = AuthState.unauthenticated;
  }
}

final authControllerProvider =
    NotifierProvider<AuthController, AuthState>(AuthController.new);
