import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../../widgets/animated_entrance.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../domain/entities/volunteer_profile.dart';
import '../providers/volunteer_provider.dart';
import '../widgets/volunteer_card.dart';

/// Volunteer directory displaying verified profiles, skills, availability,
/// contact details, and quick registration for community participation.
class VolunteersScreen extends ConsumerStatefulWidget {
  const VolunteersScreen({super.key, this.header});

  final Widget? header;

  @override
  ConsumerState<VolunteersScreen> createState() => _VolunteersScreenState();
}

class _VolunteersScreenState extends ConsumerState<VolunteersScreen> {
  final _searchController = TextEditingController();
  bool _onlyAvailable = false;
  String? _skillFilter;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearFilters() {
    setState(() {
      _searchController.clear();
      _onlyAvailable = false;
      _skillFilter = null;
    });
  }

  Future<void> _confirmRemoveVolunteer(VolunteerProfile profile) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: AppRadius.xlBorder),
          title: const Text('Remove Volunteer Profile?'),
          content: Text('Remove "${profile.name}" from the Volunteer Directory?'),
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
              child: const Text('Remove'),
            ),
          ],
        );
      },
    );
    if (confirmed == true && mounted) {
      await ref
          .read(volunteerControllerProvider.notifier)
          .removeVolunteer(profile.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Removed "${profile.name}"')),
        );
      }
    }
  }

  void _openRegisterVolunteerDialog() {
    final user = ref.read(authControllerProvider).user;
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: user?.name ?? '');
    final skillsCtrl = TextEditingController(
      text: user?.skills.join(', ') ?? '',
    );
    final wardCtrl = TextEditingController(text: user?.neighborhood ?? '');
    final contactCtrl = TextEditingController(
      text: user?.phone.isNotEmpty == true ? user!.phone : (user?.email ?? ''),
    );
    String availability = AppConstants.normalizeSchedule(user?.availability);
    final existingProfile = ref
        .read(volunteerControllerProvider)
        .where((v) => v.userId == user?.id)
        .firstOrNull;
    bool availableNow = existingProfile?.isAvailableNow ?? true;
    var submittedOnce = false;
    var isSaving = false;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.sheet)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return SafeArea(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.xl,
                  4,
                  AppSpacing.xl,
                  MediaQuery.of(context).viewInsets.bottom + AppSpacing.xxl,
                ),
                child: Form(
                  key: formKey,
                  autovalidateMode: submittedOnce
                      ? AutovalidateMode.onUserInteraction
                      : AutovalidateMode.disabled,
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Join Volunteer Directory',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: nameCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Full Name',
                            prefixIcon: Icon(Icons.person_outline_rounded),
                          ),
                          validator: (v) =>
                              (v == null || v.trim().length < 2) ? 'Enter name' : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: skillsCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Skills (comma-separated)',
                            hintText: 'Water Plumbing, First Aid, Carpentry',
                            prefixIcon: Icon(Icons.handyman_outlined),
                          ),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'List at least one skill'
                              : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: wardCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Neighborhood / Ward',
                            prefixIcon: Icon(Icons.location_on_outlined),
                          ),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Enter neighborhood'
                              : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: contactCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Contact Phone or Email',
                            prefixIcon: Icon(Icons.contact_mail_outlined),
                          ),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Provide contact information'
                              : null,
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          initialValue:
                              AppConstants.normalizeSchedule(availability),
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Preferred Schedule',
                            prefixIcon: Icon(Icons.schedule_rounded),
                          ),
                          items: AppConstants.volunteerScheduleOptions
                              .map(
                                (opt) => DropdownMenuItem(
                                  value: opt,
                                  child: Text(opt),
                                ),
                              )
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setModalState(() => availability = v);
                          },
                        ),
                        const SizedBox(height: 8),
                        SwitchListTile.adaptive(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Available for active drives'),
                          value: availableNow,
                          onChanged: (v) => setModalState(() => availableNow = v),
                        ),
                        const SizedBox(height: 12),
                        FilledButton.icon(
                          onPressed: isSaving
                              ? null
                              : () async {
                                  setModalState(() => submittedOnce = true);
                                  if (!formKey.currentState!.validate()) return;
                                  setModalState(() => isSaving = true);
                                  final profile = VolunteerProfile(
                                    id: existingProfile?.id ??
                                        'vol_${user?.id ?? DateTime.now().microsecondsSinceEpoch}',
                                    userId: user?.id ?? 'guest',
                                    name: nameCtrl.text.trim(),
                                    skills: skillsCtrl.text
                                        .split(',')
                                        .map((e) => e.trim())
                                        .where((e) => e.isNotEmpty)
                                        .toList(),
                                    availability: availability,
                                    neighborhood: wardCtrl.text.trim(),
                                    contactInfo: contactCtrl.text.trim(),
                                    isAvailableNow: availableNow,
                                    activitiesCompleted:
                                        existingProfile?.activitiesCompleted ?? 0,
                                  );
                                  await ref
                                      .read(volunteerControllerProvider.notifier)
                                      .upsertVolunteer(profile);
                                  if (sheetContext.mounted) {
                                    Navigator.of(sheetContext).pop();
                                  }
                                  if (mounted) {
                                    ScaffoldMessenger.of(this.context)
                                      ..hideCurrentSnackBar()
                                      ..showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            'Saved volunteer profile for ${profile.name}',
                                          ),
                                        ),
                                      );
                                  }
                                },
                          icon: const Icon(
                            Icons.volunteer_activism_rounded,
                            color: AssetraPalette.goldBright,
                          ),
                          label: Text(
                            isSaving ? 'Saving...' : 'Save Volunteer Profile',
                          ),
                        ),
                      ],
                    ),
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
    final user = ref.watch(authControllerProvider).user;
    final volunteers = ref.watch(volunteerControllerProvider);
    final allSkills = volunteers
        .expand((v) => v.skills)
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toSet()
        .toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));

    final tokens = _searchController.text
        .trim()
        .toLowerCase()
        .split(RegExp(r'\s+'))
        .where((t) => t.isNotEmpty)
        .toList();

    final filtered = volunteers.where((v) {
      if (_onlyAvailable && !v.isAvailableNow) return false;
      if (_skillFilter != null &&
          !v.skills.any((s) => s.toLowerCase() == _skillFilter!.toLowerCase())) {
        return false;
      }
      if (tokens.isEmpty) return true;
      final index = [
        v.name,
        v.neighborhood,
        v.availability,
        ...v.skills,
      ].join(' ').toLowerCase();
      for (final token in tokens) {
        if (!index.contains(token)) return false;
      }
      return true;
    }).toList();

    final hasFilters = _searchController.text.trim().isNotEmpty ||
        _onlyAvailable ||
        _skillFilter != null;

    return Scaffold(
      appBar: widget.header == null ? AppBar(title: const Text('Volunteers')) : null,
      body: SafeArea(
        child: ListView(
          padding: AppSpacing.screenWithFabPadding,
          children: [
            if (widget.header != null) ...[
              widget.header!,
              AppSpacing.vLg,
            ],
            AssetraSectionHeader(
              title: 'Volunteer Directory',
              subtitle:
                  '${volunteers.where((v) => v.isAvailableNow).length} active helpers ready',
              trailing: FilledButton.icon(
                onPressed: _openRegisterVolunteerDialog,
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 44),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                ),
                icon: const Icon(
                  Icons.person_add_rounded,
                  size: 18,
                  color: AssetraPalette.goldBright,
                ),
                label: const Text('Enroll'),
              ),
            ),
            AppSpacing.vMd,
            _VolunteerSummaryStrip(
              totalCount: volunteers.length,
              availableCount: volunteers.where((v) => v.isAvailableNow).length,
              skillCount: allSkills.length,
            ),
            AppSpacing.vMd,
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: _searchController,
              builder: (context, value, _) {
                return TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Search by skill, name, or ward...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: value.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Clear volunteer search',
                            onPressed: () =>
                                setState(() => _searchController.clear()),
                            icon: const Icon(Icons.close_rounded),
                          ),
                  ),
                );
              },
            ),
            const SizedBox(height: 10),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: [
                FilterChip(
                  label: const Text('Available Now Only'),
                  selected: _onlyAvailable,
                  onSelected: (v) => setState(() => _onlyAvailable = v),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (hasFilters)
                      TextButton(
                        onPressed: _clearFilters,
                        child: const Text('Reset'),
                      ),
                    TextButton.icon(
                      onPressed: () => context.go('/activities'),
                      icon: const Icon(Icons.event_rounded, size: 18),
                      label: const Text('View Drives'),
                    ),
                  ],
                ),
              ],
            ),
            if (allSkills.isNotEmpty) ...[
              AppSpacing.vSm,
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: const Text('All Skills'),
                        selected: _skillFilter == null,
                        showCheckmark: false,
                        onSelected: (_) => setState(() => _skillFilter = null),
                      ),
                    ),
                    ...allSkills.map((skill) {
                      final selected = _skillFilter == skill;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(skill),
                          selected: selected,
                          showCheckmark: false,
                          onSelected: (_) => setState(
                            () => _skillFilter = selected ? null : skill,
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 12),
            if (filtered.isEmpty)
              EmptyStateCard(
                icon: hasFilters
                    ? Icons.filter_alt_off_rounded
                    : Icons.volunteer_activism_outlined,
                title: hasFilters
                    ? 'No matching volunteers'
                    : 'No volunteers enrolled yet',
                message: hasFilters
                    ? 'Clear your search query, skill tag, or availability filter to view enrolled helpers.'
                    : 'Add your skills and schedule to coordinate neighborhood maintenance and community activities.',
                actionLabel:
                    hasFilters ? 'Reset Filters' : 'Register as Volunteer',
                onAction:
                    hasFilters ? _clearFilters : _openRegisterVolunteerDialog,
              )
            else
              for (var i = 0; i < filtered.length; i++) ...[
                AnimatedEntrance(
                  delay: Duration(milliseconds: 40 * i.clamp(0, 6)),
                  offsetY: 0,
                  child: VolunteerCard(
                    profile: filtered[i],
                    canManage: user != null &&
                        (user.isAdmin || filtered[i].userId == user.id),
                    onJoinActivity: () => context.go('/activities'),
                    onToggleAvailability: () async {
                      final updated = filtered[i].copyWith(
                        isAvailableNow: !filtered[i].isAvailableNow,
                      );
                      await ref
                          .read(volunteerControllerProvider.notifier)
                          .upsertVolunteer(updated);
                    },
                    onRemove: () => _confirmRemoveVolunteer(filtered[i]),
                  ),
                ),
                AppSpacing.vMd,
              ],
          ],
        ),
      ),
    );
  }
}

class _VolunteerSummaryStrip extends StatelessWidget {
  const _VolunteerSummaryStrip({
    required this.totalCount,
    required this.availableCount,
    required this.skillCount,
  });

  final int totalCount;
  final int availableCount;
  final int skillCount;

  @override
  Widget build(BuildContext context) {
    final brand = context.assetraColors;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: brand.cardSurface,
        borderRadius: AppRadius.lgBorder,
        border: Border.all(color: brand.cardBorder),
        boxShadow: AssetraShadows.softCard(isDark: brand.isDark),
      ),
      child: Row(
        children: [
          Expanded(
            child: _VolStatBox(
              label: 'Enrolled',
              value: '$totalCount',
              color: AssetraPalette.forestPrimary,
            ),
          ),
          AppSpacing.hSm,
          Expanded(
            child: _VolStatBox(
              label: 'Available',
              value: '$availableCount',
              color: AssetraPalette.gold,
            ),
          ),
          AppSpacing.hSm,
          Expanded(
            child: _VolStatBox(
              label: 'Skill Areas',
              value: '$skillCount',
              color: AssetraPalette.sage,
            ),
          ),
        ],
      ),
    );
  }
}

class _VolStatBox extends StatelessWidget {
  const _VolStatBox({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final brand = context.assetraColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: brand.isDark ? 0.18 : 0.08),
        borderRadius: AppRadius.smBorder,
      ),
      child: Column(
        children: [
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: brand.isDark ? AssetraPalette.ivory : color,
                ),
          ),
          const SizedBox(height: 1),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: brand.mutedText,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }
}
