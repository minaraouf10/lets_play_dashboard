import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../errors/exceptions.dart';

/// Key/value persistence for small local values (tokens, preferences).
abstract class StorageService {
  Future<void> setString(String key, String value);
  String? getString(String key);

  Future<void> setBool(String key, bool value);
  bool? getBool(String key);

  Future<void> setJson(String key, Map<String, dynamic> value);
  Map<String, dynamic>? getJson(String key);

  Future<void> remove(String key);
  Future<void> clear();
}

class SharedPrefsStorageService implements StorageService {
  const SharedPrefsStorageService(this._prefs);

  final SharedPreferences _prefs;

  @override
  Future<void> setString(String key, String value) async {
    if (!await _prefs.setString(key, value)) {
      throw CacheException(message: 'Failed to persist "$key".');
    }
  }

  @override
  String? getString(String key) => _prefs.getString(key);

  @override
  Future<void> setBool(String key, bool value) async {
    if (!await _prefs.setBool(key, value)) {
      throw CacheException(message: 'Failed to persist "$key".');
    }
  }

  @override
  bool? getBool(String key) => _prefs.getBool(key);

  @override
  Future<void> setJson(String key, Map<String, dynamic> value) =>
      setString(key, jsonEncode(value));

  @override
  Map<String, dynamic>? getJson(String key) {
    final String? raw = _prefs.getString(key);
    if (raw == null) return null;
    try {
      final Object? decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : null;
    } on FormatException {
      // A corrupt entry is not worth crashing over — treat it as a cache miss.
      return null;
    }
  }

  @override
  Future<void> remove(String key) => _prefs.remove(key);

  @override
  Future<void> clear() => _prefs.clear();
}
