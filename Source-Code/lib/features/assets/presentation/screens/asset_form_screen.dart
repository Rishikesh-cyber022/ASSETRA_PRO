import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../services/core_providers.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../domain/entities/community_asset.dart';
import '../providers/asset_provider.dart';

/// Registration and editing form for Community Assets with validation and image upload.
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

  AssetCategory _category = AssetCategory.communitySpace;
  AssetCondition _condition = AssetCondition.good;
  AssetAvailability _availability = AssetAvailability.available;
  String? _imagePath;
  bool _loadedExisting = false;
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
    final path =
        await ref.read(imagePickerServiceProvider).pickImage(fromCamera: fromCamera);
    if (!mounted || path == null) return;
    setState(() => _imagePath = path);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final user = ref.read(authControllerProvider).user;
    final lat = double.tryParse(_latController.text.trim()) ?? AppConstants.defaultLatitude;
    final lng = double.tryParse(_lngController.text.trim()) ?? AppConstants.defaultLongitude;

    final existing = _existingAsset;
    if (existing != null) {
      final updated = existing.copyWith(
        name: _nameController.text.trim(),
        category: _category,
        description: _descriptionController.text.trim(),
        locationName: _locationController.text.trim(),
        latitude: lat,
        longitude: lng,
        imagePath: _imagePath,
        condition: _condition,
        availability: _availability,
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
      category: _category,
      description: _descriptionController.text.trim(),
      locationName: _locationController.text.trim(),
      latitude: lat,
      longitude: lng,
      imagePath: _imagePath,
      condition: _condition,
      availability: _availability,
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
  }

  @override
  Widget build(BuildContext context) {
    _populateIfEditing();
    final isEditing = _existingAsset != null;
    final hasFileImage =
        _imagePath != null && _imagePath!.isNotEmpty && !kIsWeb && File(_imagePath!).existsSync();

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Community Asset' : 'Register Community Asset'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Asset Image',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 10),
                      Container(
                        height: 150,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          color: Theme.of(context).colorScheme.surfaceContainer,
                          border: Border.all(
                            color: Theme.of(context).colorScheme.outlineVariant,
                          ),
                        ),
                        child: hasFileImage
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(18),
                                child: Image.file(
                                  File(_imagePath!),
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                ),
                              )
                            : Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.add_a_photo_rounded,
                                    size: 36,
                                    color: AssetraPalette.gold,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    _imagePath == null
                                        ? 'No photo selected (optional)'
                                        : 'Photo attached',
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _pickImage(fromCamera: false),
                              icon: const Icon(Icons.photo_library_rounded),
                              label: const Text('Gallery'),
                            ),
                          ),
                          const SizedBox(width: 10),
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
              ),
              const SizedBox(height: 14),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Asset Details',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          labelText: 'Asset Name',
                          hintText: 'e.g., Ward 4 Rainwater Tank',
                          prefixIcon: Icon(Icons.inventory_2_outlined),
                        ),
                        validator: (v) => (v == null || v.trim().length < 2)
                            ? 'Enter a valid asset name'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<AssetCategory>(
                        initialValue: _category,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Category',
                          prefixIcon: Icon(Icons.category_outlined),
                        ),
                        items: AssetCategory.values
                            .map((c) => DropdownMenuItem(value: c, child: Text(c.label)))
                            .toList(),
                        onChanged: (val) {
                          if (val != null) setState(() => _category = val);
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _descriptionController,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Description & Usage Notes',
                          hintText: 'Capacity, access hours, or special guidelines',
                          prefixIcon: Icon(Icons.description_outlined),
                        ),
                        validator: (v) => (v == null || v.trim().length < 5)
                            ? 'Provide a brief description'
                            : null,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Location & Status',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _locationController,
                        decoration: const InputDecoration(
                          labelText: 'Location / Address / Landmark',
                          prefixIcon: Icon(Icons.location_on_rounded),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Enter a location name'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      Row(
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
                                prefixIcon: Icon(Icons.my_location_rounded),
                              ),
                              validator: (v) {
                                final d = double.tryParse(v?.trim() ?? '');
                                if (d == null || d < -90 || d > 90) {
                                  return 'Invalid lat';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextFormField(
                              controller: _lngController,
                              keyboardType: const TextInputType.numberWithOptions(
                                decimal: true,
                                signed: true,
                              ),
                              decoration: const InputDecoration(
                                labelText: 'Longitude',
                                prefixIcon: Icon(Icons.explore_outlined),
                              ),
                              validator: (v) {
                                final d = double.tryParse(v?.trim() ?? '');
                                if (d == null || d < -180 || d > 180) {
                                  return 'Invalid lng';
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      DropdownButtonFormField<AssetCondition>(
                        initialValue: _condition,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Condition',
                          prefixIcon: Icon(Icons.verified_outlined),
                        ),
                        items: AssetCondition.values
                            .map((c) => DropdownMenuItem(value: c, child: Text(c.label)))
                            .toList(),
                        onChanged: (val) {
                          if (val != null) setState(() => _condition = val);
                        },
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<AssetAvailability>(
                        initialValue: _availability,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Availability Status',
                          prefixIcon: Icon(Icons.event_available_rounded),
                        ),
                        items: AssetAvailability.values
                            .map((a) => DropdownMenuItem(value: a, child: Text(a.label)))
                            .toList(),
                        onChanged: (val) {
                          if (val != null) setState(() => _availability = val);
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: _submit,
                icon: const Icon(Icons.save_rounded, color: AssetraPalette.goldBright),
                label: Text(isEditing ? 'Update Asset' : 'Register Asset'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
