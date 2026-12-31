import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'connectivity_sync_service.dart';
import 'firebase_service.dart';
import 'image_picker_service.dart';
import 'local_storage_service.dart';

final firebaseServiceProvider = Provider<FirebaseService>((ref) {
  return FirebaseService();
});

final localStorageServiceProvider = Provider<LocalStorageService>((ref) {
  return LocalStorageService();
});

final imagePickerServiceProvider = Provider<ImagePickerService>((ref) {
  return ImagePickerService();
});

final connectivitySyncProvider =
    StateNotifierProvider<ConnectivitySyncController, SyncState>((ref) {
  return ConnectivitySyncController(
    storage: ref.watch(localStorageServiceProvider),
    firebase: ref.watch(firebaseServiceProvider),
  );
});

class ThemeModeController extends StateNotifier<ThemeMode> {
  ThemeModeController(this._storage) : super(ThemeMode.system);

  static const _themeKey = 'assetra_theme_mode_v2';
  final LocalStorageService _storage;

  Future<void> initialize() async {
    final saved = await _storage.readString(_themeKey);
    state = switch (saved) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    final encoded = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    await _storage.writeString(_themeKey, encoded);
  }

  Future<void> toggle(BuildContext context) async {
    final isDark = state == ThemeMode.dark ||
        (state == ThemeMode.system &&
            MediaQuery.platformBrightnessOf(context) == Brightness.dark);
    await setThemeMode(isDark ? ThemeMode.light : ThemeMode.dark);
  }
}

final themeModeProvider = StateNotifierProvider<ThemeModeController, ThemeMode>((ref) {
  return ThemeModeController(ref.watch(localStorageServiceProvider));
});
