import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../services/connectivity_sync_service.dart';
import '../../../../services/core_providers.dart';
import '../../../../services/firebase_service.dart';
import '../../../../services/local_storage_service.dart';
import '../../../notifications/domain/entities/app_notification.dart';
import '../../../notifications/presentation/providers/notification_provider.dart';
import '../../domain/entities/community_need.dart';

class NeedController extends StateNotifier<List<CommunityNeed>> {
  NeedController({
    required LocalStorageService storage,
    required FirebaseService firebase,
    required ConnectivitySyncController sync,
    required NotificationController notifications,
  })  : _storage = storage,
        _firebase = firebase,
        _sync = sync,
        _notifications = notifications,
        super(const []);

  static const _cacheKey = 'assetra_community_needs_v1';
  static const _collection = 'community_needs';

  final LocalStorageService _storage;
  final FirebaseService _firebase;
  final ConnectivitySyncController _sync;
  final NotificationController _notifications;

  Future<void> initialize() async {
    final firestore = _firebase.firestore;
    if (firestore != null) {
      try {
        final snapshot = await firestore.collection(_collection).get();
        if (snapshot.docs.isNotEmpty) {
          final remote = snapshot.docs
              .map((doc) => CommunityNeed.fromMap({...doc.data(), 'id': doc.id}))
              .toList();
          state = remote;
          await _storage.writeMapList(
            _cacheKey,
            remote.map((e) => e.toMap()).toList(),
          );
          return;
        }
      } catch (_) {}
    }
    final raw = await _storage.readMapList(_cacheKey);
    state = raw.map(CommunityNeed.fromMap).toList();
  }

  Future<void> submitNeed(CommunityNeed need) async {
    final updated = [need, ...state];
    state = updated;
    await _storage.writeMapList(
      _cacheKey,
      updated.map((e) => e.toMap()).toList(),
    );
    await _sync.enqueue(
      collection: _collection,
      documentId: need.id,
      action: 'upsert',
      payload: need.toMap(),
    );
    await _notifications.pushNotification(
      title: 'Community Need Submitted',
      body: '${need.title} (${need.priority.label}) reported at ${need.locationName}.',
      type: NotificationType.need,
      targetRoute: '/needs',
    );
  }

  Future<void> updateStatus(String id, NeedStatus status) async {
    CommunityNeed? changed;
    final now = DateTime.now();
    final updated = state.map((item) {
      if (item.id == id) {
        changed = item.copyWith(status: status, updatedAt: now);
        return changed!;
      }
      return item;
    }).toList();
    state = updated;
    await _storage.writeMapList(
      _cacheKey,
      updated.map((e) => e.toMap()).toList(),
    );
    if (changed != null) {
      await _sync.enqueue(
        collection: _collection,
        documentId: id,
        action: 'upsert',
        payload: changed!.toMap(),
      );
      await _notifications.pushNotification(
        title: 'Request Status Updated',
        body: '${changed!.title} is now ${status.label}.',
        type: NotificationType.need,
        targetRoute: '/needs',
      );
    }
  }

  Future<void> updatePriority(String id, NeedPriority priority) async {
    CommunityNeed? changed;
    final now = DateTime.now();
    final updated = state.map((item) {
      if (item.id == id) {
        changed = item.copyWith(priority: priority, updatedAt: now);
        return changed!;
      }
      return item;
    }).toList();
    state = updated;
    await _storage.writeMapList(
      _cacheKey,
      updated.map((e) => e.toMap()).toList(),
    );
    if (changed != null) {
      await _sync.enqueue(
        collection: _collection,
        documentId: id,
        action: 'upsert',
        payload: changed!.toMap(),
      );
      await _notifications.pushNotification(
        title: 'Request Priority Updated',
        body: '${changed!.title} marked ${priority.label} priority.',
        type: NotificationType.need,
        targetRoute: '/needs',
      );
    }
  }

  Future<void> deleteNeed(String id) async {
    final updated = state.where((n) => n.id != id).toList();
    state = updated;
    await _storage.writeMapList(
      _cacheKey,
      updated.map((e) => e.toMap()).toList(),
    );
    await _sync.enqueue(
      collection: _collection,
      documentId: id,
      action: 'delete',
      payload: {'id': id},
    );
  }
}

final needControllerProvider =
    StateNotifierProvider<NeedController, List<CommunityNeed>>((ref) {
  return NeedController(
    storage: ref.watch(localStorageServiceProvider),
    firebase: ref.watch(firebaseServiceProvider),
    sync: ref.watch(connectivitySyncProvider.notifier),
    notifications: ref.watch(notificationControllerProvider.notifier),
  );
});
