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

/// Community Asset Register list with fast multi-token search, category,
/// location, condition, and availability filters, sorting, and 1-tap clear.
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

  void _clearSearchOnly(AssetController controller) {
    _searchController.clear();
    controller.clearSearch();
  }

  void _clearAll(AssetController controller) {
    _searchController.clear();
    controller.clearAllFilters();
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
                            onPressed: () => _clearAll(controller),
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
                        'Category',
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
                            selected: current.categoryFilter == null,
                            showCheckmark: false,
                            onSelected: (_) => controller.setCategoryFilter(null),
                          ),
                          ...AssetCategory.values.map((cat) {
                            return ChoiceChip(
                              label: Text(cat.label),
                              selected: current.categoryFilter == cat,
                              showCheckmark: false,
                              onSelected: (_) => controller.setCategoryFilter(cat),
                            );
                          }),
                        ],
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
                            onSelected: (_) =>
                                controller.setAvailabilityFilter(null),
                          ),
                          ...AssetAvailability.values.map((av) {
                            return ChoiceChip(
                              label: Text(av.label),
                              selected: current.availabilityFilter == av,
                              showCheckmark: false,
                              onSelected: (_) =>
                                  controller.setAvailabilityFilter(av),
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
                              onSelected: (_) =>
                                  controller.setConditionFilter(cond),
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
    final brand = context.assetraColors;
    final isDark = brand.isDark;
    final filterCount = assetState.activeFilterCount;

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

                // Fast search bar + filter modal badge button.
                Row(
                  children: [
                    Expanded(
                      child: ValueListenableBuilder<TextEditingValue>(
                        valueListenable: _searchController,
                        builder: (context, value, _) {
                          return TextField(
                            controller: _searchController,
                            textInputAction: TextInputAction.search,
                            onChanged: controller.setSearchQuery,
                            decoration: InputDecoration(
                              hintText: 'Search name, location, category, status...',
                              prefixIcon: const Icon(Icons.search_rounded),
                              suffixIcon: value.text.isEmpty
                                  ? null
                                  : IconButton(
                                      tooltip: 'Clear search',
                                      onPressed: () => _clearSearchOnly(controller),
                                      icon: const Icon(Icons.close_rounded),
                                    ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Badge.count(
                      count: filterCount,
                      isLabelVisible: filterCount > 0,
                      backgroundColor: AssetraPalette.gold,
                      textColor: AssetraPalette.forestDeep,
                      child: IconButton.filledTonal(
                        tooltip: 'Filter & Sort',
                        onPressed: () => _openFilterSheet(assetState),
                        style: IconButton.styleFrom(
                          minimumSize: const Size(52, 52),
                          shape: RoundedRectangleBorder(
                            borderRadius: AppRadius.mdBorder,
                          ),
                          backgroundColor: filterCount > 0 || assetState.hasCustomSort
                              ? AssetraPalette.forestPrimary
                              : (isDark
                                  ? AssetraPalette.darkCard
                                  : AssetraPalette.mint),
                          foregroundColor: filterCount > 0 || assetState.hasCustomSort
                              ? AssetraPalette.goldBright
                              : Theme.of(context).colorScheme.onSurface,
                        ),
                        icon: const Icon(Icons.tune_rounded),
                      ),
                    ),
                  ],
                ),
                AppSpacing.vMd,

                // Quick Category chip bar.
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
                AppSpacing.vSm,

                // Inline Sort, Location, Availability, Condition & Clear strip.
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      PopupMenuButton<AssetSortOption>(
                        tooltip: 'Sort assets',
                        initialValue: assetState.sortBy,
                        onSelected: controller.setSortBy,
                        itemBuilder: (context) => AssetSortOption.values
                            .map(
                              (opt) => PopupMenuItem<AssetSortOption>(
                                value: opt,
                                child: _MenuOptionRow(
                                  label: opt.label,
                                  selected: assetState.sortBy == opt,
                                ),
                              ),
                            )
                            .toList(),
                        child: _ToolbarMenuPill(
                          icon: Icons.sort_rounded,
                          label: 'Sort: ${assetState.sortBy.label}',
                          active: assetState.hasCustomSort,
                        ),
                      ),
                      AppSpacing.hSm,
                      PopupMenuButton<_MenuChoice<AssetAvailability?>>(
                        tooltip: 'Filter by availability',
                        onSelected: (choice) =>
                            controller.setAvailabilityFilter(choice.value),
                        itemBuilder: (context) => [
                          PopupMenuItem(
                            value: const _MenuChoice<AssetAvailability?>(null),
                            child: _MenuOptionRow(
                              label: 'All Availability',
                              selected: assetState.availabilityFilter == null,
                            ),
                          ),
                          ...AssetAvailability.values.map(
                            (av) => PopupMenuItem(
                              value: _MenuChoice<AssetAvailability?>(av),
                              child: _MenuOptionRow(
                                label: av.label,
                                selected: assetState.availabilityFilter == av,
                              ),
                            ),
                          ),
                        ],
                        child: _ToolbarMenuPill(
                          icon: Icons.event_available_outlined,
                          label: assetState.availabilityFilter == null
                              ? 'Availability'
                              : 'Availability: ${assetState.availabilityFilter!.label}',
                          active: assetState.availabilityFilter != null,
                        ),
                      ),
                      AppSpacing.hSm,
                      PopupMenuButton<_MenuChoice<AssetCondition?>>(
                        tooltip: 'Filter by condition',
                        onSelected: (choice) =>
                            controller.setConditionFilter(choice.value),
                        itemBuilder: (context) => [
                          PopupMenuItem(
                            value: const _MenuChoice<AssetCondition?>(null),
                            child: _MenuOptionRow(
                              label: 'All Conditions',
                              selected: assetState.conditionFilter == null,
                            ),
                          ),
                          ...AssetCondition.values.map(
                            (cond) => PopupMenuItem(
                              value: _MenuChoice<AssetCondition?>(cond),
                              child: _MenuOptionRow(
                                label: cond.label,
                                selected: assetState.conditionFilter == cond,
                              ),
                            ),
                          ),
                        ],
                        child: _ToolbarMenuPill(
                          icon: Icons.verified_outlined,
                          label: assetState.conditionFilter == null
                              ? 'Condition'
                              : 'Condition: ${assetState.conditionFilter!.label}',
                          active: assetState.conditionFilter != null,
                        ),
                      ),
                      if (assetState.availableLocations.isNotEmpty) ...[
                        AppSpacing.hSm,
                        PopupMenuButton<_MenuChoice<String>>(
                          tooltip: 'Filter by location',
                          onSelected: (choice) =>
                              controller.setLocationFilter(choice.value),
                          itemBuilder: (context) => [
                            PopupMenuItem(
                              value: const _MenuChoice<String>(''),
                              child: _MenuOptionRow(
                                label: 'All Locations',
                                selected: assetState.locationFilter.isEmpty,
                              ),
                            ),
                            ...assetState.availableLocations.map(
                              (loc) => PopupMenuItem(
                                value: _MenuChoice<String>(loc),
                                child: _MenuOptionRow(
                                  label: loc,
                                  selected: assetState.locationFilter == loc,
                                ),
                              ),
                            ),
                          ],
                          child: _ToolbarMenuPill(
                            icon: Icons.location_on_outlined,
                            label: assetState.locationFilter.isEmpty
                                ? 'Location'
                                : 'Location: ${assetState.locationFilter}',
                            active: assetState.locationFilter.isNotEmpty,
                          ),
                        ),
                      ],
                      if (assetState.hasActiveFilters || assetState.hasCustomSort) ...[
                        AppSpacing.hSm,
                        ActionChip(
                          avatar: const Icon(
                            Icons.filter_alt_off_rounded,
                            size: 16,
                            color: AssetraPalette.gold,
                          ),
                          label: const Text('Clear All'),
                          onPressed: () => _clearAll(controller),
                        ),
                      ],
                    ],
                  ),
                ),
                AppSpacing.vLg,

                if (filtered.isEmpty)
                  EmptyStateCard(
                    icon: assetState.hasActiveFilters
                        ? Icons.filter_alt_off_rounded
                        : Icons.inventory_2_outlined,
                    title: assetState.hasActiveFilters
                        ? 'No matching assets found'
                        : 'No community assets registered yet',
                    message: assetState.hasActiveFilters
                        ? 'Adjust or clear your search query and active filters to view registered assets.'
                        : 'Be the first to document a shared local hall, water tank, tool library, or green space.',
                    actionLabel: assetState.hasActiveFilters
                        ? 'Clear Search & Filters'
                        : 'Register First Asset',
                    onAction: assetState.hasActiveFilters
                        ? () => _clearAll(controller)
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

/// Non-null wrapper so selecting "All" in a [PopupMenuButton] always triggers
/// `onSelected` instead of being interpreted by Flutter as menu dismissal.
class _MenuChoice<T> {
  const _MenuChoice(this.value);
  final T value;
}

class _MenuOptionRow extends StatelessWidget {
  const _MenuOptionRow({
    required this.label,
    required this.selected,
  });

  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
            ),
          ),
        ),
        if (selected)
          Icon(
            Icons.check_rounded,
            size: 18,
            color: context.assetraColors.accentGreen,
          ),
      ],
    );
  }
}

class _ToolbarMenuPill extends StatelessWidget {
  const _ToolbarMenuPill({
    required this.icon,
    required this.label,
    required this.active,
  });

  final IconData icon;
  final String label;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final brand = context.assetraColors;
    final bg = active
        ? (brand.isDark ? AssetraPalette.forestRich : AssetraPalette.mint)
        : brand.cardSurface;
    final fg = active
        ? (brand.isDark ? AssetraPalette.goldBright : AssetraPalette.forestPrimary)
        : Theme.of(context).colorScheme.onSurface;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppRadius.smBorder,
        border: Border.all(
          color: active ? brand.accentGreen : brand.cardBorder,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: fg),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: active ? FontWeight.w700 : FontWeight.w600,
              color: fg,
            ),
          ),
          const SizedBox(width: 2),
          Icon(Icons.arrow_drop_down_rounded, size: 18, color: fg),
        ],
      ),
    );
  }
}
