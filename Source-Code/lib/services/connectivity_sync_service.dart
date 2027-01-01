import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'firebase_service.dart';
import 'local_storage_service.dart';

/// Represents a queued offline mutation waiting for cloud reconciliation.
class SyncOperation {
  const SyncOperation({
    required this.id,
    required this.collection,
    required this.documentId,
    required this.action,
    required this.payload,
    required this.queuedAt,
  });

  final String id;
  final String collection;
  final String documentId;
  final String action; // 'upsert' | 'delete'
  final Map<String, dynamic> payload;
  final DateTime queuedAt;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'collection': collection,
      'documentId': documentId,
      'action': action,
      'payload': payload,
      'queuedAt': queuedAt.toIso8601String(),
    };
  }

  factory SyncOperation.fromMap(Map<String, dynamic> map) {
    return SyncOperation(
      id: (map['id'] as String?) ?? '',
      collection: (map['collection'] as String?) ?? '',
      documentId: (map['documentId'] as String?) ?? '',
      action: (map['action'] as String?) ?? 'upsert',
      payload: Map<String, dynamic>.from((map['payload'] as Map?) ?? {}),
      queuedAt: DateTime.tryParse((map['queuedAt'] as String?) ?? '') ?? DateTime.now(),
    );
  }
}

class SyncState {
  const SyncState({
    this.isOnline = true,
    this.isSyncing = false,
    this.pending = const [],
    this.lastSyncedAt,
    this.lastError,
  });

  final bool isOnline;
  final bool isSyncing;
  final List<SyncOperation> pending;
  final DateTime? lastSyncedAt;
  final String? lastError;

  int get pendingCount => pending.length;

  SyncState copyWith({
    bool? isOnline,
    bool? isSyncing,
    List<SyncOperation>? pending,
    DateTime? lastSyncedAt,
    String? lastError,
    bool clearError = false,
  }) {
    return SyncState(
      isOnline: isOnline ?? this.isOnline,
      isSyncing: isSyncing ?? this.isSyncing,
      pending: pending ?? this.pending,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      lastError: clearError ? null : (lastError ?? this.lastError),
    );
  }
}

/// Manages network connectivity status and pending offline sync queue.
class ConnectivitySyncController extends StateNotifier<SyncState> {
  ConnectivitySyncController({
    required LocalStorageService storage,
    required FirebaseService firebase,
  })  : _storage = storage,
        _firebase = firebase,
        super(const SyncState());

  static const _queueKey = 'assetra_pending_sync_queue_v1';
  static const _lastSyncedKey = 'assetra_last_synced_at_v1';

  final LocalStorageService _storage;
  final FirebaseService _firebase;
  StreamSubscription<List<ConnectivityResult>>? _subscription;

  Future<void> initialize({bool listenToPlatform = true}) async {
    final stored = await _storage.readMapList(_queueKey);
    final rawLastSynced = await _storage.readString(_lastSyncedKey);
    final persistedLastSynced =
        rawLastSynced != null ? DateTime.tryParse(rawLastSynced) : null;
    state = state.copyWith(
      pending: stored.map(SyncOperation.fromMap).toList(),
      lastSyncedAt: persistedLastSynced,
    );

    if (!listenToPlatform) return;
    try {
      final connectivity = Connectivity();
      final initial = await connectivity.checkConnectivity();
      _updateConnectivity(initial);
      _subscription = connectivity.onConnectivityChanged.listen(_updateConnectivity);
    } catch (_) {
      // Keep default online flag when platform channel is unavailable in tests.
    }
  }

  void _updateConnectivity(List<ConnectivityResult> results) {
    final online = results.any((r) => r != ConnectivityResult.none);
    final wasOffline = !state.isOnline;
    state = state.copyWith(isOnline: online);
    if (online && wasOffline && state.pendingCount > 0) {
      syncPendingChanges();
    }
  }

  void setOnlineForTesting(bool online) {
    state = state.copyWith(isOnline: online);
  }

  Future<void> enqueue({
    required String collection,
    required String documentId,
    required String action,
    required Map<String, dynamic> payload,
  }) async {
    final op = SyncOperation(
      id: '${DateTime.now().microsecondsSinceEpoch}_$documentId',
      collection: collection,
      documentId: documentId,
      action: action,
      payload: payload,
      queuedAt: DateTime.now(),
    );

    // Collapse multiple queued updates to the same document.
    final filtered = state.pending
        .where((item) => !(item.collection == collection && item.documentId == documentId))
        .toList();
    final updated = [...filtered, op];
    state = state.copyWith(pending: updated);
    await _storage.writeMapList(
      _queueKey,
      updated.map((item) => item.toMap()).toList(),
    );

    if (state.isOnline && _firebase.isConfigured) {
      await syncPendingChanges();
    }
  }

  Future<int> syncPendingChanges() async {
    if (state.isSyncing || !state.isOnline || state.pending.isEmpty) {
      return 0;
    }

    state = state.copyWith(isSyncing: true);
    int syncedCount = 0;

    try {
      final firestore = _firebase.firestore;
      if (firestore == null) {
        // Offline-first local mode: mark pending items reconciled locally.
        final now = DateTime.now();
        syncedCount = state.pending.length;
        state = state.copyWith(
          pending: const [],
          isSyncing: false,
          lastSyncedAt: now,
          clearError: true,
        );
        await _storage.writeMapList(_queueKey, const []);
        await _storage.writeString(_lastSyncedKey, now.toIso8601String());
        return syncedCount;
      }

      final remaining = <SyncOperation>[];
      String? syncFailure;
      for (final op in state.pending) {
        try {
          final ref = firestore.collection(op.collection).doc(op.documentId);
          if (op.action == 'delete') {
            await ref.delete();
          } else {
            await ref.set(op.payload);
          }
          syncedCount++;
        } catch (err) {
          syncFailure ??= err.toString();
          remaining.add(op);
        }
      }

      final syncedAt = syncedCount > 0 ? DateTime.now() : state.lastSyncedAt;
      state = state.copyWith(
        pending: remaining,
        isSyncing: false,
        lastSyncedAt: syncedAt,
        lastError: syncFailure,
        clearError: syncFailure == null,
      );
      await _storage.writeMapList(
        _queueKey,
        remaining.map((item) => item.toMap()).toList(),
      );
      if (syncedCount > 0 && syncedAt != null) {
        await _storage.writeString(_lastSyncedKey, syncedAt.toIso8601String());
      }
      return syncedCount;
    } finally {
      if (state.isSyncing) {
        state = state.copyWith(isSyncing: false);
      }
    }
  }

  /// Removes a single queued sync operation by [operationId].
  Future<void> removeOperation(String operationId) async {
    final updated = state.pending.where((op) => op.id != operationId).toList();
    state = state.copyWith(pending: updated, clearError: true);
    await _storage.writeMapList(
      _queueKey,
      updated.map((item) => item.toMap()).toList(),
    );
  }

  /// Clears all pending offline sync operations from local storage.
  Future<void> clearPendingQueue() async {
    state = state.copyWith(pending: const [], clearError: true);
    await _storage.writeMapList(_queueKey, const []);
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
