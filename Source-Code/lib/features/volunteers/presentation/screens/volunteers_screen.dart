import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../../widgets/animated_entrance.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../domain/entities/volunteer_profile.dart';
import '../providers/volunteer_provider.dart';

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

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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
    String availability = user?.availability ?? 'Weekends';
    bool availableNow = true;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return SafeArea(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  20,
                  4,
                  20,
                  MediaQuery.of(context).viewInsets.bottom + 24,
                ),
                child: Form(
                  key: formKey,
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
                          initialValue: ['Weekdays', 'Weekends', 'Evenings', 'Flexible']
                                  .contains(availability)
                              ? availability
                              : 'Weekends',
                          decoration: const InputDecoration(
                            labelText: 'Preferred Schedule',
                            prefixIcon: Icon(Icons.schedule_rounded),
                          ),
                          items: const [
                            DropdownMenuItem(value: 'Weekdays', child: Text('Weekdays')),
                            DropdownMenuItem(value: 'Weekends', child: Text('Weekends')),
                            DropdownMenuItem(value: 'Evenings', child: Text('Evenings')),
                            DropdownMenuItem(value: 'Flexible', child: Text('Flexible')),
                          ],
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
                          onPressed: () async {
                            if (!formKey.currentState!.validate()) return;
                            final profile = VolunteerProfile(
                              id: 'vol_${user?.id ?? DateTime.now().microsecondsSinceEpoch}',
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
                              activitiesCompleted: 0,
                            );
                            await ref
                                .read(volunteerControllerProvider.notifier)
                                .upsertVolunteer(profile);
                            if (sheetContext.mounted) Navigator.of(sheetContext).pop();
                          },
                          icon: const Icon(
                            Icons.volunteer_activism_rounded,
                            color: AssetraPalette.goldBright,
                          ),
                          label: const Text('Save Volunteer Profile'),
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
    final volunteers = ref.watch(volunteerControllerProvider);
    final query = _searchController.text.trim().toLowerCase();
    final filtered = volunteers.where((v) {
      if (_onlyAvailable && !v.isAvailableNow) return false;
      if (query.isEmpty) return true;
      return v.name.toLowerCase().contains(query) ||
          v.neighborhood.toLowerCase().contains(query) ||
          v.skills.any((s) => s.toLowerCase().contains(query));
    }).toList();

    return Scaffold(
      appBar: widget.header == null ? AppBar(title: const Text('Volunteers')) : null,
      body: SafeArea(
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
                        'Volunteer Directory',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      Text(
                        '${volunteers.where((v) => v.isAvailableNow).length} active helpers ready',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                FilledButton.icon(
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
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                hintText: 'Search by skill, name, or ward...',
                prefixIcon: Icon(Icons.search_rounded),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                FilterChip(
                  label: const Text('Available Now Only'),
                  selected: _onlyAvailable,
                  onSelected: (v) => setState(() => _onlyAvailable = v),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: () => context.push('/activities'),
                  icon: const Icon(Icons.event_rounded, size: 18),
                  label: const Text('View Drives'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (filtered.isEmpty)
              EmptyStateCard(
                icon: Icons.volunteer_activism_outlined,
                title: 'No volunteers enrolled yet',
                message:
                    'Add your skills and schedule to coordinate neighborhood maintenance and community activities.',
                actionLabel: 'Register as Volunteer',
                onAction: _openRegisterVolunteerDialog,
              )
            else
              for (var i = 0; i < filtered.length; i++) ...[
                AnimatedEntrance(
                  delay: Duration(milliseconds: 40 * i.clamp(0, 6)),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 22,
                                backgroundColor: AssetraPalette.forestPrimary,
                                child: Text(
                                  filtered[i].name.isEmpty
                                      ? 'V'
                                      : filtered[i].name[0].toUpperCase(),
                                  style: const TextStyle(
                                    color: AssetraPalette.goldBright,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      filtered[i].name,
                                      style: Theme.of(context).textTheme.titleMedium,
                                    ),
                                    Text(
                                      '${filtered[i].neighborhood} · ${filtered[i].availability}',
                                      style: Theme.of(context).textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              StatusBadge(
                                label: filtered[i].isAvailableNow
                                    ? 'Available'
                                    : 'Busy',
                                color: filtered[i].isAvailableNow
                                    ? AssetraPalette.forestPrimary
                                    : AssetraPalette.sage,
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: filtered[i].skills
                                .map(
                                  (skill) => StatusBadge(
                                    label: skill,
                                    color: AssetraPalette.gold,
                                  ),
                                )
                                .toList(),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              const Icon(
                                Icons.contact_phone_outlined,
                                size: 16,
                                color: AssetraPalette.sage,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  filtered[i].contactInfo,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ),
                              TextButton(
                                onPressed: () => context.push('/activities'),
                                child: const Text('Join Activity'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
          ],
        ),
      ),
    );
  }
}
