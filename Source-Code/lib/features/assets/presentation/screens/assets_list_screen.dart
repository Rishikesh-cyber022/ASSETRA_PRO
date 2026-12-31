import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../../widgets/animated_entrance.dart';
import '../../domain/entities/community_asset.dart';
import '../providers/asset_provider.dart';

/// Community Asset Register list with search, multi-criteria filtering, and sorting.
class AssetsListScreen extends ConsumerStatefulWidget {
  const AssetsListScreen({super.key, this.header});

  final Widget? header;

  @override
  ConsumerState<AssetsListScreen> createState() => _AssetsListScreenState();
}

class _AssetsListScreenState extends ConsumerState<AssetsListScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Color _availabilityColor(AssetAvailability availability) {
    return switch (availability) {
      AssetAvailability.available => AssetraPalette.forestPrimary,
      AssetAvailability.reserved => AssetraPalette.gold,
      AssetAvailability.inUse => AssetraPalette.infoTeal,
      AssetAvailability.maintenance => AssetraPalette.warningAmber,
    };
  }

  IconData _categoryIcon(AssetCategory category) {
    return switch (category) {
      AssetCategory.waterAndSanitation => Icons.water_drop_rounded,
      AssetCategory.energyAndSolar => Icons.solar_power_rounded,
      AssetCategory.communitySpace => Icons.domain_rounded,
      AssetCategory.toolsAndEquipment => Icons.handyman_rounded,
      AssetCategory.greenInfrastructure => Icons.park_rounded,
      AssetCategory.emergencyResource => Icons.medical_services_rounded,
    };
  }

  void _openFilterSheet(AssetState state) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        return Consumer(
          builder: (context, ref, _) {
            final current = ref.watch(assetControllerProvider);
            final controller = ref.read(assetControllerProvider.notifier);
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Filter & Sort Assets',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const Spacer(),
                          TextButton(
                            onPressed: () {
                              controller.clearAllFilters();
                              _searchController.clear();
                            },
                            child: const Text('Reset'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Sort Order',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: AssetSortOption.values.map((opt) {
                          return ChoiceChip(
                            label: Text(opt.label),
                            selected: current.sortBy == opt,
                            showCheckmark: false,
                            onSelected: (_) => controller.setSortBy(opt),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Availability',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          ChoiceChip(
                            label: const Text('All'),
                            selected: current.availabilityFilter == null,
                            showCheckmark: false,
                            onSelected: (_) => controller.setAvailabilityFilter(null),
                          ),
                          ...AssetAvailability.values.map((av) {
                            return ChoiceChip(
                              label: Text(av.label),
                              selected: current.availabilityFilter == av,
                              showCheckmark: false,
                              onSelected: (_) => controller.setAvailabilityFilter(av),
                            );
                          }),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Condition',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          ChoiceChip(
                            label: const Text('All'),
                            selected: current.conditionFilter == null,
                            showCheckmark: false,
                            onSelected: (_) => controller.setConditionFilter(null),
                          ),
                          ...AssetCondition.values.map((cond) {
                            return ChoiceChip(
                              label: Text(cond.label),
                              selected: current.conditionFilter == cond,
                              showCheckmark: false,
                              onSelected: (_) => controller.setConditionFilter(cond),
                            );
                          }),
                        ],
                      ),
                      if (current.availableLocations.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        Text(
                          'Location',
                          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            ChoiceChip(
                              label: const Text('All Locations'),
                              selected: current.locationFilter.isEmpty,
                              showCheckmark: false,
                              onSelected: (_) => controller.setLocationFilter(''),
                            ),
                            ...current.availableLocations.map((loc) {
                              return ChoiceChip(
                                label: Text(loc),
                                selected: current.locationFilter == loc,
                                showCheckmark: false,
                                onSelected: (_) => controller.setLocationFilter(loc),
                              );
                            }),
                          ],
                        ),
                      ],
                      const SizedBox(height: 20),
                      FilledButton(
                        onPressed: () => Navigator.of(sheetContext).pop(),
                        child: Text('Show ${current.filteredAssets.length} Assets'),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final assetState = ref.watch(assetControllerProvider);
    final controller = ref.read(assetControllerProvider.notifier);
    final filtered = assetState.filteredAssets;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SafeArea(
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 88),
              children: [
                if (widget.header != null) ...[
                  widget.header!,
                  const SizedBox(height: 16),
                ],
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Community Asset Register',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          Text(
                            '${filtered.length} of ${assetState.assets.length} registered assets',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    FilledButton.icon(
                      onPressed: () => context.push('/assets/new'),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 44),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                      ),
                      icon: const Icon(
                        Icons.add_rounded,
                        size: 18,
                        color: AssetraPalette.goldBright,
                      ),
                      label: const Text('Register'),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        onChanged: controller.setSearchQuery,
                        decoration: InputDecoration(
                          hintText: 'Search assets, category, location...',
                          prefixIcon: const Icon(Icons.search_rounded),
                          suffixIcon: _searchController.text.isEmpty
                              ? null
                              : IconButton(
                                  onPressed: () {
                                    _searchController.clear();
                                    controller.setSearchQuery('');
                                  },
                                  icon: const Icon(Icons.close_rounded),
                                ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    IconButton.filledTonal(
                      tooltip: 'Filter & Sort',
                      onPressed: () => _openFilterSheet(assetState),
                      style: IconButton.styleFrom(
                        minimumSize: const Size(52, 52),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        backgroundColor: assetState.hasActiveFilters
                            ? AssetraPalette.forestPrimary
                            : (isDark
                                ? AssetraPalette.darkCard
                                : AssetraPalette.mint),
                        foregroundColor: assetState.hasActiveFilters
                            ? AssetraPalette.goldBright
                            : Theme.of(context).colorScheme.onSurface,
                      ),
                      icon: const Icon(Icons.tune_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: const Text('All Categories'),
                          selected: assetState.categoryFilter == null,
                          showCheckmark: false,
                          onSelected: (_) => controller.setCategoryFilter(null),
                        ),
                      ),
                      ...AssetCategory.values.map((category) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(category.label),
                            selected: assetState.categoryFilter == category,
                            showCheckmark: false,
                            onSelected: (_) => controller.setCategoryFilter(category),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                if (filtered.isEmpty)
                  EmptyStateCard(
                    icon: assetState.hasActiveFilters
                        ? Icons.filter_alt_off_rounded
                        : Icons.inventory_2_outlined,
                    title: assetState.hasActiveFilters
                        ? 'No matching assets found'
                        : 'No community assets registered yet',
                    message: assetState.hasActiveFilters
                        ? 'Adjust your search or filter criteria to see registered assets.'
                        : 'Be the first to document a shared local hall, water tank, tool library, or green space.',
                    actionLabel: assetState.hasActiveFilters
                        ? 'Clear Filters'
                        : 'Register First Asset',
                    onAction: assetState.hasActiveFilters
                        ? () {
                            _searchController.clear();
                            controller.clearAllFilters();
                          }
                        : () => context.push('/assets/new'),
                  )
                else
                  for (var i = 0; i < filtered.length; i++) ...[
                    AnimatedEntrance(
                      delay: Duration(milliseconds: 40 * i.clamp(0, 6)),
                      child: _AssetCard(
                        asset: filtered[i],
                        icon: _categoryIcon(filtered[i].category),
                        availabilityColor:
                            _availabilityColor(filtered[i].availability),
                        isDark: isDark,
                        onTap: () => context.push('/assets/${filtered[i].id}'),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AssetCard extends StatelessWidget {
  const _AssetCard({
    required this.asset,
    required this.icon,
    required this.availabilityColor,
    required this.isDark,
    required this.onTap,
  });

  final CommunityAsset asset;
  final IconData icon;
  final Color availabilityColor;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    Widget leadingVisual;
    final imgPath = asset.imagePath;
    if (imgPath != null && imgPath.isNotEmpty && !kIsWeb && File(imgPath).existsSync()) {
      leadingVisual = ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Image.file(
          File(imgPath),
          width: 72,
          height: 72,
          fit: BoxFit.cover,
        ),
      );
    } else {
      leadingVisual = Container(
        width: 72,
        height: 72,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [AssetraPalette.forestRich, AssetraPalette.darkSurface]
                : [AssetraPalette.mint, AssetraPalette.ivory],
          ),
          border: Border.all(color: AssetraPalette.gold.withValues(alpha: 0.35)),
        ),
        child: Icon(
          icon,
          size: 32,
          color: isDark ? AssetraPalette.goldBright : AssetraPalette.forestPrimary,
        ),
      );
    }

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              leadingVisual,
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            asset.name,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        const SizedBox(width: 6),
                        StatusBadge(
                          label: asset.availability.label,
                          color: availabilityColor,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_rounded,
                          size: 14,
                          color: AssetraPalette.gold,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            asset.locationName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        StatusBadge(
                          label: asset.category.label,
                          color: AssetraPalette.sage,
                        ),
                        StatusBadge(
                          label: 'Condition: ${asset.condition.label}',
                          color: AssetraPalette.forestMid,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
