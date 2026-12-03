import 'dart:convert';

import '../../../core/storage/app_preferences.dart';
import '../domain/cart.dart';
import '../domain/cart_storage.dart';

class PreferencesCartStorage implements CartStorage {
  const PreferencesCartStorage(this._preferences);

  static const String key = 'ttm_cart_state';

  final PreferencesStorage _preferences;

  @override
  Future<Cart> read() async {
    final String? raw = await _preferences.read(key);
    if (raw == null || raw.isEmpty) return Cart.empty;
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return Cart.fromJson(decoded);
    } on FormatException catch (_) {
      // Corrupt local state must never crash the app.
    }
    return Cart.empty;
  }

  @override
  Future<void> write(Cart cart) => _preferences.write(key, jsonEncode(cart.toJson()));
}
