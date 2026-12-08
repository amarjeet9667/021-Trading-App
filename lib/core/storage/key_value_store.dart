// Thin abstraction over SharedPreferences so repositories are testable.
import 'package:shared_preferences/shared_preferences.dart';

abstract class KeyValueStore {
  String? read(String key);
  Future<void> write(String key, String value);
}

class SharedPrefsStore implements KeyValueStore {
  const SharedPrefsStore(this._prefs);
  final SharedPreferences _prefs;

  @override
  String? read(String key) => _prefs.getString(key);

  @override
  Future<void> write(String key, String value) async {
    final ok = await _prefs.setString(key, value);
    if (!ok) throw Exception('Could not write "$key"');
  }
}
