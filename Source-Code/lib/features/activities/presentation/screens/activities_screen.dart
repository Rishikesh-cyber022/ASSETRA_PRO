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
import '../widgets/activity_card.dart';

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

  Future<void> _confirmDeleteActivity(CommunityActivity activity) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: AppRadius.xlBorder),
          title: const Text('Remove Event?'),
          content: Text(
            'Delete "${activity.title}" from the Community Activity Tracker?',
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
    if (confirmed == true && mounted) {
      await ref
          .read(activityControllerProvider.notifier)
          .deleteActivity(activity.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Removed "${activity.title}"')),
        );
      }
    }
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
            _ActivitySummaryStrip(
              upcomingCount: activities.where((a) => !a.isCompleted).length,
              completedCount: activities.where((a) => a.isCompleted).length,
              joinedCount: activities
                  .where((a) => a.participantIds.contains(user?.id ?? 'guest'))
                  .length,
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
                  offsetY: 0,
                  child: ActivityCard(
                    activity: filtered[i],
                    isJoined:
                        filtered[i].participantIds.contains(user?.id ?? 'guest'),
                    canManage: user != null &&
                        (user.isAdmin || filtered[i].organizerId == user.id),
                    onToggleJoin: () => ref
                        .read(activityControllerProvider.notifier)
                        .toggleParticipation(
                          activityId: filtered[i].id,
                          userId: user?.id ?? 'guest',
                          userName: user?.name ?? 'Guest',
                        ),
                    onToggleComplete: () => ref
                        .read(activityControllerProvider.notifier)
                        .toggleCompleted(filtered[i].id),
                    onDelete: () => _confirmDeleteActivity(filtered[i]),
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

class _ActivitySummaryStrip extends StatelessWidget {
  const _ActivitySummaryStrip({
    required this.upcomingCount,
    required this.completedCount,
    required this.joinedCount,
  });

  final int upcomingCount;
  final int completedCount;
  final int joinedCount;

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
            child: _ActivityStatPill(
              label: 'Upcoming',
              value: '$upcomingCount',
              color: AssetraPalette.forestPrimary,
            ),
          ),
          AppSpacing.hSm,
          Expanded(
            child: _ActivityStatPill(
              label: 'Completed',
              value: '$completedCount',
              color: AssetraPalette.sage,
            ),
          ),
          AppSpacing.hSm,
          Expanded(
            child: _ActivityStatPill(
              label: 'My Joined',
              value: '$joinedCount',
              color: AssetraPalette.gold,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActivityStatPill extends StatelessWidget {
  const _ActivityStatPill({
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
