import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/app_exception.dart';
import '../../../core/providers/core_providers.dart';
import '../data/api_auth_repository.dart';
import '../domain/auth_repository.dart';
import '../domain/auth_user.dart';
import 'auth_controller.dart';

final authRepositoryProvider = Provider<AuthRepository>((Ref ref) {
  return ApiAuthRepository(ref.read(apiClientProvider));
});

/// Form-level async state: loading, success, or a user-safe error message.
class LoginController extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData<void>(null);

  Future<void> signIn({required String email, required String password}) async {
    state = const AsyncLoading<void>();
    state = await AsyncValue.guard(() async {
      final ({AuthUser user, String token}) session =
          await ref.read(authRepositoryProvider).login(
                email: email,
                password: password,
              );
      await ref
          .read(authControllerProvider.notifier)
          .completeSignIn(token: session.token, user: session.user);
    });
  }

  void reset() => state = const AsyncData<void>(null);
}

final loginControllerProvider =
    NotifierProvider<LoginController, AsyncValue<void>>(LoginController.new);

/// Registration uses the same session-completion path as login.
class RegisterController extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData<void>(null);

  Future<void> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    state = const AsyncLoading<void>();
    state = await AsyncValue.guard(() async {
      final ({AuthUser user, String token}) session =
          await ref.read(authRepositoryProvider).register(
                name: name,
                email: email,
                phone: phone,
                password: password,
              );
      await ref
          .read(authControllerProvider.notifier)
          .completeSignIn(token: session.token, user: session.user);
    });
  }
}

final registerControllerProvider =
    NotifierProvider<RegisterController, AsyncValue<void>>(RegisterController.new);

/// Converts an AsyncValue error into a user-safe string for snackbars.
String authErrorMessage(Object error) {
  if (error is AppException) return error.message;
  return 'Unable to sign in. Please try again.';
}
