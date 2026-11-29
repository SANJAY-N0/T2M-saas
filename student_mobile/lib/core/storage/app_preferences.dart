import 'package:shared_preferences/shared_preferences.dart';

/// Non-sensitive preferences only (theme, locale, selected canteen).
/// Auth tokens MUST use [TokenStorage] instead.
abstract interface class PreferencesStorage {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> remove(String key);
}

class SharedPreferencesStorage implements PreferencesStorage {
  const SharedPreferencesStorage(this._preferences);

  final SharedPreferences _preferences;

  @override
  Future<String?> read(String key) async => _preferences.getString(key);

  @override
  Future<void> write(String key, String value) => _preferences.setString(key, value);

  @override
  Future<void> remove(String key) => _preferences.remove(key);
}

abstract final class PreferenceKeys {
  static const String selectedCanteenId = 'selected_canteen_id';
  static const String themeMode = 'theme_mode';
  static const String locale = 'locale';
}
