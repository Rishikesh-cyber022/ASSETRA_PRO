import 'package:flutter/material.dart';

import '../models/calculation_entry.dart';
import '../models/user_session.dart';
import '../services/storage_service.dart';

/// Central reactive state coordinating Assetra session, theme, and history.
class AssetraState extends ChangeNotifier {
  AssetraState({StorageService? storage}) : _storage = storage ?? StorageService();

  final StorageService _storage;

  bool _initialized = false;
  ThemeMode _themeMode = ThemeMode.system;
  UserSession? _session;
  List<CalculationEntry> _history = const [];

  bool get initialized => _initialized;
  ThemeMode get themeMode => _themeMode;
  UserSession? get session => _session;
  bool get isAuthenticated => _session != null;
  List<CalculationEntry> get history => List.unmodifiable(_history);
  CalculationEntry? get latestEntry => _history.isEmpty ? null : _history.first;

  double get totalAnnualLiters =>
      _history.fold<double>(0, (sum, entry) => sum + entry.annualYieldLiters);

  Future<void> initialize() async {
    if (_initialized) return;
    final results = await Future.wait([
      _storage.loadHistory(),
      _storage.loadSession(),
      _storage.loadThemeMode(),
    ]);
    _history = results[0] as List<CalculationEntry>;
    _session = results[1] as UserSession?;
    _themeMode = results[2] as ThemeMode;
    _initialized = true;
    notifyListeners();
  }

  Future<void> signIn({
    required String email,
    required bool rememberMe,
    bool isGuest = false,
  }) async {
    final trimmed = email.trim();
    final namePart = isGuest
        ? 'Guest Explorer'
        : (trimmed.contains('@') ? trimmed.split('@').first : trimmed);
    final prettyName = namePart.isEmpty
        ? 'Assetra Member'
        : namePart[0].toUpperCase() + namePart.substring(1);

    final nextSession = UserSession(
      email: isGuest ? 'guest@assetra.app' : trimmed,
      displayName: prettyName,
      isGuest: isGuest,
      rememberMe: rememberMe,
      signedInAt: DateTime.now(),
    );
    _session = nextSession;
    notifyListeners();

    if (rememberMe) {
      await _storage.saveSession(nextSession);
    } else {
      await _storage.clearSession();
    }
  }

  Future<void> signOut() async {
    _session = null;
    notifyListeners();
    await _storage.clearSession();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
    await _storage.saveThemeMode(mode);
  }

  Future<void> cycleThemeMode(BuildContext context) async {
    final isCurrentlyDark = _themeMode == ThemeMode.dark ||
        (_themeMode == ThemeMode.system &&
            MediaQuery.platformBrightnessOf(context) == Brightness.dark);
    await setThemeMode(isCurrentlyDark ? ThemeMode.light : ThemeMode.dark);
  }

  Future<void> addCalculation(CalculationEntry entry) async {
    _history = [entry, ..._history];
    notifyListeners();
    await _storage.saveHistory(_history);
  }

  Future<void> removeCalculation(String id) async {
    _history = _history.where((item) => item.id != id).toList();
    notifyListeners();
    await _storage.saveHistory(_history);
  }

  Future<void> clearHistory() async {
    _history = const [];
    notifyListeners();
    await _storage.saveHistory(_history);
  }
}
