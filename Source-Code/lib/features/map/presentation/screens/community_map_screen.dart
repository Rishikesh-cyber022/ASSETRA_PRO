import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../../services/core_providers.dart';
import '../../../assets/domain/entities/community_asset.dart';
import '../../../assets/presentation/providers/asset_provider.dart';
import '../../../assets/presentation/widgets/asset_card.dart';

/// Interactive Community Asset Map using FlutterMap with offline-resilient fallback.
class CommunityMapScreen extends ConsumerStatefulWidget {
  const CommunityMapScreen({super.key, this.header});

  final Widget? header;

  @override
  ConsumerState<CommunityMapScreen> createState() => _CommunityMapScreenState();
}

class _CommunityMapScreenState extends ConsumerState<CommunityMapScreen> {
  final MapController _mapController = MapController();
  final _searchController = TextEditingController();
  AssetCategory? _categoryFilter;
  AssetAvailability? _availabilityFilter;
  CommunityAsset? _selectedAsset;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearMapFilters() {
    setState(() {
      _searchController.clear();
      _categoryFilter = null;
      _availabilityFilter = null;
      _selectedAsset = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final assets = ref.watch(assetControllerProvider).assets;
    final tokens = _searchController.text
        .trim()
        .toLowerCase()
        .split(RegExp(r'\s+'))
        .where((t) => t.isNotEmpty)
        .toList();
    final filtered = assets.where((a) {
      if (_categoryFilter != null && a.category != _categoryFilter) return false;
      if (_availabilityFilter != null &&
          a.availability != _availabilityFilter) {
        return false;
      }
      return a.matchesSearchTokens(tokens);
    }).toList();
    final syncState = ref.watch(connectivitySyncProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final center = filtered.isNotEmpty
        ? LatLng(filtered.first.latitude, filtered.first.longitude)
        : const LatLng(AppConstants.defaultLatitude, AppConstants.defaultLongitude);

    return Scaffold(
      appBar: widget.header == null
          ? AppBar(title: const Text('Community Map'))
          : null,
      body: SafeArea(
        child: Column(
        children: [
          if (widget.header != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
              child: widget.header!,
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
            child: ValueListenableBuilder<TextEditingValue>(
              valueListenable: _searchController,
              builder: (context, value, _) {
                return TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() => _selectedAsset = null),
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Search map pins, locations, category...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: value.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Clear map search',
                            onPressed: () => setState(() {
                              _searchController.clear();
                              _selectedAsset = null;
                            }),
                            icon: const Icon(Icons.close_rounded),
                          ),
                  ),
                );
              },
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text('All Pins (${assets.length})'),
                    selected: _categoryFilter == null,
                    showCheckmark: false,
                    onSelected: (_) => setState(() {
                      _categoryFilter = null;
                      _selectedAsset = null;
                    }),
                  ),
                ),
                ...AssetCategory.values.map((category) {
                  final selected = _categoryFilter == category;
                  final count = assets.where((a) => a.category == category).length;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      avatar: Icon(
                        assetCategoryIcon(category),
                        size: 16,
                        color: selected
                            ? AssetraPalette.surfaceWhite
                            : assetCategoryColor(category),
                      ),
                      label: Text('${category.label} ($count)'),
                      selected: selected,
                      showCheckmark: false,
                      onSelected: (_) => setState(() {
                        _categoryFilter = selected ? null : category;
                        _selectedAsset = null;
                      }),
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 6),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: const Text('All Status'),
                    selected: _availabilityFilter == null,
                    showCheckmark: false,
                    onSelected: (_) => setState(() {
                      _availabilityFilter = null;
                      _selectedAsset = null;
                    }),
                  ),
                ),
                ...AssetAvailability.values.map((av) {
                  final selected = _availabilityFilter == av;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      avatar: Icon(
                        assetAvailabilityIcon(av),
                        size: 15,
                        color: selected
                            ? AssetraPalette.surfaceWhite
                            : assetAvailabilityColor(av),
                      ),
                      label: Text(av.label),
                      selected: selected,
                      showCheckmark: false,
                      onSelected: (_) => setState(() {
                        _availabilityFilter = selected ? null : av;
                        _selectedAsset = null;
                      }),
                    ),
                  );
                }),
                if (_categoryFilter != null ||
                    _availabilityFilter != null ||
                    _searchController.text.trim().isNotEmpty)
                  ActionChip(
                    avatar: const Icon(
                      Icons.filter_alt_off_rounded,
                      size: 15,
                      color: AssetraPalette.gold,
                    ),
                    label: const Text('Clear'),
                    onPressed: _clearMapFilters,
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                0,
                AppSpacing.xl,
                AppSpacing.lg,
              ),
              child: ClipRRect(
                borderRadius: AppRadius.xlBorder,
                child: Stack(
                  children: [
                    Container(
                      color: isDark ? AssetraPalette.darkSurface : AssetraPalette.mint,
                      child: FlutterMap(
                        mapController: _mapController,
                        options: MapOptions(
                          initialCenter: center,
                          initialZoom: 13.0,
                          onTap: (_, _) => setState(() => _selectedAsset = null),
                        ),
                        children: [
                          if (syncState.isOnline)
                            TileLayer(
                              urlTemplate:
                                  'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                              userAgentPackageName: AppConstants.applicationId,
                            ),
                          MarkerLayer(
                            markers: filtered.map((asset) {
                              final selected = _selectedAsset?.id == asset.id;
                              final catColor = assetCategoryColor(asset.category);
                              return Marker(
                                point: LatLng(asset.latitude, asset.longitude),
                                width: selected ? 52 : 44,
                                height: selected ? 52 : 44,
                                child: Semantics(
                                  button: true,
                                  label: '${asset.name} marker',
                                  child: GestureDetector(
                                    onTap: () =>
                                        setState(() => _selectedAsset = asset),
                                    child: AnimatedContainer(
                                      duration:
                                          const Duration(milliseconds: 200),
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: selected
                                            ? AssetraPalette.gold
                                            : catColor,
                                        border: Border.all(
                                          color: AssetraPalette.surfaceWhite,
                                          width: 2.5,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black
                                                .withValues(alpha: 0.28),
                                            blurRadius: 8,
                                          ),
                                        ],
                                      ),
                                      child: Icon(
                                        assetCategoryIcon(asset.category),
                                        size: selected ? 25 : 20,
                                        color: selected
                                            ? AssetraPalette.forestDeep
                                            : AssetraPalette.surfaceWhite,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      top: 12,
                      left: 12,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: isDark
                              ? AssetraPalette.forestDeep.withValues(alpha: 0.9)
                              : AssetraPalette.surfaceWhite.withValues(alpha: 0.92),
                          borderRadius: AppRadius.pillBorder,
                        ),
                        child: StatusBadge(
                          label: syncState.isOnline
                              ? '${filtered.length} Geotagged Assets'
                              : 'Offline Map Canvas · ${filtered.length} Pins',
                          color: isDark
                              ? AssetraPalette.darkPrimaryMint
                              : AssetraPalette.forestPrimary,
                          icon: syncState.isOnline
                              ? Icons.map_rounded
                              : Icons.cloud_off_rounded,
                        ),
                      ),
                    ),
                    Positioned(
                      top: 12,
                      right: 12,
                      child: FloatingActionButton.small(
                        tooltip: 'Fit filtered markers on map',
                        heroTag: 'map-recenter',
                        backgroundColor: isDark
                            ? AssetraPalette.darkCard
                            : AssetraPalette.surfaceWhite,
                        foregroundColor: isDark
                            ? AssetraPalette.goldBright
                            : AssetraPalette.forestPrimary,
                        onPressed: () {
                          try {
                            if (filtered.length >= 2) {
                              _mapController.fitCamera(
                                CameraFit.coordinates(
                                  coordinates: filtered
                                      .map((a) => LatLng(a.latitude, a.longitude))
                                      .toList(),
                                  padding: const EdgeInsets.all(48),
                                  maxZoom: 15,
                                ),
                              );
                            } else {
                              _mapController.move(center, 13.5);
                            }
                          } catch (_) {}
                        },
                        child: const Icon(Icons.my_location_rounded),
                      ),
                    ),
                    if (filtered.isEmpty)
                      Center(
                        child: Card(
                          margin: const EdgeInsets.all(24),
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  assets.isEmpty
                                      ? Icons.add_location_alt_rounded
                                      : Icons.filter_alt_off_rounded,
                                  size: 38,
                                  color: AssetraPalette.gold,
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  assets.isEmpty
                                      ? 'No geotagged assets yet'
                                      : 'No pins match current filters',
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  assets.isEmpty
                                      ? 'Register a community asset with coordinates to pin it on the neighborhood map.'
                                      : 'Clear search or status/category filters to view registered assets on the map.',
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                                const SizedBox(height: 14),
                                FilledButton.icon(
                                  onPressed: assets.isEmpty
                                      ? () => context.push('/assets/new')
                                      : _clearMapFilters,
                                  icon: Icon(
                                    assets.isEmpty
                                        ? Icons.add_location_rounded
                                        : Icons.filter_alt_off_rounded,
                                    color: AssetraPalette.goldBright,
                                  ),
                                  label: Text(
                                    assets.isEmpty
                                        ? 'Pin New Asset'
                                        : 'Clear Map Filters',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    if (_selectedAsset != null)
                      Positioned(
                        left: 12,
                        right: 12,
                        bottom: 12,
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(9),
                                      decoration: BoxDecoration(
                                        color: assetCategoryColor(
                                          _selectedAsset!.category,
                                        ).withValues(alpha: isDark ? 0.24 : 0.14),
                                        borderRadius: AppRadius.smBorder,
                                      ),
                                      child: Icon(
                                        assetCategoryIcon(
                                          _selectedAsset!.category,
                                        ),
                                        size: 20,
                                        color: assetCategoryColor(
                                          _selectedAsset!.category,
                                        ),
                                      ),
                                    ),
                                    AppSpacing.hMd,
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            _selectedAsset!.name,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleMedium
                                                ?.copyWith(
                                                  fontWeight: FontWeight.w800,
                                                ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            '${_selectedAsset!.locationName} · GPS ${_selectedAsset!.latitude.toStringAsFixed(3)}, ${_selectedAsset!.longitude.toStringAsFixed(3)}',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall,
                                          ),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: 'Close pin preview',
                                      visualDensity: VisualDensity.compact,
                                      onPressed: () =>
                                          setState(() => _selectedAsset = null),
                                      icon: const Icon(Icons.close_rounded),
                                    ),
                                  ],
                                ),
                                AppSpacing.vSm,
                                Wrap(
                                  spacing: AppSpacing.xs,
                                  runSpacing: AppSpacing.xs,
                                  children: [
                                    StatusBadge(
                                      label: _selectedAsset!.availability.label,
                                      icon: assetAvailabilityIcon(
                                        _selectedAsset!.availability,
                                      ),
                                      color: assetAvailabilityColor(
                                        _selectedAsset!.availability,
                                      ),
                                    ),
                                    StatusBadge(
                                      label:
                                          'Condition: ${_selectedAsset!.condition.label}',
                                      color: assetConditionColor(
                                        _selectedAsset!.condition,
                                      ),
                                    ),
                                    StatusBadge(
                                      label: _selectedAsset!.ownerName,
                                      icon: Icons.person_outline_rounded,
                                      color: AssetraPalette.sage,
                                    ),
                                  ],
                                ),
                                AppSpacing.vMd,
                                Row(
                                  children: [
                                    Expanded(
                                      child: OutlinedButton(
                                        onPressed: () => setState(
                                          () => _selectedAsset = null,
                                        ),
                                        child: const Text('Dismiss'),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: FilledButton(
                                        onPressed: () => context.push(
                                          '/assets/${_selectedAsset!.id}',
                                        ),
                                        child: const Text('Open Details'),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    ),
    );
  }
}
