/// Session state. `unknown` means restore is still in progress — the router
/// must not redirect while it is unknown.
enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthState {
  const AuthState(this.status, {this.userId, this.userName});

  final AuthStatus status;
  final String? userId;
  final String? userName;

  static const AuthState unknown = AuthState(AuthStatus.unknown);
  static const AuthState unauthenticated = AuthState(AuthStatus.unauthenticated);

  static AuthState authenticated({required String userId, String? userName}) => AuthState(
        AuthStatus.authenticated,
        userId: userId,
        userName: userName,
      );
}
