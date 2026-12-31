import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../services/core_providers.dart';
import '../../../notifications/domain/entities/app_notification.dart';
import '../../../notifications/presentation/providers/notification_provider.dart';
import '../../data/repositories/asset_repository.dart';
import '../../domain/entities/community_asset.dart';

enum AssetSortOption {
  newest,
  nameAsc,
  condition,
  availability;

  String get label => switch (this) {
        AssetSortOption.newest => 'Recently Updated',
        AssetSortOption.nameAsc => 'Name (A–Z)',
        AssetSortOption.condition => 'Best Condition',
        AssetSortOption.availability => 'Availability',
      };
}

class AssetState {
  const AssetState({
    this.assets = const [],
    this.isLoading = false,
    this.searchQuery = '',
    this.categoryFilter,
    this.locationFilter = '',
    this.availabilityFilter,
    this.conditionFilter,
    this.sortBy = AssetSortOption.newest,
  });

  final List<CommunityAsset> assets;
  final bool isLoading;
  final String searchQuery;
  final AssetCategory? categoryFilter;
  final String locationFilter;
  final AssetAvailability? availabilityFilter;
  final AssetCondition? conditionFilter;
  final AssetSortOption sortBy;

  bool get hasActiveFilters =>
      searchQuery.trim().isNotEmpty ||
      categoryFilter != null ||
      locationFilter.trim().isNotEmpty ||
      availabilityFilter != null ||
      conditionFilter != null;

  bool get hasCustomSort => sortBy != AssetSortOption.newest;

  int get activeFilterCount {
    var count = 0;
    if (categoryFilter != null) count++;
    if (locationFilter.trim().isNotEmpty) count++;
    if (availabilityFilter != null) count++;
    if (conditionFilter != null) count++;
    return count;
  }

  List<String> get availableLocations {
    final set = assets
        .map((a) => a.locationName.trim())
        .where((loc) => loc.isNotEmpty)
        .toSet()
        .toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return set;
  }

  List<CommunityAsset> get filteredAssets {
    final trimmedQuery = searchQuery.trim().toLowerCase();
    final tokens = trimmedQuery.isEmpty
        ? const <String>[]
        : trimmedQuery.split(RegExp(r'\s+'));
    final locQuery = locationFilter.trim().toLowerCase();

    final list = assets.where((asset) {
      if (categoryFilter != null && asset.category != categoryFilter) return false;
      if (locQuery.isNotEmpty &&
          asset.locationName.trim().toLowerCase() != locQuery) {
        return false;
      }
      if (availabilityFilter != null &&
          asset.availability != availabilityFilter) {
        return false;
      }
      if (conditionFilter != null && asset.condition != conditionFilter) {
        return false;
      }
      if (tokens.isNotEmpty) {
        final index = [
          asset.name,
          asset.description,
          asset.locationName,
          asset.category.label,
          asset.condition.label,
          asset.availability.label,
          asset.ownerName,
        ].join(' ').toLowerCase();
        for (final token in tokens) {
          if (!index.contains(token)) return false;
        }
      }
      return true;
    }).toList();

    list.sort((a, b) {
      final primary = switch (sortBy) {
        AssetSortOption.newest => b.updatedAt.compareTo(a.updatedAt),
        AssetSortOption.nameAsc =>
          a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        AssetSortOption.condition => a.condition.rank.compareTo(b.condition.rank),
        AssetSortOption.availability =>
          a.availability.rank.compareTo(b.availability.rank),
      };
      if (primary != 0) return primary;
      return b.updatedAt.compareTo(a.updatedAt);
    });

    return list;
  }

  AssetState copyWith({
    List<CommunityAsset>? assets,
    bool? isLoading,
    String? searchQuery,
    AssetCategory? categoryFilter,
    bool clearCategory = false,
    String? locationFilter,
    AssetAvailability? availabilityFilter,
    bool clearAvailability = false,
    AssetCondition? conditionFilter,
    bool clearCondition = false,
    AssetSortOption? sortBy,
  }) {
    return AssetState(
      assets: assets ?? this.assets,
      isLoading: isLoading ?? this.isLoading,
      searchQuery: searchQuery ?? this.searchQuery,
      categoryFilter: clearCategory ? null : (categoryFilter ?? this.categoryFilter),
      locationFilter: locationFilter ?? this.locationFilter,
      availabilityFilter: clearAvailability
          ? null
          : (availabilityFilter ?? this.availabilityFilter),
      conditionFilter:
          clearCondition ? null : (conditionFilter ?? this.conditionFilter),
      sortBy: sortBy ?? this.sortBy,
    );
  }
}

class AssetController extends StateNotifier<AssetState> {
  AssetController({
    required AssetRepository repository,
    required NotificationController notifications,
  })  : _repository = repository,
        _notifications = notifications,
        super(const AssetState());

  final AssetRepository _repository;
  final NotificationController _notifications;

  Future<void> initialize() async {
    state = state.copyWith(isLoading: true);
    final loaded = await _repository.loadAssets();
    state = state.copyWith(assets: loaded, isLoading: false);
  }

  void setSearchQuery(String query) => state = state.copyWith(searchQuery: query);

  void clearSearch() => state = state.copyWith(searchQuery: '');

  void setCategoryFilter(AssetCategory? category) => state = state.copyWith(
        categoryFilter: category,
        clearCategory: category == null,
      );

  void setLocationFilter(String location) =>
      state = state.copyWith(locationFilter: location);

  void setAvailabilityFilter(AssetAvailability? availability) =>
      state = state.copyWith(
        availabilityFilter: availability,
        clearAvailability: availability == null,
      );

  void setConditionFilter(AssetCondition? condition) => state = state.copyWith(
        conditionFilter: condition,
        clearCondition: condition == null,
      );

  void setSortBy(AssetSortOption sort) => state = state.copyWith(sortBy: sort);

  void clearAllFilters() {
    state = state.copyWith(
      searchQuery: '',
      clearCategory: true,
      locationFilter: '',
      clearAvailability: true,
      clearCondition: true,
      sortBy: AssetSortOption.newest,
    );
  }

  Future<void> addAsset(CommunityAsset asset) async {
    final updated = [asset, ...state.assets];
    state = state.copyWith(assets: updated);
    await _repository.upsertAsset(asset, updated);
    await _notifications.pushNotification(
      title: 'New Asset Registered',
      body: '${asset.name} (${asset.category.label}) added at ${asset.locationName}.',
      type: NotificationType.asset,
      targetRoute: '/assets/${asset.id}',
    );
  }

  Future<void> updateAsset(CommunityAsset asset) async {
    final updated = state.assets
        .map((item) => item.id == asset.id ? asset : item)
        .toList();
    state = state.copyWith(assets: updated);
    await _repository.upsertAsset(asset, updated);
    await _notifications.pushNotification(
      title: 'Asset Updated',
      body: '${asset.name} status is now ${asset.availability.label} (${asset.condition.label}).',
      type: NotificationType.asset,
      targetRoute: '/assets/${asset.id}',
    );
  }

  Future<void> deleteAsset(String assetId) async {
    final target = state.assets.where((a) => a.id == assetId).firstOrNull;
    final updated = state.assets.where((item) => item.id != assetId).toList();
    state = state.copyWith(assets: updated);
    await _repository.deleteAsset(assetId, updated);
    if (target != null) {
      await _notifications.pushNotification(
        title: 'Asset Removed',
        body: '${target.name} was removed from the register.',
        type: NotificationType.asset,
        targetRoute: '/assets',
      );
    }
  }
}

final assetRepositoryProvider = Provider<AssetRepository>((ref) {
  return AssetRepository(
    storage: ref.watch(localStorageServiceProvider),
    firebase: ref.watch(firebaseServiceProvider),
    syncController: ref.watch(connectivitySyncProvider.notifier),
  );
});

final assetControllerProvider =
    StateNotifierProvider<AssetController, AssetState>((ref) {
  return AssetController(
    repository: ref.watch(assetRepositoryProvider),
    notifications: ref.watch(notificationControllerProvider.notifier),
  );
});
