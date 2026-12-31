import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../../widgets/animated_entrance.dart';
import '../../domain/entities/community_asset.dart';
import '../providers/asset_provider.dart';
import '../widgets/asset_card.dart';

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
              padding: AppSpacing.screenWithFabPadding,
              children: [
                if (widget.header != null) ...[
                  widget.header!,
                  AppSpacing.vLg,
                ],
                AssetraSectionHeader(
                  title: 'Community Asset Register',
                  subtitle:
                      '${filtered.length} of ${assetState.assets.length} registered assets',
                  trailing: FilledButton.icon(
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
                ),
                AppSpacing.vMd,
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
                        final selected = assetState.categoryFilter == category;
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
                            label: Text(category.label),
                            selected: selected,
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
                      offsetY: 0,
                      child: AssetCard(
                        asset: filtered[i],
                        onTap: () => context.push('/assets/${filtered[i].id}'),
                        onMapTap: () => context.push('/map'),
                      ),
                    ),
                    AppSpacing.vMd,
                  ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
