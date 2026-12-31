import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../services/connectivity_sync_service.dart';
import '../../../../services/core_providers.dart';
import '../../../../services/firebase_service.dart';
import '../../../../services/local_storage_service.dart';
import '../../../notifications/domain/entities/app_notification.dart';
import '../../../notifications/presentation/providers/notification_provider.dart';
import '../../domain/entities/community_activity.dart';

class ActivityController extends StateNotifier<List<CommunityActivity>> {
  ActivityController({
    required LocalStorageService storage,
    required FirebaseService firebase,
    required ConnectivitySyncController sync,
    required NotificationController notifications,
  })  : _storage = storage,
        _firebase = firebase,
        _sync = sync,
        _notifications = notifications,
        super(const []);

  static const _cacheKey = 'assetra_community_activities_v1';
  static const _collection = 'community_activities';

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
              .map((doc) => CommunityActivity.fromMap({...doc.data(), 'id': doc.id}))
              .toList();
          state = remote;
          await _storage.writeMapList(
            _cacheKey,
            remote.map((a) => a.toMap()).toList(),
          );
          return;
        }
      } catch (_) {}
    }
    final raw = await _storage.readMapList(_cacheKey);
    state = raw.map(CommunityActivity.fromMap).toList();
  }

  Future<void> createActivity(CommunityActivity activity) async {
    final updated = [activity, ...state];
    state = updated;
    await _storage.writeMapList(
      _cacheKey,
      updated.map((a) => a.toMap()).toList(),
    );
    await _sync.enqueue(
      collection: _collection,
      documentId: activity.id,
      action: 'upsert',
      payload: activity.toMap(),
    );
    await _notifications.pushNotification(
      title: 'New Community Activity',
      body: '${activity.title} scheduled at ${activity.locationName}.',
      type: NotificationType.activity,
      targetRoute: '/activities',
    );
  }

  Future<void> toggleParticipation({
    required String activityId,
    required String userId,
    required String userName,
  }) async {
    CommunityActivity? modified;
    final updated = state.map((activity) {
      if (activity.id != activityId) return activity;
      final joined = activity.participantIds.contains(userId);
      final nextIds = joined
          ? activity.participantIds.where((id) => id != userId).toList()
          : [...activity.participantIds, userId];
      final nextNames = joined
          ? activity.participantNames.where((n) => n != userName).toList()
          : [...activity.participantNames, userName];
      modified = activity.copyWith(
        participantIds: nextIds,
        participantNames: nextNames,
      );
      return modified!;
    }).toList();

    state = updated;
    await _storage.writeMapList(
      _cacheKey,
      updated.map((a) => a.toMap()).toList(),
    );
    if (modified != null) {
      await _sync.enqueue(
        collection: _collection,
        documentId: activityId,
        action: 'upsert',
        payload: modified!.toMap(),
      );
    }
  }

  Future<void> toggleCompleted(String activityId) async {
    CommunityActivity? modified;
    final updated = state.map((activity) {
      if (activity.id != activityId) return activity;
      modified = activity.copyWith(isCompleted: !activity.isCompleted);
      return modified!;
    }).toList();
    state = updated;
    await _storage.writeMapList(
      _cacheKey,
      updated.map((a) => a.toMap()).toList(),
    );
    if (modified != null) {
      await _sync.enqueue(
        collection: _collection,
        documentId: activityId,
        action: 'upsert',
        payload: modified!.toMap(),
      );
    }
  }

  Future<void> deleteActivity(String activityId) async {
    final updated = state.where((a) => a.id != activityId).toList();
    state = updated;
    await _storage.writeMapList(
      _cacheKey,
      updated.map((a) => a.toMap()).toList(),
    );
    await _sync.enqueue(
      collection: _collection,
      documentId: activityId,
      action: 'delete',
      payload: {'id': activityId},
    );
  }
}

final activityControllerProvider =
    StateNotifierProvider<ActivityController, List<CommunityActivity>>((ref) {
  return ActivityController(
    storage: ref.watch(localStorageServiceProvider),
    firebase: ref.watch(firebaseServiceProvider),
    sync: ref.watch(connectivitySyncProvider.notifier),
    notifications: ref.watch(notificationControllerProvider.notifier),
  );
});
