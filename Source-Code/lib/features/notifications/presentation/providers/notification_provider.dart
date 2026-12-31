import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../services/core_providers.dart';
import '../../../../services/firebase_service.dart';
import '../../../../services/local_storage_service.dart';
import '../../domain/entities/app_notification.dart';

class NotificationState {
  const NotificationState({
    this.items = const [],
    this.fcmToken,
    this.fcmEnabled = false,
  });

  final List<AppNotification> items;
  final String? fcmToken;
  final bool fcmEnabled;

  int get unreadCount => items.where((n) => !n.isRead).length;

  NotificationState copyWith({
    List<AppNotification>? items,
    String? fcmToken,
    bool? fcmEnabled,
  }) {
    return NotificationState(
      items: items ?? this.items,
      fcmToken: fcmToken ?? this.fcmToken,
      fcmEnabled: fcmEnabled ?? this.fcmEnabled,
    );
  }
}

class NotificationController extends StateNotifier<NotificationState> {
  NotificationController({
    required LocalStorageService storage,
    required FirebaseService firebase,
  })  : _storage = storage,
        _firebase = firebase,
        super(const NotificationState());

  static const _storageKey = 'assetra_notifications_v1';
  static const _maxStoredNotifications = 100;

  final LocalStorageService _storage;
  final FirebaseService _firebase;

  Future<void> initialize() async {
    final stored = await _storage.readMapList(_storageKey);
    final items = stored
        .map(AppNotification.fromMap)
        .take(_maxStoredNotifications)
        .toList();
    String? token;
    if (_firebase.isConfigured) {
      token = await _firebase.initializeMessaging();
    }
    state = state.copyWith(
      items: items,
      fcmToken: token,
      fcmEnabled: _firebase.isConfigured,
    );
  }

  Future<void> pushNotification({
    required String title,
    required String body,
    required NotificationType type,
    String? targetRoute,
  }) async {
    final item = AppNotification(
      id: 'notif_${DateTime.now().microsecondsSinceEpoch}',
      title: title,
      body: body,
      type: type,
      createdAt: DateTime.now(),
      targetRoute: targetRoute,
    );
    final updated = [item, ...state.items].take(_maxStoredNotifications).toList();
    state = state.copyWith(items: updated);
    await _storage.writeMapList(
      _storageKey,
      updated.map((n) => n.toMap()).toList(),
    );
  }

  Future<void> markAsRead(String id) async {
    final target = state.items.where((n) => n.id == id).firstOrNull;
    if (target == null || target.isRead) return;
    final updated = state.items
        .map((n) => n.id == id ? n.copyWith(isRead: true) : n)
        .toList();
    state = state.copyWith(items: updated);
    await _storage.writeMapList(
      _storageKey,
      updated.map((n) => n.toMap()).toList(),
    );
  }

  Future<void> markAllRead() async {
    if (state.unreadCount == 0) return;
    final updated = state.items.map((n) => n.copyWith(isRead: true)).toList();
    state = state.copyWith(items: updated);
    await _storage.writeMapList(
      _storageKey,
      updated.map((n) => n.toMap()).toList(),
    );
  }

  Future<void> removeNotification(String id) async {
    final updated = state.items.where((n) => n.id != id).toList();
    state = state.copyWith(items: updated);
    await _storage.writeMapList(
      _storageKey,
      updated.map((n) => n.toMap()).toList(),
    );
  }

  Future<void> clearAll() async {
    state = state.copyWith(items: const []);
    await _storage.writeMapList(_storageKey, const []);
  }
}

final notificationControllerProvider =
    StateNotifierProvider<NotificationController, NotificationState>((ref) {
  return NotificationController(
    storage: ref.watch(localStorageServiceProvider),
    firebase: ref.watch(firebaseServiceProvider),
  );
});
