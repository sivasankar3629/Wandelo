import 'package:shared_preferences/shared_preferences.dart';

/// Small on-device lists: saved posts and recent searches. Neither needs an
/// account.
abstract interface class LocalStore {
  List<String> read(String key);
  Future<void> write(String key, List<String> value);
}

class PrefsLocalStore implements LocalStore {
  PrefsLocalStore._(this._prefs);

  final SharedPreferencesWithCache _prefs;

  static Future<PrefsLocalStore> open() async => PrefsLocalStore._(
    await SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(),
    ),
  );

  @override
  List<String> read(String key) => _prefs.getStringList(key) ?? const [];

  @override
  Future<void> write(String key, List<String> value) =>
      _prefs.setStringList(key, value);
}

class MemoryLocalStore implements LocalStore {
  final _values = <String, List<String>>{};

  @override
  List<String> read(String key) => _values[key] ?? const [];

  @override
  Future<void> write(String key, List<String> value) async =>
      _values[key] = value;
}
