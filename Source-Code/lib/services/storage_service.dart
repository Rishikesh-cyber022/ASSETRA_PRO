import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/calculation_entry.dart';
import '../models/user_session.dart';

/// Offline-first local persistence service backed by SharedPreferences.
class StorageService {
  static const _historyKey = 'assetra_calculation_history_v1';
  static const _sessionKey = 'assetra_user_session_v1';
  static const _themeKey = 'assetra_theme_mode_v1';

  Future<List<CalculationEntry>> loadHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return CalculationEntry.decodeList(prefs.getString(_historyKey));
    } catch (_) {
      return const [];
    }
  }

  Future<void> saveHistory(List<CalculationEntry> entries) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_historyKey, CalculationEntry.encodeList(entries));
    } catch (_) {
      // Ignore storage failures in constrained environments.
    }
  }

  Future<UserSession?> loadSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_sessionKey);
      if (raw == null || raw.isEmpty) return null;
      final session = UserSession.fromJson(raw);
      return session.rememberMe ? session : null;
    } catch (_) {
      return null;
    }
  }

  Future<void> saveSession(UserSession session) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_sessionKey, session.toJson());
    } catch (_) {
      // Ignore storage failures in constrained environments.
    }
  }

  Future<void> clearSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_sessionKey);
    } catch (_) {
      // Ignore storage failures in constrained environments.
    }
  }

  Future<ThemeMode> loadThemeMode() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final stored = prefs.getString(_themeKey);
      return switch (stored) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      };
    } catch (_) {
      return ThemeMode.system;
    }
  }

  Future<void> saveThemeMode(ThemeMode mode) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = switch (mode) {
        ThemeMode.light => 'light',
        ThemeMode.dark => 'dark',
        ThemeMode.system => 'system',
      };
      await prefs.setString(_themeKey, encoded);
    } catch (_) {
      // Ignore storage failures in constrained environments.
    }
  }
}
