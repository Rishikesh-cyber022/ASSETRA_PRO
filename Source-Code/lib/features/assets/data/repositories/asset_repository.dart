import '../../../../services/connectivity_sync_service.dart';
import '../../../../services/firebase_service.dart';
import '../../../../services/local_storage_service.dart';
import '../../domain/entities/community_asset.dart';

/// Offline-first repository syncing community assets with Firestore when online.
class AssetRepository {
  AssetRepository({
    required LocalStorageService storage,
    required FirebaseService firebase,
    required ConnectivitySyncController syncController,
  })  : _storage = storage,
        _firebase = firebase,
        _sync = syncController;

  static const _cacheKey = 'assetra_community_assets_v1';
  static const _collection = 'community_assets';

  final LocalStorageService _storage;
  final FirebaseService _firebase;
  final ConnectivitySyncController _sync;

  Future<List<CommunityAsset>> loadAssets() async {
    final firestore = _firebase.firestore;
    if (firestore != null) {
      try {
        final snapshot = await firestore.collection(_collection).get();
        if (snapshot.docs.isNotEmpty) {
          final remote = snapshot.docs
              .map((doc) => CommunityAsset.fromMap({...doc.data(), 'id': doc.id}))
              .toList();
          await _storage.writeMapList(
            _cacheKey,
            remote.map((a) => a.toMap()).toList(),
          );
          return remote;
        }
      } catch (_) {}
    }

    final raw = await _storage.readMapList(_cacheKey);
    return raw.map(CommunityAsset.fromMap).toList();
  }

  Future<void> saveAllLocal(List<CommunityAsset> assets) async {
    await _storage.writeMapList(
      _cacheKey,
      assets.map((a) => a.toMap()).toList(),
    );
  }

  Future<void> upsertAsset(CommunityAsset asset, List<CommunityAsset> updatedList) async {
    await saveAllLocal(updatedList);
    await _sync.enqueue(
      collection: _collection,
      documentId: asset.id,
      action: 'upsert',
      payload: asset.toMap(),
    );
  }

  Future<void> deleteAsset(String assetId, List<CommunityAsset> updatedList) async {
    await saveAllLocal(updatedList);
    await _sync.enqueue(
      collection: _collection,
      documentId: assetId,
      action: 'delete',
      payload: {'id': assetId},
    );
  }
}
