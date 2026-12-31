import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../domain/entities/community_asset.dart';
import '../providers/asset_provider.dart';
import '../widgets/asset_card.dart';

/// Detailed community asset page showcasing photo preview with fullscreen zoom,
/// full metadata, live availability/condition controls, and role-gated edit/delete.
class AssetDetailScreen extends ConsumerWidget {
  const AssetDetailScreen({super.key, required this.assetId});

  final String assetId;

  String _accessRoleLabel({
    required bool isAdmin,
    required bool isVolunteerOrAdmin,
  }) {
    if (isAdmin) return 'Admin Access';
    if (isVolunteerOrAdmin) return 'Volunteer Steward';
    return 'Owner Access';
  }

  String _availabilitySummary(AssetAvailability availability) {
    return switch (availability) {
      AssetAvailability.available =>
        'Ready and open for neighborhood access or reservation.',
      AssetAvailability.reserved =>
        'Currently held for an upcoming community drive or booking.',
      AssetAvailability.inUse =>
        'Actively deployed or in operation across the neighborhood.',
      AssetAvailability.maintenance =>
        'Temporarily offline while inspection or servicing is completed.',
    };
  }

  void _openImagePreview(BuildContext context, CommunityAsset asset) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return Dialog.fullscreen(
          backgroundColor: Colors.black.withValues(alpha: 0.94),
          child: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.sm,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          asset.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AssetraPalette.surfaceWhite,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Close preview',
                        onPressed: () => Navigator.of(dialogContext).pop(),
                        icon: const Icon(
                          Icons.close_rounded,
                          color: AssetraPalette.surfaceWhite,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Center(
                    child: InteractiveViewer(
                      minScale: 0.8,
                      maxScale: 4.0,
                      child: Image.file(
                        File(asset.imagePath!),
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Text(
                    '${asset.category.label} · ${asset.locationName}',
                    style: const TextStyle(
                      color: AssetraPalette.mint,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    CommunityAsset asset,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: AppRadius.xlBorder),
          icon: const Icon(
            Icons.delete_forever_rounded,
            color: AssetraPalette.dangerCrimson,
            size: 32,
          ),
          title: const Text('Delete Asset?'),
          content: Text(
            'Remove "${asset.name}" permanently from the Community Asset Register?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AssetraPalette.dangerCrimson,
                foregroundColor: AssetraPalette.surfaceWhite,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
    if (confirmed == true && context.mounted) {
      await ref.read(assetControllerProvider.notifier).deleteAsset(asset.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Removed "${asset.name}" from register')),
        );
        context.pop();
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asset = ref
        .watch(assetControllerProvider)
        .assets
        .where((a) => a.id == assetId)
        .firstOrNull;
    final user = ref.watch(authControllerProvider).user;
    final brand = context.assetraColors;

    if (asset == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Asset Details')),
        body: const Center(child: Text('Asset not found or removed.')),
      );
    }

    final isOwner = user != null && user.id == asset.ownerId;
    final canManage =
        user != null && (user.isAdmin || user.isVolunteerOrAdmin || isOwner);
    final canDelete = user != null && (user.isAdmin || isOwner);

    final imgPath = asset.imagePath;
    final hasFileImage = imgPath != null &&
        imgPath.isNotEmpty &&
        !kIsWeb &&
        File(imgPath).existsSync();
    final availabilityColor = assetAvailabilityColor(asset.availability);
    final availabilityIcon = assetAvailabilityIcon(asset.availability);
    final conditionColor = assetConditionColor(asset.condition);
    final categoryIcon = assetCategoryIcon(asset.category);
    final categoryColor = assetCategoryColor(asset.category);
    final formattedUpdated =
        DateFormat('MMM d, y · h:mm a').format(asset.updatedAt);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Asset Details'),
        actions: [
          if (canManage)
            IconButton(
              tooltip: 'Edit Asset',
              onPressed: () => context.push('/assets/${asset.id}/edit'),
              icon: const Icon(Icons.edit_rounded),
            ),
          if (canDelete)
            IconButton(
              tooltip: 'Delete Asset',
              onPressed: () => _confirmDelete(context, ref, asset),
              icon: const Icon(Icons.delete_outline_rounded),
            ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            10,
            AppSpacing.xl,
            32,
          ),
          children: [
            // Hero image preview with fullscreen zoom & category/availability pills.
            _AssetHeroPreview(
              asset: asset,
              hasFileImage: hasFileImage,
              canManage: canManage,
              categoryIcon: categoryIcon,
              categoryColor: categoryColor,
              availabilityColor: availabilityColor,
              availabilityIcon: availabilityIcon,
              onPreviewTap: hasFileImage
                  ? () => _openImagePreview(context, asset)
                  : null,
              onAttachPhotoTap: canManage
                  ? () => context.push('/assets/${asset.id}/edit')
                  : null,
            ),
            AppSpacing.vLg,

            // Primary asset title, availability highlight, and description card.
            Container(
              decoration: BoxDecoration(
                color: brand.cardSurface,
                borderRadius: AppRadius.lgBorder,
                border: Border.all(color: brand.cardBorder),
                boxShadow: AssetraShadows.softCard(isDark: brand.isDark),
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      asset.name,
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    AppSpacing.vSm,
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: [
                        StatusBadge(
                          label: asset.availability.label,
                          color: availabilityColor,
                          icon: availabilityIcon,
                        ),
                        StatusBadge(
                          label: 'Condition: ${asset.condition.label}',
                          color: conditionColor,
                          icon: Icons.verified_outlined,
                        ),
                        StatusBadge(
                          label: asset.category.label,
                          color: categoryColor,
                          icon: categoryIcon,
                        ),
                      ],
                    ),
                    AppSpacing.vLg,
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: availabilityColor.withValues(
                          alpha: brand.isDark ? 0.18 : 0.08,
                        ),
                        borderRadius: AppRadius.smBorder,
                        border: Border.all(
                          color: availabilityColor.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            availabilityIcon,
                            size: 18,
                            color: availabilityColor,
                          ),
                          AppSpacing.hSm,
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Availability: ${asset.availability.label}',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: brand.isDark
                                        ? AssetraPalette.ivory
                                        : availabilityColor,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _availabilitySummary(asset.availability),
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(color: brand.mutedText),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    AppSpacing.vLg,
                    Text(
                      'About This Asset',
                      style: Theme.of(context)
                          .textTheme
                          .labelLarge
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    AppSpacing.vXs,
                    Text(
                      asset.description,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            height: 1.45,
                          ),
                    ),
                  ],
                ),
              ),
            ),
            AppSpacing.vLg,

            // Complete Asset Information & Coordinates card.
            Container(
              decoration: BoxDecoration(
                color: brand.cardSurface,
                borderRadius: AppRadius.lgBorder,
                border: Border.all(color: brand.cardBorder),
                boxShadow: AssetraShadows.softCard(isDark: brand.isDark),
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          size: 20,
                          color: brand.accentGreen,
                        ),
                        AppSpacing.hSm,
                        Expanded(
                          child: Text(
                            'Complete Information',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                        ),
                      ],
                    ),
                    AppSpacing.vMd,
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: brand.subtleSurface,
                        borderRadius: AppRadius.smBorder,
                        border: Border.all(color: brand.cardBorder),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: brand.goldContainer,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.location_on_rounded,
                              color: AssetraPalette.gold,
                              size: 20,
                            ),
                          ),
                          AppSpacing.hMd,
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  asset.locationName,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'GPS: ${asset.latitude.toStringAsFixed(4)}, ${asset.longitude.toStringAsFixed(4)}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(color: brand.mutedText),
                                ),
                              ],
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () => context.push('/map'),
                            icon: const Icon(Icons.map_outlined, size: 17),
                            label: const Text('Map'),
                          ),
                        ],
                      ),
                    ),
                    AppSpacing.vMd,
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final tileWidth =
                            (constraints.maxWidth - AppSpacing.sm) / 2;
                        return Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.sm,
                          children: [
                            SizedBox(
                              width: tileWidth,
                              child: _DetailFactTile(
                                icon: Icons.person_outline_rounded,
                                label: 'Registered By',
                                value: asset.ownerName,
                              ),
                            ),
                            SizedBox(
                              width: tileWidth,
                              child: _DetailFactTile(
                                icon: categoryIcon,
                                label: 'Category',
                                value: asset.category.label,
                              ),
                            ),
                            SizedBox(
                              width: tileWidth,
                              child: _DetailFactTile(
                                icon: Icons.schedule_rounded,
                                label: 'Last Updated',
                                value: formattedUpdated,
                              ),
                            ),
                            SizedBox(
                              width: tileWidth,
                              child: _DetailFactTile(
                                icon: Icons.tag_rounded,
                                label: 'Asset ID',
                                value: asset.id,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),

            if (canManage) ...[
              AppSpacing.vLg,
              Container(
                decoration: BoxDecoration(
                  color: brand.cardSurface,
                  borderRadius: AppRadius.lgBorder,
                  border: Border.all(color: brand.cardBorder),
                  boxShadow: AssetraShadows.softCard(isDark: brand.isDark),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.xs,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.tune_rounded,
                                color: brand.accentGreen,
                              ),
                              AppSpacing.hSm,
                              Flexible(
                                child: Text(
                                  'Quick Status Management',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w800),
                                ),
                              ),
                            ],
                          ),
                          StatusBadge(
                            label: _accessRoleLabel(
                              isAdmin: user.isAdmin,
                              isVolunteerOrAdmin: user.isVolunteerOrAdmin,
                            ),
                            color: AssetraPalette.gold,
                            icon: Icons.verified_user_rounded,
                          ),
                        ],
                      ),
                      AppSpacing.vMd,
                      Text(
                        'Availability Status',
                        style: Theme.of(context)
                            .textTheme
                            .labelLarge
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      AppSpacing.vSm,
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        children: AssetAvailability.values.map((av) {
                          final selected = asset.availability == av;
                          return ChoiceChip(
                            avatar: Icon(
                              assetAvailabilityIcon(av),
                              size: 16,
                              color: selected
                                  ? AssetraPalette.surfaceWhite
                                  : assetAvailabilityColor(av),
                            ),
                            label: Text(av.label),
                            selected: selected,
                            showCheckmark: false,
                            onSelected: (_) async {
                              await ref
                                  .read(assetControllerProvider.notifier)
                                  .updateAsset(
                                    asset.copyWith(
                                      availability: av,
                                      updatedAt: DateTime.now(),
                                    ),
                                  );
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context)
                                ..hideCurrentSnackBar()
                                ..showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Availability updated to ${av.label}',
                                    ),
                                  ),
                                );
                            },
                          );
                        }).toList(),
                      ),
                      AppSpacing.vMd,
                      Text(
                        'Condition Grade',
                        style: Theme.of(context)
                            .textTheme
                            .labelLarge
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      AppSpacing.vSm,
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        children: AssetCondition.values.map((cond) {
                          final selected = asset.condition == cond;
                          return ChoiceChip(
                            label: Text(cond.label),
                            selected: selected,
                            showCheckmark: false,
                            onSelected: (_) async {
                              await ref
                                  .read(assetControllerProvider.notifier)
                                  .updateAsset(
                                    asset.copyWith(
                                      condition: cond,
                                      updatedAt: DateTime.now(),
                                    ),
                                  );
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context)
                                ..hideCurrentSnackBar()
                                ..showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Condition graded as ${cond.label}',
                                    ),
                                  ),
                                );
                            },
                          );
                        }).toList(),
                      ),
                      AppSpacing.vLg,
                      const Divider(),
                      AppSpacing.vMd,
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final stacked = constraints.maxWidth < 360;
                          final itemWidth = !canDelete || stacked
                              ? constraints.maxWidth
                              : (constraints.maxWidth - AppSpacing.sm) / 2;
                          return Wrap(
                            spacing: AppSpacing.sm,
                            runSpacing: AppSpacing.sm,
                            children: [
                              SizedBox(
                                width: itemWidth,
                                child: FilledButton.icon(
                                  onPressed: () =>
                                      context.push('/assets/${asset.id}/edit'),
                                  icon: const Icon(Icons.edit_rounded, size: 18),
                                  label: const Text('Edit Asset'),
                                ),
                              ),
                              if (canDelete)
                                SizedBox(
                                  width: itemWidth,
                                  child: OutlinedButton.icon(
                                    onPressed: () =>
                                        _confirmDelete(context, ref, asset),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor:
                                          AssetraPalette.dangerCrimson,
                                      side: BorderSide(
                                        color: AssetraPalette.dangerCrimson
                                            .withValues(alpha: 0.45),
                                      ),
                                    ),
                                    icon: const Icon(
                                      Icons.delete_outline_rounded,
                                      size: 18,
                                    ),
                                    label: const Text('Delete Asset'),
                                  ),
                                ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ] else ...[
              AppSpacing.vLg,
              Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: brand.subtleSurface,
                  borderRadius: AppRadius.lgBorder,
                  border: Border.all(color: brand.cardBorder),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.lock_outline_rounded,
                      color: brand.mutedText,
                    ),
                    AppSpacing.hMd,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'View-only access',
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Volunteers, asset stewards, or admins can edit or delete this asset. Spot an issue?',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(color: brand.mutedText),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () => context.push('/needs'),
                      child: const Text('Report Need'),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _AssetHeroPreview extends StatelessWidget {
  const _AssetHeroPreview({
    required this.asset,
    required this.hasFileImage,
    required this.canManage,
    required this.categoryIcon,
    required this.categoryColor,
    required this.availabilityColor,
    required this.availabilityIcon,
    this.onPreviewTap,
    this.onAttachPhotoTap,
  });

  final CommunityAsset asset;
  final bool hasFileImage;
  final bool canManage;
  final IconData categoryIcon;
  final Color categoryColor;
  final Color availabilityColor;
  final IconData availabilityIcon;
  final VoidCallback? onPreviewTap;
  final VoidCallback? onAttachPhotoTap;

  @override
  Widget build(BuildContext context) {
    final brand = context.assetraColors;
    final pillSurface = brand.isDark
        ? AssetraPalette.forestDeep.withValues(alpha: 0.88)
        : AssetraPalette.surfaceWhite.withValues(alpha: 0.94);

    return Container(
      height: 224,
      decoration: BoxDecoration(
        borderRadius: AppRadius.xlBorder,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: brand.isDark
              ? [AssetraPalette.forestDeep, AssetraPalette.forestPrimary]
              : [AssetraPalette.forestRich, AssetraPalette.forestPrimary],
        ),
        border: Border.all(
          color: AssetraPalette.gold.withValues(alpha: 0.45),
        ),
        boxShadow: AssetraShadows.heroCard(),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPreviewTap,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (hasFileImage)
                Image.file(
                  File(asset.imagePath!),
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => _MissingPhotoFallback(
                    categoryIcon: categoryIcon,
                    categoryLabel: asset.category.label,
                  ),
                )
              else
                _MissingPhotoFallback(
                  categoryIcon: categoryIcon,
                  categoryLabel: asset.category.label,
                ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: hasFileImage ? 0.16 : 0.06),
                      Colors.black.withValues(alpha: hasFileImage ? 0.52 : 0.34),
                    ],
                  ),
                ),
              ),
              if (hasFileImage && onPreviewTap != null)
                Positioned(
                  top: AppSpacing.md,
                  right: AppSpacing.md,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: pillSurface,
                      borderRadius: AppRadius.pillBorder,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.zoom_in_rounded,
                          size: 16,
                          color: brand.isDark
                              ? AssetraPalette.goldBright
                              : AssetraPalette.forestPrimary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Preview',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: brand.isDark
                                ? AssetraPalette.ivory
                                : AssetraPalette.forestDeep,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else if (!hasFileImage && canManage && onAttachPhotoTap != null)
                Positioned(
                  top: AppSpacing.md,
                  right: AppSpacing.md,
                  child: InkWell(
                    onTap: onAttachPhotoTap,
                    borderRadius: AppRadius.pillBorder,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: pillSurface,
                        borderRadius: AppRadius.pillBorder,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.add_a_photo_rounded,
                            size: 15,
                            color: brand.isDark
                                ? AssetraPalette.goldBright
                                : AssetraPalette.forestPrimary,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            'Add Photo',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: brand.isDark
                                  ? AssetraPalette.ivory
                                  : AssetraPalette.forestDeep,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              Positioned(
                left: AppSpacing.md,
                right: AppSpacing.md,
                bottom: AppSpacing.md,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              categoryIcon,
                              size: 14,
                              color: brand.isDark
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
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: brand.isDark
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
                        color: availabilityColor,
                        icon: availabilityIcon,
                      ),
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

class _MissingPhotoFallback extends StatelessWidget {
  const _MissingPhotoFallback({
    required this.categoryIcon,
    required this.categoryLabel,
  });

  final IconData categoryIcon;
  final String categoryLabel;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.12),
              border: Border.all(
                color: AssetraPalette.goldBright.withValues(alpha: 0.5),
              ),
            ),
            child: Icon(
              categoryIcon,
              size: 42,
              color: AssetraPalette.goldBright,
            ),
          ),
          AppSpacing.vSm,
          Text(
            categoryLabel,
            style: const TextStyle(
              color: AssetraPalette.mint,
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'No photograph uploaded yet',
            style: TextStyle(
              color: AssetraPalette.surfaceWhite.withValues(alpha: 0.72),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailFactTile extends StatelessWidget {
  const _DetailFactTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final brand = context.assetraColors;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: brand.subtleSurface,
        borderRadius: AppRadius.smBorder,
        border: Border.all(color: brand.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: brand.mutedText),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context)
                      .textTheme
                      .labelSmall
                      ?.copyWith(color: brand.mutedText),
                ),
              ),
            ],
          ),
          AppSpacing.vXs,
          Text(
            value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
