import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../../services/core_providers.dart';
import '../../../auth/domain/entities/app_user.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

/// User profile screen with editable member fields, avatar upload,
/// role permissions overview, offline sync controls, and sign out.
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key, this.header});

  final Widget? header;

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _neighborhoodController = TextEditingController();
  final _bioController = TextEditingController();
  final _skillsController = TextEditingController();

  String _availability = 'Weekends';
  String? _avatarPath;
  bool _seeded = false;

  static const _availabilityOptions = [
    'Weekdays',
    'Weekends',
    'Evenings',
    'On Call / Flexible',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _neighborhoodController.dispose();
    _bioController.dispose();
    _skillsController.dispose();
    super.dispose();
  }

  void _syncControllers(AppUser user) {
    if (_seeded) return;
    _seeded = true;
    _nameController.text = user.name;
    _phoneController.text = user.phone;
    _neighborhoodController.text = user.neighborhood;
    _bioController.text = user.bio;
    _skillsController.text = user.skills.join(', ');
    _availability = _availabilityOptions.contains(user.availability)
        ? user.availability
        : _availabilityOptions.first;
    _avatarPath = user.avatarPath;
  }

  Future<void> _pickAvatar({required bool fromCamera}) async {
    final path =
        await ref.read(imagePickerServiceProvider).pickImage(fromCamera: fromCamera);
    if (!mounted || path == null) return;
    setState(() => _avatarPath = path);
  }

  Future<void> _saveProfile(AppUser user) async {
    if (!_formKey.currentState!.validate()) return;
    final parsedSkills = _skillsController.text
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    final updated = user.copyWith(
      name: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      neighborhood: _neighborhoodController.text.trim(),
      bio: _bioController.text.trim(),
      skills: parsedSkills,
      availability: _availability,
      avatarPath: _avatarPath,
    );

    await ref.read(authControllerProvider.notifier).updateProfile(updated);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile updated and cached locally')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);
    final user = auth.user;
    final syncState = ref.watch(connectivitySyncProvider);
    final firebase = ref.watch(firebaseServiceProvider);
    final themeMode = ref.watch(themeModeProvider);

    if (user == null) {
      return Center(
        child: FilledButton(
          onPressed: () => context.go('/login'),
          child: const Text('Sign in to view profile'),
        ),
      );
    }

    _syncControllers(user);

    ImageProvider? avatarProvider;
    if (_avatarPath != null && _avatarPath!.isNotEmpty && !kIsWeb) {
      final file = File(_avatarPath!);
      if (file.existsSync()) {
        avatarProvider = FileImage(file);
      }
    }

    return SafeArea(
      child: Form(
        key: _formKey,
        child: ListView(
          padding: AppSpacing.screenPadding,
          children: [
            if (widget.header != null) ...[
              widget.header!,
              AppSpacing.vLg,
            ],
            const AssetraSectionHeader(
              title: 'Profile & Settings',
              subtitle: 'Manage role profile, appearance, and offline sync',
            ),
            AppSpacing.vMd,
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Stack(
                          children: [
                            CircleAvatar(
                              radius: 36,
                              backgroundColor: AssetraPalette.forestPrimary,
                              backgroundImage: avatarProvider,
                              child: avatarProvider == null
                                  ? Text(
                                      user.name.isEmpty
                                          ? 'A'
                                          : user.name[0].toUpperCase(),
                                      style: const TextStyle(
                                        color: AssetraPalette.goldBright,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 26,
                                      ),
                                    )
                                  : null,
                            ),
                            Positioned(
                              right: -4,
                              bottom: -4,
                              child: IconButton.filled(
                                onPressed: () => _pickAvatar(fromCamera: false),
                                style: IconButton.styleFrom(
                                  backgroundColor: AssetraPalette.gold,
                                  foregroundColor: AssetraPalette.forestDeep,
                                  minimumSize: const Size(32, 32),
                                  padding: EdgeInsets.zero,
                                ),
                                icon: const Icon(Icons.photo_camera_rounded, size: 16),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user.name,
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                user.email,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: [
                                  StatusBadge(
                                    label: user.role.label,
                                    color: user.isAdmin
                                        ? AssetraPalette.gold
                                        : AssetraPalette.forestPrimary,
                                    icon: Icons.verified_user_rounded,
                                  ),
                                  if (user.isGuest)
                                    const StatusBadge(
                                      label: 'Guest Session',
                                      color: AssetraPalette.sage,
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      user.role.description,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    if (user.isAdmin) ...[
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: () => context.push('/admin'),
                          icon: const Icon(
                            Icons.admin_panel_settings_rounded,
                            color: AssetraPalette.goldBright,
                          ),
                          label: const Text('Open Admin Dashboard'),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Edit Member Information',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Full Name',
                        prefixIcon: Icon(Icons.person_outline_rounded),
                      ),
                      validator: (v) => (v == null || v.trim().length < 2)
                          ? 'Enter your name'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'Phone / Contact',
                        prefixIcon: Icon(Icons.phone_outlined),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _neighborhoodController,
                      decoration: const InputDecoration(
                        labelText: 'Neighborhood / Ward',
                        prefixIcon: Icon(Icons.location_on_outlined),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _skillsController,
                      decoration: const InputDecoration(
                        labelText: 'Skills (comma-separated)',
                        hintText: 'Plumbing, First Aid, Solar Tech',
                        prefixIcon: Icon(Icons.handyman_outlined),
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: _availability,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Volunteer Availability',
                        prefixIcon: Icon(Icons.schedule_rounded),
                      ),
                      items: _availabilityOptions
                          .map((opt) => DropdownMenuItem(value: opt, child: Text(opt)))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _availability = val);
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _bioController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Community Bio',
                        prefixIcon: Icon(Icons.notes_rounded),
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: () => _saveProfile(user),
                      icon: const Icon(Icons.save_rounded, color: AssetraPalette.goldBright),
                      label: const Text('Save Profile'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Appearance & Sync Status',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    SegmentedButton<ThemeMode>(
                      segments: const [
                        ButtonSegment(
                          value: ThemeMode.system,
                          label: Text('System'),
                          icon: Icon(Icons.brightness_auto_rounded),
                        ),
                        ButtonSegment(
                          value: ThemeMode.light,
                          label: Text('Light'),
                          icon: Icon(Icons.light_mode_rounded),
                        ),
                        ButtonSegment(
                          value: ThemeMode.dark,
                          label: Text('Dark'),
                          icon: Icon(Icons.dark_mode_rounded),
                        ),
                      ],
                      selected: {themeMode},
                      onSelectionChanged: (modes) =>
                          ref.read(themeModeProvider.notifier).setThemeMode(modes.first),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Icon(
                          syncState.isOnline
                              ? Icons.cloud_done_rounded
                              : Icons.cloud_off_rounded,
                          color: syncState.isOnline
                              ? AssetraPalette.forestPrimary
                              : AssetraPalette.warningAmber,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                syncState.isOnline ? 'Online Mode' : 'Offline Mode',
                                style: const TextStyle(fontWeight: FontWeight.w700),
                              ),
                              Text(
                                '${firebase.statusMessage} · ${syncState.pendingCount} pending sync',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        if (syncState.pendingCount > 0)
                          TextButton(
                            onPressed: () => ref
                                .read(connectivitySyncProvider.notifier)
                                .syncPendingChanges(),
                            child: const Text('Sync Now'),
                          ),
                      ],
                    ),
                    if (!firebase.isConfigured) ...[
                      const SizedBox(height: 10),
                      ExpansionTile(
                        tilePadding: EdgeInsets.zero,
                        title: const Text(
                          'Firebase Configuration Instructions',
                          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
                        ),
                        children: [
                          Text(
                            AppConstants.firebaseSetupInstructions,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () async {
                await ref.read(authControllerProvider.notifier).signOut();
                if (!context.mounted) return;
                context.go('/login');
              },
              icon: const Icon(Icons.logout_rounded),
              label: const Text('Sign Out / Switch Account'),
            ),
          ],
        ),
      ),
    );
  }
}
