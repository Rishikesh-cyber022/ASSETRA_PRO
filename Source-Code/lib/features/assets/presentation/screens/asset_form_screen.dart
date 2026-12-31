import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../services/core_providers.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../domain/entities/community_asset.dart';
import '../../domain/validators/asset_validators.dart';
import '../providers/asset_provider.dart';
import '../widgets/asset_card.dart';

/// Registration and editing form for Community Assets with photo upload,
/// visual category/condition/availability selectors, GPS coordinates, and
/// complete field validation.
class AssetFormScreen extends ConsumerStatefulWidget {
  const AssetFormScreen({super.key, this.assetId});

  final String? assetId;

  @override
  ConsumerState<AssetFormScreen> createState() => _AssetFormScreenState();
}

class _AssetFormScreenState extends ConsumerState<AssetFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController();
  final _latController = TextEditingController(
    text: AppConstants.defaultLatitude.toStringAsFixed(4),
  );
  final _lngController = TextEditingController(
    text: AppConstants.defaultLongitude.toStringAsFixed(4),
  );

  AssetCategory? _category = AssetCategory.communitySpace;
  AssetCondition? _condition = AssetCondition.good;
  AssetAvailability? _availability = AssetAvailability.available;
  String? _imagePath;
  bool _loadedExisting = false;
  bool _submittedOnce = false;
  bool _isSaving = false;
  CommunityAsset? _existingAsset;

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    _latController.dispose();
    _lngController.dispose();
    super.dispose();
  }

  void _populateIfEditing() {
    if (_loadedExisting || widget.assetId == null) return;
    _loadedExisting = true;
    final found = ref
        .read(assetControllerProvider)
        .assets
        .where((a) => a.id == widget.assetId)
        .firstOrNull;
    if (found == null) return;
    _existingAsset = found;
    _nameController.text = found.name;
    _descriptionController.text = found.description;
    _locationController.text = found.locationName;
    _latController.text = found.latitude.toStringAsFixed(4);
    _lngController.text = found.longitude.toStringAsFixed(4);
    _category = found.category;
    _condition = found.condition;
    _availability = found.availability;
    _imagePath = found.imagePath;
  }

  Future<void> _pickImage({required bool fromCamera}) async {
    final path = await ref
        .read(imagePickerServiceProvider)
        .pickImage(fromCamera: fromCamera);
    if (!mounted) return;
    if (path == null || path.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No photo selected — you can attach one anytime.'),
        ),
      );
      return;
    }
    setState(() => _imagePath = path);
  }

  void _removeImage() {
    setState(() => _imagePath = null);
  }

  void _resetDefaultCoordinates() {
    setState(() {
      _latController.text = AppConstants.defaultLatitude.toStringAsFixed(4);
      _lngController.text = AppConstants.defaultLongitude.toStringAsFixed(4);
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          duration: Duration(seconds: 2),
          content: Text('Loaded community hub reference coordinates.'),
        ),
      );
  }

  Future<void> _submit() async {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    setState(() => _submittedOnce = true);
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fix the highlighted fields before submitting.'),
        ),
      );
      return;
    }
    if (_isSaving) return;

    setState(() => _isSaving = true);
    try {
      final user = ref.read(authControllerProvider).user;
      final lat = double.parse(_latController.text.trim());
      final lng = double.parse(_lngController.text.trim());
      final category = _category!;
      final condition = _condition!;
      final availability = _availability!;

      final existing = _existingAsset;
      if (existing != null) {
        final updated = existing.copyWith(
          name: _nameController.text.trim(),
          category: category,
          description: _descriptionController.text.trim(),
          locationName: _locationController.text.trim(),
          latitude: lat,
          longitude: lng,
          imagePath: _imagePath,
          clearImage: _imagePath == null,
          condition: condition,
          availability: availability,
          updatedAt: DateTime.now(),
        );
        await ref.read(assetControllerProvider.notifier).updateAsset(updated);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Updated "${updated.name}"')),
        );
        context.pop();
        return;
      }

      final created = CommunityAsset(
        id: 'asset_${DateTime.now().microsecondsSinceEpoch}',
        name: _nameController.text.trim(),
        category: category,
        description: _descriptionController.text.trim(),
        locationName: _locationController.text.trim(),
        latitude: lat,
        longitude: lng,
        imagePath: _imagePath,
        condition: condition,
        availability: availability,
        ownerId: user?.id ?? 'anonymous',
        ownerName: user?.name ?? 'Community Member',
        updatedAt: DateTime.now(),
      );

      await ref.read(assetControllerProvider.notifier).addAsset(created);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Registered "${created.name}"')),
      );
      context.pop();
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  String _conditionHint(AssetCondition cond) {
    return switch (cond) {
      AssetCondition.excellent => 'Like new — ready for daily community sharing',
      AssetCondition.good => 'Working well with routine upkeep',
      AssetCondition.fair => 'Functional — occasional maintenance needed',
      AssetCondition.needsRepair => 'Requires inspection or repair before regular use',
    };
  }

  String _availabilityHint(AssetAvailability avail) {
    return switch (avail) {
      AssetAvailability.available => 'Open for residents to access or borrow',
      AssetAvailability.reserved => 'Scheduled or held for an upcoming drive',
      AssetAvailability.inUse => 'Currently checked out or actively operating',
      AssetAvailability.maintenance => 'Temporarily offline during servicing',
    };
  }

  @override
  Widget build(BuildContext context) {
    _populateIfEditing();
    final isEditing = _existingAsset != null;
    final brand = context.assetraColors;
    final selectedCategory = _category ?? AssetCategory.communitySpace;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEditing ? 'Edit Community Asset' : 'Register Community Asset',
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          autovalidateMode: _submittedOnce
              ? AutovalidateMode.onUserInteraction
              : AutovalidateMode.disabled,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              14,
              AppSpacing.xl,
              64,
            ),
            children: [
              // Visual photo upload card.
              _FormSectionCard(
                icon: Icons.add_a_photo_rounded,
                title: 'Asset Image Upload',
                subtitle: 'Attach a clear photo from gallery or camera (optional)',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _ImagePreviewBox(
                      imagePath: _imagePath,
                      category: selectedCategory,
                      onRemove: _removeImage,
                    ),
                    AppSpacing.vMd,
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _pickImage(fromCamera: false),
                            icon: const Icon(Icons.photo_library_rounded),
                            label: const Text('Gallery'),
                          ),
                        ),
                        AppSpacing.hSm,
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _pickImage(fromCamera: true),
                            icon: const Icon(Icons.camera_alt_rounded),
                            label: const Text('Camera'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              AppSpacing.vMd,

              // Asset details & visual category selection.
              _FormSectionCard(
                icon: Icons.inventory_2_rounded,
                title: 'Asset Identity & Category',
                subtitle: 'Clear naming and category help neighbors find resources',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _nameController,
                      textInputAction: TextInputAction.next,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Asset Name',
                        hintText: 'e.g., Ward 4 Rainwater Tank',
                        prefixIcon: Icon(Icons.inventory_2_outlined),
                      ),
                      validator: AssetFormValidators.validateName,
                    ),
                    AppSpacing.vLg,
                    FormField<AssetCategory>(
                      initialValue: _category,
                      validator: AssetFormValidators.validateCategory,
                      builder: (field) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Category',
                              style: Theme.of(context)
                                  .textTheme
                                  .labelLarge
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            AppSpacing.vSm,
                            LayoutBuilder(
                              builder: (context, constraints) {
                                final itemWidth =
                                    (constraints.maxWidth - AppSpacing.sm) / 2;
                                return Wrap(
                                  spacing: AppSpacing.sm,
                                  runSpacing: AppSpacing.sm,
                                  children: AssetCategory.values.map((cat) {
                                    final selected = _category == cat;
                                    final accent = assetCategoryColor(cat);
                                    return SizedBox(
                                      width: itemWidth,
                                      child: _SelectableOptionTile(
                                        icon: assetCategoryIcon(cat),
                                        label: cat.label,
                                        accent: accent,
                                        selected: selected,
                                        onTap: () {
                                          setState(() => _category = cat);
                                          field.didChange(cat);
                                        },
                                      ),
                                    );
                                  }).toList(),
                                );
                              },
                            ),
                            if (field.hasError) ...[
                              AppSpacing.vXs,
                              Text(
                                field.errorText!,
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.error,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ],
                        );
                      },
                    ),
                    AppSpacing.vLg,
                    TextFormField(
                      controller: _descriptionController,
                      maxLines: 3,
                      maxLength: 400,
                      decoration: const InputDecoration(
                        labelText: 'Description & Usage Notes',
                        hintText: 'Capacity, access hours, or special guidelines',
                        prefixIcon: Icon(Icons.description_outlined),
                        alignLabelWithHint: true,
                      ),
                      validator: AssetFormValidators.validateDescription,
                    ),
                  ],
                ),
              ),
              AppSpacing.vMd,

              // Location & coordinates card.
              _FormSectionCard(
                icon: Icons.location_on_rounded,
                title: 'Location & Coordinates',
                subtitle: 'Place name plus coordinates for the Community Map',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _locationController,
                      textInputAction: TextInputAction.next,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Location / Address / Landmark',
                        hintText: 'e.g., East Plaza Community Hall',
                        prefixIcon: Icon(Icons.location_on_rounded),
                      ),
                      validator: AssetFormValidators.validateLocationName,
                    ),
                    AppSpacing.vMd,
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xs,
                      children: [
                        Text(
                          'Map Coordinates (Lat / Lng)',
                          style: Theme.of(context)
                              .textTheme
                              .labelMedium
                              ?.copyWith(color: brand.mutedText),
                        ),
                        TextButton.icon(
                          onPressed: _resetDefaultCoordinates,
                          style: TextButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                          ),
                          icon: const Icon(Icons.my_location_rounded, size: 16),
                          label: const Text('Use Hub Coords'),
                        ),
                      ],
                    ),
                    AppSpacing.vXs,
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _latController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                              signed: true,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Latitude',
                              hintText: '-90 to 90',
                              prefixIcon: Icon(Icons.my_location_rounded),
                            ),
                            validator: AssetFormValidators.validateLatitude,
                          ),
                        ),
                        AppSpacing.hSm,
                        Expanded(
                          child: TextFormField(
                            controller: _lngController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                              signed: true,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Longitude',
                              hintText: '-180 to 180',
                              prefixIcon: Icon(Icons.explore_outlined),
                            ),
                            validator: AssetFormValidators.validateLongitude,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              AppSpacing.vMd,

              // Condition & Availability status selectors with validation.
              _FormSectionCard(
                icon: Icons.verified_rounded,
                title: 'Condition & Availability',
                subtitle: 'Indicate current physical state and sharing status',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FormField<AssetCondition>(
                      initialValue: _condition,
                      validator: AssetFormValidators.validateCondition,
                      builder: (field) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Condition',
                              style: Theme.of(context)
                                  .textTheme
                                  .labelLarge
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            AppSpacing.vSm,
                            LayoutBuilder(
                              builder: (context, constraints) {
                                final itemWidth =
                                    (constraints.maxWidth - AppSpacing.sm) / 2;
                                return Wrap(
                                  spacing: AppSpacing.sm,
                                  runSpacing: AppSpacing.sm,
                                  children: AssetCondition.values.map((cond) {
                                    final selected = _condition == cond;
                                    return SizedBox(
                                      width: itemWidth,
                                      child: _SelectableOptionTile(
                                        icon: Icons.verified_outlined,
                                        label: cond.label,
                                        accent: assetConditionColor(cond),
                                        selected: selected,
                                        onTap: () {
                                          setState(() => _condition = cond);
                                          field.didChange(cond);
                                        },
                                      ),
                                    );
                                  }).toList(),
                                );
                              },
                            ),
                            if (_condition != null) ...[
                              AppSpacing.vXs,
                              Text(
                                _conditionHint(_condition!),
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(color: brand.mutedText),
                              ),
                            ],
                            if (field.hasError) ...[
                              AppSpacing.vXs,
                              Text(
                                field.errorText!,
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.error,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ],
                        );
                      },
                    ),
                    AppSpacing.vLg,
                    FormField<AssetAvailability>(
                      initialValue: _availability,
                      validator: AssetFormValidators.validateAvailability,
                      builder: (field) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Availability Status',
                              style: Theme.of(context)
                                  .textTheme
                                  .labelLarge
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            AppSpacing.vSm,
                            LayoutBuilder(
                              builder: (context, constraints) {
                                final itemWidth =
                                    (constraints.maxWidth - AppSpacing.sm) / 2;
                                return Wrap(
                                  spacing: AppSpacing.sm,
                                  runSpacing: AppSpacing.sm,
                                  children: AssetAvailability.values.map((avail) {
                                    final selected = _availability == avail;
                                    return SizedBox(
                                      width: itemWidth,
                                      child: _SelectableOptionTile(
                                        icon: assetAvailabilityIcon(avail),
                                        label: avail.label,
                                        accent: assetAvailabilityColor(avail),
                                        selected: selected,
                                        onTap: () {
                                          setState(() => _availability = avail);
                                          field.didChange(avail);
                                        },
                                      ),
                                    );
                                  }).toList(),
                                );
                              },
                            ),
                            if (_availability != null) ...[
                              AppSpacing.vXs,
                              Text(
                                _availabilityHint(_availability!),
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(color: brand.mutedText),
                              ),
                            ],
                            if (field.hasError) ...[
                              AppSpacing.vXs,
                              Text(
                                field.errorText!,
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.error,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
              AppSpacing.vXl,
              FilledButton.icon(
                onPressed: _isSaving ? null : _submit,
                icon: _isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(
                        Icons.save_rounded,
                        color: AssetraPalette.goldBright,
                      ),
                label: Text(
                  _isSaving
                      ? 'Saving...'
                      : (isEditing ? 'Update Asset' : 'Register Asset'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FormSectionCard extends StatelessWidget {
  const _FormSectionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final brand = context.assetraColors;
    return Container(
      decoration: BoxDecoration(
        color: brand.cardSurface,
        borderRadius: AppRadius.lgBorder,
        border: Border.all(color: brand.cardBorder),
        boxShadow: AssetraShadows.softCard(isDark: brand.isDark),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.card),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: brand.isDark
                        ? AssetraPalette.darkSurface
                        : AssetraPalette.mint,
                    borderRadius: AppRadius.smBorder,
                  ),
                  child: Icon(
                    icon,
                    size: 20,
                    color: brand.accentGreen,
                  ),
                ),
                AppSpacing.hMd,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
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
            AppSpacing.vLg,
            child,
          ],
        ),
      ),
    );
  }
}

class _ImagePreviewBox extends StatelessWidget {
  const _ImagePreviewBox({
    required this.imagePath,
    required this.category,
    required this.onRemove,
  });

  final String? imagePath;
  final AssetCategory category;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final brand = context.assetraColors;
    final hasPath = imagePath != null && imagePath!.trim().isNotEmpty;
    final hasFileImage = hasPath && !kIsWeb && File(imagePath!).existsSync();

    return Container(
      height: 164,
      decoration: BoxDecoration(
        borderRadius: AppRadius.mdBorder,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: brand.isDark
              ? [AssetraPalette.forestRich, AssetraPalette.darkSurface]
              : [AssetraPalette.mint, AssetraPalette.ivory],
        ),
        border: Border.all(
          color: hasPath
              ? brand.accentGreen.withValues(alpha: 0.55)
              : brand.cardBorder,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (hasFileImage)
            Image.file(
              File(imagePath!),
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => _PlaceholderContent(
                attachedName: imagePath!.split(RegExp(r'[\\/]')).last,
                category: category,
              ),
            )
          else
            _PlaceholderContent(
              attachedName:
                  hasPath ? imagePath!.split(RegExp(r'[\\/]')).last : null,
              category: category,
            ),
          if (hasPath)
            Positioned(
              top: AppSpacing.sm,
              right: AppSpacing.sm,
              child: FilledButton.tonalIcon(
                onPressed: onRemove,
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 34),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  backgroundColor: brand.isDark
                      ? AssetraPalette.forestDeep.withValues(alpha: 0.88)
                      : AssetraPalette.surfaceWhite.withValues(alpha: 0.94),
                ),
                icon: const Icon(Icons.close_rounded, size: 16),
                label: const Text('Remove'),
              ),
            ),
        ],
      ),
    );
  }
}

class _PlaceholderContent extends StatelessWidget {
  const _PlaceholderContent({
    required this.attachedName,
    required this.category,
  });

  final String? attachedName;
  final AssetCategory category;

  @override
  Widget build(BuildContext context) {
    final brand = context.assetraColors;
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: brand.isDark
                  ? AssetraPalette.darkCard.withValues(alpha: 0.9)
                  : AssetraPalette.surfaceWhite.withValues(alpha: 0.92),
              border: Border.all(
                color: AssetraPalette.gold.withValues(alpha: 0.5),
              ),
            ),
            child: Icon(
              attachedName != null
                  ? Icons.check_circle_rounded
                  : assetCategoryIcon(category),
              size: 28,
              color: attachedName != null
                  ? brand.accentGreen
                  : AssetraPalette.gold,
            ),
          ),
          AppSpacing.vSm,
          Text(
            attachedName != null ? 'Photo Attached' : 'Upload Asset Photo',
            style: Theme.of(context)
                .textTheme
                .titleSmall
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 2),
          Text(
            attachedName ?? 'Helps residents recognize this shared resource',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: brand.mutedText),
          ),
        ],
      ),
    );
  }
}

class _SelectableOptionTile extends StatelessWidget {
  const _SelectableOptionTile({
    required this.icon,
    required this.label,
    required this.accent,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color accent;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final brand = context.assetraColors;
    final selectedBg = brand.isDark
        ? AssetraPalette.forestRich.withValues(alpha: 0.65)
        : AssetraPalette.mint.withValues(alpha: 0.72);

    return Material(
      color: selected ? selectedBg : brand.subtleSurface,
      borderRadius: AppRadius.smBorder,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.smBorder,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: AppRadius.smBorder,
            border: Border.all(
              color: selected ? accent : brand.cardBorder,
              width: selected ? 1.6 : 1.0,
            ),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 18,
                color: selected ? accent : brand.mutedText,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                    color: selected
                        ? Theme.of(context).colorScheme.onSurface
                        : brand.mutedText,
                  ),
                ),
              ),
              if (selected)
                Icon(
                  Icons.check_circle_rounded,
                  size: 16,
                  color: accent,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
