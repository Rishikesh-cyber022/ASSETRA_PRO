import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../domain/entities/community_asset.dart';
import '../providers/asset_provider.dart';
import '../widgets/asset_card.dart';

/// Detailed community asset management page with authorized edit, delete,
/// condition grading, and availability controls.
class AssetDetailScreen extends ConsumerWidget {
  const AssetDetailScreen({super.key, required this.assetId});

  final String assetId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asset = ref
        .watch(assetControllerProvider)
        .assets
        .where((a) => a.id == assetId)
        .firstOrNull;
    final user = ref.watch(authControllerProvider).user;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (asset == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Asset Details')),
        body: const Center(child: Text('Asset not found or removed.')),
      );
    }

    final canManage = user != null &&
        (user.isAdmin || user.isVolunteerOrAdmin || asset.ownerId == user.id);
    final canDelete = user != null && (user.isAdmin || asset.ownerId == user.id);

    final imgPath = asset.imagePath;
    final hasFileImage =
        imgPath != null && imgPath.isNotEmpty && !kIsWeb && File(imgPath).existsSync();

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
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
          children: [
            Container(
              height: 200,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: const LinearGradient(
                  colors: [AssetraPalette.forestDeep, AssetraPalette.forestPrimary],
                ),
                border: Border.all(
                  color: AssetraPalette.gold.withValues(alpha: 0.4),
                ),
              ),
              child: hasFileImage
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: Image.file(
                        File(imgPath),
                        fit: BoxFit.cover,
                        width: double.infinity,
                      ),
                    )
                  : Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            assetCategoryIcon(asset.category),
                            size: 52,
                            color: AssetraPalette.goldBright,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            asset.category.label,
                            style: const TextStyle(
                              color: AssetraPalette.mint,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
            const SizedBox(height: 18),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      asset.name,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        StatusBadge(
                          label: asset.availability.label,
                          color: assetAvailabilityColor(asset.availability),
                          icon: assetAvailabilityIcon(asset.availability),
                        ),
                        StatusBadge(
                          label: 'Condition: ${asset.condition.label}',
                          color: assetConditionColor(asset.condition),
                          icon: Icons.verified_outlined,
                        ),
                        StatusBadge(
                          label: asset.category.label,
                          color: assetCategoryColor(asset.category),
                          icon: assetCategoryIcon(asset.category),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      asset.description,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const Divider(height: 26),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_rounded,
                          color: AssetraPalette.gold,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${asset.locationName} (${asset.latitude.toStringAsFixed(4)}, ${asset.longitude.toStringAsFixed(4)})',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                        TextButton(
                          onPressed: () => context.push('/map'),
                          child: const Text('View Map'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(
                          Icons.person_outline_rounded,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Registered by ${asset.ownerName}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            if (canManage) ...[
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.tune_rounded,
                            color: isDark
                                ? AssetraPalette.goldBright
                                : AssetraPalette.forestPrimary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Quick Status Management',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Availability',
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: AssetAvailability.values.map((av) {
                          return ChoiceChip(
                            label: Text(av.label),
                            selected: asset.availability == av,
                            showCheckmark: false,
                            onSelected: (_) {
                              ref.read(assetControllerProvider.notifier).updateAsset(
                                    asset.copyWith(
                                      availability: av,
                                      updatedAt: DateTime.now(),
                                    ),
                                  );
                            },
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Condition Grade',
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: AssetCondition.values.map((cond) {
                          return ChoiceChip(
                            label: Text(cond.label),
                            selected: asset.condition == cond,
                            showCheckmark: false,
                            onSelected: (_) {
                              ref.read(assetControllerProvider.notifier).updateAsset(
                                    asset.copyWith(
                                      condition: cond,
                                      updatedAt: DateTime.now(),
                                    ),
                                  );
                            },
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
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
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: const Text('Delete Asset?'),
          content: Text('Remove "${asset.name}" permanently from the register?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
    if (confirmed == true && context.mounted) {
      await ref.read(assetControllerProvider.notifier).deleteAsset(asset.id);
      if (context.mounted) context.pop();
    }
  }
}
