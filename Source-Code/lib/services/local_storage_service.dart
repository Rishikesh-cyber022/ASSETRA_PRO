import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Offline JSON and preference persistence wrapper with instance-cached
/// [SharedPreferences] lookup for fast startup and mutations.
class LocalStorageService {
  Future<SharedPreferences>? _prefsFuture;

  Future<SharedPreferences> _instance() {
    return _prefsFuture ??= SharedPreferences.getInstance();
  }

  @visibleForTesting
  void resetCache() => _prefsFuture = null;

  Future<List<Map<String, dynamic>>> readMapList(String key) async {
    try {
      final prefs = await _instance();
      final raw = prefs.getString(key);
      if (raw == null || raw.isEmpty) return const [];
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> writeMapList(String key, List<Map<String, dynamic>> items) async {
    try {
      final prefs = await _instance();
      await prefs.setString(key, jsonEncode(items));
    } catch (_) {
      // Ignore storage write errors in constrained/test contexts.
    }
  }

  Future<Map<String, dynamic>?> readMap(String key) async {
    try {
      final prefs = await _instance();
      final raw = prefs.getString(key);
      if (raw == null || raw.isEmpty) return null;
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      return Map<String, dynamic>.from(decoded);
    } catch (_) {
      return null;
    }
  }

  Future<void> writeMap(String key, Map<String, dynamic>? value) async {
    try {
      final prefs = await _instance();
      if (value == null) {
        await prefs.remove(key);
      } else {
        await prefs.setString(key, jsonEncode(value));
      }
    } catch (_) {
      // Ignore storage write errors in constrained/test contexts.
    }
  }

  Future<String?> readString(String key) async {
    try {
      final prefs = await _instance();
      return prefs.getString(key);
    } catch (_) {
      return null;
    }
  }

  Future<void> writeString(String key, String value) async {
    try {
      final prefs = await _instance();
      await prefs.setString(key, value);
    } catch (_) {}
  }

  Future<bool> readBool(String key, {bool defaultValue = false}) async {
    try {
      final prefs = await _instance();
      return prefs.getBool(key) ?? defaultValue;
    } catch (_) {
      return defaultValue;
    }
  }

  Future<void> writeBool(String key, bool value) async {
    try {
      final prefs = await _instance();
      await prefs.setBool(key, value);
    } catch (_) {}
  }

  Future<void> remove(String key) async {
    try {
      final prefs = await _instance();
      await prefs.remove(key);
    } catch (_) {}
  }
}
