import 'dart:async';

/// Decouples the auth interceptor from the auth controller: the interceptor
/// reports a 401 here, the controller reacts. No circular dependency.
enum AuthEvent { unauthorized }

class AuthEventBus {
  final StreamController<AuthEvent> _controller = StreamController<AuthEvent>.broadcast();

  Stream<AuthEvent> get stream => _controller.stream;

  void emit(AuthEvent event) => _controller.add(event);

  void dispose() => _controller.close();
}
