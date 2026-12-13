import 'package:shared_preferences/shared_preferences.dart';

/// Non-sensitive key/value persistence. Data sources depend on this contract,
/// never on `SharedPreferences` directly.
abstract interface class LocalStorage {
  String? getString(String key);
  Future<void> setString(String key, String value);
  Future<void> remove(String key);
}

class SharedPrefsLocalStorage implements LocalStorage {
  SharedPrefsLocalStorage(this._prefs);

  final SharedPreferences _prefs;

  @override
  String? getString(String key) => _prefs.getString(key);

  @override
  Future<void> setString(String key, String value) =>
      _prefs.setString(key, value);

  @override
  Future<void> remove(String key) => _prefs.remove(key);
}
