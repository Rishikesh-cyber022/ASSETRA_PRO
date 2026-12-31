import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../services/connectivity_sync_service.dart';
import '../../../../services/core_providers.dart';
import '../../../../services/firebase_service.dart';
import '../../../../services/local_storage_service.dart';
import '../../domain/entities/volunteer_profile.dart';

class VolunteerController extends StateNotifier<List<VolunteerProfile>> {
  VolunteerController({
    required LocalStorageService storage,
    required FirebaseService firebase,
    required ConnectivitySyncController sync,
  })  : _storage = storage,
        _firebase = firebase,
        _sync = sync,
        super(const []);

  static const _cacheKey = 'assetra_volunteers_v1';
  static const _collection = 'volunteers';

  final LocalStorageService _storage;
  final FirebaseService _firebase;
  final ConnectivitySyncController _sync;

  Future<void> initialize() async {
    final firestore = _firebase.firestore;
    if (firestore != null) {
      try {
        final snapshot = await firestore.collection(_collection).get();
        if (snapshot.docs.isNotEmpty) {
          final remote = snapshot.docs
              .map((doc) => VolunteerProfile.fromMap({...doc.data(), 'id': doc.id}))
              .toList();
          state = remote;
          await _storage.writeMapList(
            _cacheKey,
            remote.map((v) => v.toMap()).toList(),
          );
          return;
        }
      } catch (_) {}
    }

    final raw = await _storage.readMapList(_cacheKey);
    state = raw.map(VolunteerProfile.fromMap).toList();
  }

  Future<void> upsertVolunteer(VolunteerProfile profile) async {
    final idx = state.indexWhere((v) => v.id == profile.id);
    final updated = idx == -1
        ? [profile, ...state]
        : state.map((v) => v.id == profile.id ? profile : v).toList();
    state = updated;
    await _storage.writeMapList(
      _cacheKey,
      updated.map((v) => v.toMap()).toList(),
    );
    await _sync.enqueue(
      collection: _collection,
      documentId: profile.id,
      action: 'upsert',
      payload: profile.toMap(),
    );
  }

  Future<void> removeVolunteer(String id) async {
    final updated = state.where((v) => v.id != id).toList();
    state = updated;
    await _storage.writeMapList(
      _cacheKey,
      updated.map((v) => v.toMap()).toList(),
    );
    await _sync.enqueue(
      collection: _collection,
      documentId: id,
      action: 'delete',
      payload: {'id': id},
    );
  }
}

final volunteerControllerProvider =
    StateNotifierProvider<VolunteerController, List<VolunteerProfile>>((ref) {
  return VolunteerController(
    storage: ref.watch(localStorageServiceProvider),
    firebase: ref.watch(firebaseServiceProvider),
    sync: ref.watch(connectivitySyncProvider.notifier),
  );
});
