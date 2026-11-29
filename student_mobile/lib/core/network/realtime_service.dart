import 'package:socket_io_client/socket_io_client.dart' as io;

import '../constants/api_constants.dart';
import '../storage/secure_token_storage.dart';

/// Wraps the backend's existing Socket.io channel.
///
/// Backend reality: it emits `order:status` / `order:paid` into `canteen:<id>`.
/// Student-specific rooms (`user:<id>`, `order:<id>`) and `food:availability`
/// are backend gaps tracked in docs/ARCHITECTURE.md (section E). This service
/// provides the client side only — no fake timers or synthetic updates.
class RealtimeService {
  RealtimeService(this._tokenStorage);

  final TokenStorage _tokenStorage;
  io.Socket? _socket;
  final Map<String, List<void Function(dynamic)>> _handlers =
      <String, List<void Function(dynamic)>>{};

  bool get isConnected => _socket?.connected ?? false;

  Future<void> connect() async {
    if (_socket != null) return;
    final String? token = await _tokenStorage.readToken();
    if (token == null || token.isEmpty) return;

    final Uri base = Uri.parse(ApiConstants.baseUrl);
    final String origin = '${base.scheme}://${base.host}:${base.port}';
    final io.Socket socket = io.io(
      origin,
      <String, dynamic>{
        'transports': <String>['websocket', 'polling'],
        'autoConnect': true,
        'query': <String, dynamic>{'token': token},
      },
    );

    for (final MapEntry<String, List<void Function(dynamic)>> entry in _handlers.entries) {
      for (final void Function(dynamic) handler in entry.value) {
        socket.on(entry.key, handler);
      }
    }
    _socket = socket;
  }

  /// Subscribe before connecting; handlers are attached on connect.
  void on(String event, void Function(dynamic payload) handler) {
    _handlers.putIfAbsent(event, () => <void Function(dynamic)>[]).add(handler);
    _socket?.on(event, handler);
  }

  void off(String event, void Function(dynamic payload) handler) {
    _handlers[event]?.remove(handler);
    _socket?.off(event, handler);
  }

  void joinRoom(String room) => _socket?.emit('join', <String>[room]);

  void leaveRoom(String room) => _socket?.emit('leave', <String>[room]);

  void disconnect() {
    _socket?.disconnect();
    _socket?.dispose();
    _socket = null;
  }

  void dispose() {
    disconnect();
    _handlers.clear();
  }
}
