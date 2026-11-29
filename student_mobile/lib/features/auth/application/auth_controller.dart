import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/auth_event_bus.dart';
import '../../../core/providers/core_providers.dart';
import '../domain/auth_state.dart';

/// Owns authentication state. UI never reads/writes tokens directly.
///
/// Phase 1: restores from stored token only. Phase 2 will validate the token
/// against `GET /auth/me` and implement real login/logout on this same API.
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

  Future<void> restoreSession() async {
    final String? token = await ref.read(tokenStorageProvider).readToken();
    if (token == null || token.isEmpty) {
      state = AuthState.unauthenticated;
      return;
    }
    // Phase 2 replaces this with a /auth/me round-trip.
    state = AuthState.unauthenticated;
  }

  Future<void> signIn({
    required String token,
    required String userId,
    String? userName,
  }) async {
    await ref.read(tokenStorageProvider).saveToken(token);
    state = AuthState.authenticated(userId: userId, userName: userName);
  }

  Future<void> signOut() async {
    await ref.read(tokenStorageProvider).clearToken();
    state = AuthState.unauthenticated;
  }
}

final authControllerProvider =
    NotifierProvider<AuthController, AuthState>(AuthController.new);
