import 'auth_user.dart';

/// Session state. `unknown` means restore is still in progress — the router
/// must not redirect while it is unknown.
enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthState {
  const AuthState(this.status, {this.user});

  final AuthStatus status;
  final AuthUser? user;

  static const AuthState unknown = AuthState(AuthStatus.unknown);
  static const AuthState unauthenticated = AuthState(AuthStatus.unauthenticated);

  /// Online sign-in / validated session.
  static AuthState authenticated(AuthUser user) =>
      AuthState(AuthStatus.authenticated, user: user);

  /// Stored token exists but validation failed due to a network error.
  /// Read-heavy screens may still work from cache; ordering will be rejected
  /// by the backend until the session is validated again.
  static const AuthState authenticatedOffline =
      AuthState(AuthStatus.authenticated);

  String? get userId => user?.id.toString();
  String? get userName => user?.name;
}
