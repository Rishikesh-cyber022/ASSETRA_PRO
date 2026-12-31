import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../domain/entities/community_asset.dart';

/// Returns the semantic Material icon for an [AssetCategory].
IconData assetCategoryIcon(AssetCategory category) {
  return switch (category) {
    AssetCategory.waterAndSanitation => Icons.water_drop_rounded,
    AssetCategory.energyAndSolar => Icons.solar_power_rounded,
    AssetCategory.communitySpace => Icons.domain_rounded,
    AssetCategory.toolsAndEquipment => Icons.handyman_rounded,
    AssetCategory.greenInfrastructure => Icons.park_rounded,
    AssetCategory.emergencyResource => Icons.medical_services_rounded,
  };
}

/// Returns the palette accent color representing an [AssetCategory].
Color assetCategoryColor(AssetCategory category) {
  return switch (category) {
    AssetCategory.waterAndSanitation => AssetraPalette.infoTeal,
    AssetCategory.energyAndSolar => AssetraPalette.gold,
    AssetCategory.communitySpace => AssetraPalette.forestPrimary,
    AssetCategory.toolsAndEquipment => AssetraPalette.forestMid,
    AssetCategory.greenInfrastructure => AssetraPalette.sage,
    AssetCategory.emergencyResource => AssetraPalette.warningAmber,
  };
}

/// Returns the semantic status color for an [AssetAvailability].
Color assetAvailabilityColor(AssetAvailability availability) {
  return switch (availability) {
    AssetAvailability.available => AssetraPalette.forestPrimary,
    AssetAvailability.reserved => AssetraPalette.gold,
    AssetAvailability.inUse => AssetraPalette.infoTeal,
    AssetAvailability.maintenance => AssetraPalette.warningAmber,
  };
}

/// Returns the semantic icon representing an [AssetAvailability].
IconData assetAvailabilityIcon(AssetAvailability availability) {
  return switch (availability) {
    AssetAvailability.available => Icons.check_circle_rounded,
    AssetAvailability.reserved => Icons.bookmark_added_rounded,
    AssetAvailability.inUse => Icons.timelapse_rounded,
    AssetAvailability.maintenance => Icons.build_circle_rounded,
  };
}

/// Returns the semantic color for an [AssetCondition].
Color assetConditionColor(AssetCondition condition) {
  return switch (condition) {
    AssetCondition.excellent => AssetraPalette.forestPrimary,
    AssetCondition.good => AssetraPalette.sage,
    AssetCondition.fair => AssetraPalette.gold,
    AssetCondition.needsRepair => AssetraPalette.warningAmber,
  };
}

/// Modern visual community asset card showcasing image/category banner,
/// overlaid category & availability badges, location coordinates, and condition.
class AssetCard extends StatelessWidget {
  const AssetCard({
    super.key,
    required this.asset,
    required this.onTap,
    this.onMapTap,
  });

  final CommunityAsset asset;
  final VoidCallback onTap;
  final VoidCallback? onMapTap;

  @override
  Widget build(BuildContext context) {
    final brand = context.assetraColors;
    final categoryIcon = assetCategoryIcon(asset.category);
    final categoryColor = assetCategoryColor(asset.category);
    final availabilityColor = assetAvailabilityColor(asset.availability);
    final availabilityIcon = assetAvailabilityIcon(asset.availability);
    final conditionColor = assetConditionColor(asset.condition);

    final imgPath = asset.imagePath;
    final hasFileImage = imgPath != null &&
        imgPath.isNotEmpty &&
        !kIsWeb &&
        File(imgPath).existsSync();

    return Container(
      decoration: BoxDecoration(
        color: brand.cardSurface,
        borderRadius: AppRadius.lgBorder,
        border: Border.all(color: brand.cardBorder),
        boxShadow: AssetraShadows.softCard(isDark: brand.isDark),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: AppRadius.lgBorder,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.lgBorder,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _AssetMediaHeader(
                asset: asset,
                hasFileImage: hasFileImage,
                categoryIcon: categoryIcon,
                categoryColor: categoryColor,
                availabilityColor: availabilityColor,
                availabilityIcon: availabilityIcon,
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            asset.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                        ),
                        AppSpacing.hSm,
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 14,
                            color: brand.mutedText,
                          ),
                        ),
                      ],
                    ),
                    if (asset.description.trim().isNotEmpty) ...[
                      AppSpacing.vXs,
                      Text(
                        asset.description.trim(),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: brand.mutedText,
                              height: 1.35,
                            ),
                      ),
                    ],
                    AppSpacing.vMd,
                    _LocationDetailsBox(
                      locationName: asset.locationName,
                      latitude: asset.latitude,
                      longitude: asset.longitude,
                      onMapTap: onMapTap,
                    ),
                    AppSpacing.vMd,
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        StatusBadge(
                          label: 'Condition: ${asset.condition.label}',
                          icon: Icons.verified_outlined,
                          color: conditionColor,
                        ),
                        _OwnerStewardChip(ownerName: asset.ownerName),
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

class _AssetMediaHeader extends StatelessWidget {
  const _AssetMediaHeader({
    required this.asset,
    required this.hasFileImage,
    required this.categoryIcon,
    required this.categoryColor,
    required this.availabilityColor,
    required this.availabilityIcon,
  });

  final CommunityAsset asset;
  final bool hasFileImage;
  final IconData categoryIcon;
  final Color categoryColor;
  final Color availabilityColor;
  final IconData availabilityIcon;

  @override
  Widget build(BuildContext context) {
    final brand = context.assetraColors;
    final isDark = brand.isDark;
    final pillSurface = isDark
        ? AssetraPalette.forestDeep.withValues(alpha: 0.88)
        : AssetraPalette.surfaceWhite.withValues(alpha: 0.94);

    return SizedBox(
      height: 124,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (hasFileImage)
            Image.file(
              File(asset.imagePath!),
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => _CategoryHeroBackdrop(
                categoryIcon: categoryIcon,
                categoryColor: categoryColor,
                isDark: isDark,
              ),
            )
          else
            _CategoryHeroBackdrop(
              categoryIcon: categoryIcon,
              categoryColor: categoryColor,
              isDark: isDark,
            ),
          if (hasFileImage)
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.14),
                    Colors.black.withValues(alpha: 0.42),
                  ],
                ),
              ),
            ),
          Positioned(
            top: AppSpacing.md,
            left: AppSpacing.md,
            right: AppSpacing.md,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: pillSurface,
                      borderRadius: AppRadius.pillBorder,
                      border: Border.all(
                        color: categoryColor.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          categoryIcon,
                          size: 14,
                          color: isDark
                              ? AssetraPalette.goldBright
                              : categoryColor,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            asset.category.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: isDark
                                  ? AssetraPalette.ivory
                                  : AssetraPalette.forestDeep,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: pillSurface,
                    borderRadius: AppRadius.pillBorder,
                  ),
                  child: StatusBadge(
                    label: asset.availability.label,
                    icon: availabilityIcon,
                    color: availabilityColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryHeroBackdrop extends StatelessWidget {
  const _CategoryHeroBackdrop({
    required this.categoryIcon,
    required this.categoryColor,
    required this.isDark,
  });

  final IconData categoryIcon;
  final Color categoryColor;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [
                  AssetraPalette.forestRich,
                  AssetraPalette.darkSurface,
                ]
              : [
                  AssetraPalette.mint,
                  AssetraPalette.ivory,
                ],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            right: -22,
            bottom: -24,
            child: Icon(
              categoryIcon,
              size: 112,
              color: categoryColor.withValues(alpha: isDark ? 0.14 : 0.10),
            ),
          ),
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 18),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDark
                    ? AssetraPalette.darkCard.withValues(alpha: 0.9)
                    : AssetraPalette.surfaceWhite.withValues(alpha: 0.92),
                border: Border.all(
                  color: AssetraPalette.gold.withValues(alpha: 0.45),
                  width: 1.4,
                ),
                boxShadow: AssetraShadows.softCard(isDark: isDark),
              ),
              child: Icon(
                categoryIcon,
                size: 30,
                color: isDark
                    ? AssetraPalette.goldBright
                    : AssetraPalette.forestPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LocationDetailsBox extends StatelessWidget {
  const _LocationDetailsBox({
    required this.locationName,
    required this.latitude,
    required this.longitude,
    this.onMapTap,
  });

  final String locationName;
  final double latitude;
  final double longitude;
  final VoidCallback? onMapTap;

  @override
  Widget build(BuildContext context) {
    final brand = context.assetraColors;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: brand.subtleSurface,
        borderRadius: AppRadius.smBorder,
        border: Border.all(color: brand.cardBorder),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: brand.goldContainer,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.location_on_rounded,
              size: 16,
              color: AssetraPalette.gold,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  locationName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Icon(
                      Icons.my_location_rounded,
                      size: 12,
                      color: brand.mutedText,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        '${latitude.toStringAsFixed(4)}, ${longitude.toStringAsFixed(4)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: brand.mutedText,
                            ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (onMapTap != null)
            IconButton(
              tooltip: 'View location on map',
              visualDensity: VisualDensity.compact,
              onPressed: onMapTap,
              icon: Icon(
                Icons.map_outlined,
                size: 18,
                color: brand.accentGreen,
              ),
            ),
        ],
      ),
    );
  }
}

class _OwnerStewardChip extends StatelessWidget {
  const _OwnerStewardChip({required this.ownerName});

  final String ownerName;

  @override
  Widget build(BuildContext context) {
    final brand = context.assetraColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: brand.subtleSurface,
        borderRadius: AppRadius.pillBorder,
        border: Border.all(color: brand.cardBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.person_outline_rounded,
            size: 13,
            color: brand.mutedText,
          ),
          const SizedBox(width: 5),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 140),
            child: Text(
              ownerName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: brand.mutedText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
