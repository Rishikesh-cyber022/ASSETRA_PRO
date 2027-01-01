import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../../widgets/animated_entrance.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../domain/entities/community_activity.dart';
import '../providers/activity_provider.dart';

/// Community Activity Tracker to create, display, and join neighborhood drives
/// and volunteer events.
class ActivitiesScreen extends ConsumerStatefulWidget {
  const ActivitiesScreen({super.key, this.header});

  final Widget? header;

  @override
  ConsumerState<ActivitiesScreen> createState() => _ActivitiesScreenState();
}

enum _ActivityStatusFilter {
  all,
  upcoming,
  completed;

  String get label => switch (this) {
        _ActivityStatusFilter.all => 'All',
        _ActivityStatusFilter.upcoming => 'Upcoming',
        _ActivityStatusFilter.completed => 'Completed',
      };
}

class _ActivitiesScreenState extends ConsumerState<ActivitiesScreen> {
  final _searchController = TextEditingController();
  _ActivityStatusFilter _statusFilter = _ActivityStatusFilter.all;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearFilters() {
    setState(() {
      _searchController.clear();
      _statusFilter = _ActivityStatusFilter.all;
    });
  }

  void _openCreateActivitySheet() {
    final formKey = GlobalKey<FormState>();
    final titleCtrl = TextEditingController();
    final locCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    String category = 'Maintenance Drive';
    DateTime scheduled = DateTime.now().add(const Duration(days: 2));

    const categories = [
      'Maintenance Drive',
      'Water Audit',
      'Tree Planting',
      'Community Workshop',
      'Clean-Up Event',
    ];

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
                          'Create Community Activity',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: titleCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Activity Title',
                            hintText: 'e.g., Community Rain Tank Cleaning',
                            prefixIcon: Icon(Icons.event_note_rounded),
                          ),
                          validator: (v) =>
                              (v == null || v.trim().length < 3) ? 'Enter title' : null,
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          initialValue: category,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Event Category',
                            prefixIcon: Icon(Icons.category_outlined),
                          ),
                          items: categories
                              .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setModalState(() => category = v);
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: locCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Venue / Asset Site',
                            prefixIcon: Icon(Icons.location_on_outlined),
                          ),
                          validator: (v) =>
                              (v == null || v.trim().isEmpty) ? 'Enter location' : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: descCtrl,
                          maxLines: 3,
                          decoration: const InputDecoration(
                            labelText: 'Agenda & Tools Needed',
                            prefixIcon: Icon(Icons.notes_rounded),
                          ),
                          validator: (v) => (v == null || v.trim().length < 5)
                              ? 'Describe the activity'
                              : null,
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: scheduled,
                              firstDate: DateTime.now(),
                              lastDate: DateTime.now().add(const Duration(days: 365)),
                            );
                            if (picked != null) {
                              setModalState(() => scheduled = picked);
                            }
                          },
                          icon: const Icon(Icons.calendar_today_rounded),
                          label: Text('Date: ${DateFormat.yMMMd().format(scheduled)}'),
                        ),
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          onPressed: () async {
                            if (!formKey.currentState!.validate()) return;
                            final user = ref.read(authControllerProvider).user;
                            final activity = CommunityActivity(
                              id: 'act_${DateTime.now().microsecondsSinceEpoch}',
                              title: titleCtrl.text.trim(),
                              category: category,
                              description: descCtrl.text.trim(),
                              locationName: locCtrl.text.trim(),
                              scheduledAt: scheduled,
                              organizerId: user?.id ?? 'resident',
                              organizerName: user?.name ?? 'Community Organizer',
                              participantIds: user != null ? [user.id] : const [],
                              participantNames: user != null ? [user.name] : const [],
                            );
                            await ref
                                .read(activityControllerProvider.notifier)
                                .createActivity(activity);
                            if (sheetContext.mounted) Navigator.of(sheetContext).pop();
                          },
                          icon: const Icon(
                            Icons.event_available_rounded,
                            color: AssetraPalette.goldBright,
                          ),
                          label: const Text('Publish Activity'),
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
    final activities = ref.watch(activityControllerProvider);
    final user = ref.watch(authControllerProvider).user;
    final tokens = _searchController.text
        .trim()
        .toLowerCase()
        .split(RegExp(r'\s+'))
        .where((t) => t.isNotEmpty)
        .toList();

    final filtered = activities.where((act) {
      if (_statusFilter == _ActivityStatusFilter.upcoming && act.isCompleted) {
        return false;
      }
      if (_statusFilter == _ActivityStatusFilter.completed && !act.isCompleted) {
        return false;
      }
      if (tokens.isNotEmpty) {
        final index = [
          act.title,
          act.category,
          act.locationName,
          act.organizerName,
          act.description,
        ].join(' ').toLowerCase();
        for (final token in tokens) {
          if (!index.contains(token)) return false;
        }
      }
      return true;
    }).toList();

    final hasFilters = _searchController.text.trim().isNotEmpty ||
        _statusFilter != _ActivityStatusFilter.all;

    return Scaffold(
      appBar: widget.header == null
          ? AppBar(title: const Text('Community Activities'))
          : null,
      body: SafeArea(
        child: ListView(
          padding: AppSpacing.screenWithFabPadding,
          children: [
            if (widget.header != null) ...[
              widget.header!,
              AppSpacing.vLg,
            ],
            AssetraSectionHeader(
              title: 'Community Activity Tracker',
              subtitle:
                  '${filtered.length} of ${activities.length} logged events & drives',
              trailing: FilledButton.icon(
                onPressed: _openCreateActivitySheet,
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 44),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                ),
                icon: const Icon(
                  Icons.add_rounded,
                  size: 18,
                  color: AssetraPalette.goldBright,
                ),
                label: const Text('New Event'),
              ),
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
                    hintText: 'Search drives, venues, categories...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: value.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Clear activity search',
                            onPressed: () =>
                                setState(() => _searchController.clear()),
                            icon: const Icon(Icons.close_rounded),
                          ),
                  ),
                );
              },
            ),
            AppSpacing.vMd,
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  ..._ActivityStatusFilter.values.map((filter) {
                    final count = switch (filter) {
                      _ActivityStatusFilter.all => activities.length,
                      _ActivityStatusFilter.upcoming =>
                        activities.where((a) => !a.isCompleted).length,
                      _ActivityStatusFilter.completed =>
                        activities.where((a) => a.isCompleted).length,
                    };
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text('${filter.label} ($count)'),
                        selected: _statusFilter == filter,
                        showCheckmark: false,
                        onSelected: (_) => setState(() => _statusFilter = filter),
                      ),
                    );
                  }),
                  if (hasFilters)
                    ActionChip(
                      avatar: const Icon(
                        Icons.filter_alt_off_rounded,
                        size: 15,
                        color: AssetraPalette.gold,
                      ),
                      label: const Text('Clear'),
                      onPressed: _clearFilters,
                    ),
                ],
              ),
            ),
            AppSpacing.vLg,
            if (filtered.isEmpty)
              EmptyStateCard(
                icon: hasFilters
                    ? Icons.filter_alt_off_rounded
                    : Icons.event_available_outlined,
                title: hasFilters
                    ? 'No matching activities'
                    : 'No community activities scheduled',
                message: hasFilters
                    ? 'Try clearing your search or switching between Upcoming and Completed drives.'
                    : 'Schedule an asset inspection drive, rainwater workshop, or neighborhood clean-up and track volunteer participation.',
                actionLabel: hasFilters ? 'Clear Filters' : 'Create Activity',
                onAction: hasFilters ? _clearFilters : _openCreateActivitySheet,
              )
            else
              for (var i = 0; i < filtered.length; i++) ...[
                AnimatedEntrance(
                  delay: Duration(milliseconds: 40 * i.clamp(0, 6)),
                  child: _ActivityCard(
                    activity: filtered[i],
                    currentUserId: user?.id ?? 'guest',
                    currentUserName: user?.name ?? 'Guest',
                    canComplete: user != null &&
                        (user.isAdmin || filtered[i].organizerId == user.id),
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

class _ActivityCard extends ConsumerWidget {
  const _ActivityCard({
    required this.activity,
    required this.currentUserId,
    required this.currentUserName,
    required this.canComplete,
  });

  final CommunityActivity activity;
  final String currentUserId;
  final String currentUserName;
  final bool canComplete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isJoined = activity.participantIds.contains(currentUserId);
    final controller = ref.read(activityControllerProvider.notifier);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    activity.title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                const SizedBox(width: 8),
                StatusBadge(
                  label: activity.isCompleted ? 'Completed' : 'Upcoming',
                  color: activity.isCompleted
                      ? AssetraPalette.sage
                      : AssetraPalette.forestPrimary,
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              activity.description,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                StatusBadge(
                  label: activity.category,
                  color: AssetraPalette.gold,
                ),
                StatusBadge(
                  label: DateFormat.yMMMd().format(activity.scheduledAt),
                  color: AssetraPalette.forestMid,
                  icon: Icons.calendar_today_rounded,
                ),
                StatusBadge(
                  label: '${activity.participantIds.length} participants',
                  color: AssetraPalette.sage,
                  icon: Icons.groups_rounded,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => controller.toggleParticipation(
                      activityId: activity.id,
                      userId: currentUserId,
                      userName: currentUserName,
                    ),
                    icon: Icon(
                      isJoined
                          ? Icons.check_circle_rounded
                          : Icons.how_to_reg_rounded,
                      color: isJoined
                          ? AssetraPalette.forestPrimary
                          : AssetraPalette.gold,
                    ),
                    label: Text(isJoined ? 'Participating' : 'Participate'),
                  ),
                ),
                if (canComplete) ...[
                  const SizedBox(width: 10),
                  IconButton.filledTonal(
                    tooltip: activity.isCompleted ? 'Reopen event' : 'Mark completed',
                    onPressed: () => controller.toggleCompleted(activity.id),
                    icon: Icon(
                      activity.isCompleted
                          ? Icons.replay_rounded
                          : Icons.task_alt_rounded,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
