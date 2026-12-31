import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../../widgets/animated_entrance.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../domain/entities/community_need.dart';
import '../providers/need_provider.dart';
import '../widgets/need_request_card.dart';

enum _NeedSortOrder {
  newest,
  priorityFirst;

  String get label => switch (this) {
        _NeedSortOrder.newest => 'Newest First',
        _NeedSortOrder.priorityFirst => 'Highest Priority',
      };
}

/// Community Needs module with request submission, visual priority levels,
/// 3-stage status tracking, filtering/sorting, and attractive request cards.
class NeedsScreen extends ConsumerStatefulWidget {
  const NeedsScreen({super.key, this.header});

  final Widget? header;

  @override
  ConsumerState<NeedsScreen> createState() => _NeedsScreenState();
}

class _NeedsScreenState extends ConsumerState<NeedsScreen> {
  final _searchController = TextEditingController();
  NeedStatus? _statusFilter;
  NeedPriority? _priorityFilter;
  _NeedSortOrder _sortOrder = _NeedSortOrder.newest;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearFilters() {
    setState(() {
      _searchController.clear();
      _statusFilter = null;
      _priorityFilter = null;
      _sortOrder = _NeedSortOrder.newest;
    });
  }

  List<CommunityNeed> _applyFilters(List<CommunityNeed> source) {
    final tokens = _searchController.text
        .trim()
        .toLowerCase()
        .split(RegExp(r'\s+'))
        .where((t) => t.isNotEmpty)
        .toList();

    final list = source.where((need) {
      if (_statusFilter != null && need.status != _statusFilter) return false;
      if (_priorityFilter != null && need.priority != _priorityFilter) {
        return false;
      }
      if (tokens.isNotEmpty) {
        final index = [
          need.title,
          need.category,
          need.description,
          need.locationName,
          need.priority.label,
          need.status.label,
          need.requesterName,
        ].join(' ').toLowerCase();
        for (final token in tokens) {
          if (!index.contains(token)) return false;
        }
      }
      return true;
    }).toList();

    list.sort((a, b) {
      if (_sortOrder == _NeedSortOrder.priorityFirst) {
        final pCmp = a.priority.rank.compareTo(b.priority.rank);
        if (pCmp != 0) return pCmp;
      }
      return b.createdAt.compareTo(a.createdAt);
    });
    return list;
  }

  void _openCreateNeedSheet() {
    final formKey = GlobalKey<FormState>();
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final locCtrl = TextEditingController();
    String category = 'Water & Drainage';
    NeedPriority priority = NeedPriority.medium;
    var submittedOnce = false;
    var isSaving = false;

    const categories = [
      'Water & Drainage',
      'Street Lighting',
      'Waste & Recycling',
      'Asset Repair',
      'Accessibility',
      'Safety & Emergency',
    ];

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
            final brand = context.assetraColors;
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
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(9),
                              decoration: BoxDecoration(
                                color: brand.goldContainer,
                                borderRadius: AppRadius.smBorder,
                              ),
                              child: const Icon(
                                Icons.support_agent_rounded,
                                color: AssetraPalette.gold,
                              ),
                            ),
                            AppSpacing.hMd,
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Submit Community Need',
                                    style: Theme.of(context).textTheme.titleLarge,
                                  ),
                                  Text(
                                    'Report local repairs or shared support requests',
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
                        TextFormField(
                          controller: titleCtrl,
                          textInputAction: TextInputAction.next,
                          textCapitalization: TextCapitalization.sentences,
                          decoration: const InputDecoration(
                            labelText: 'Request Title',
                            hintText: 'e.g., Repair leaking tank valve',
                            prefixIcon: Icon(Icons.report_problem_outlined),
                          ),
                          validator: (v) => (v == null || v.trim().length < 3)
                              ? 'Enter a request title (3+ characters)'
                              : null,
                        ),
                        AppSpacing.vMd,
                        Text(
                          'Category',
                          style: Theme.of(context)
                              .textTheme
                              .labelLarge
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        AppSpacing.vXs,
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final itemWidth =
                                (constraints.maxWidth - AppSpacing.sm) / 2;
                            return Wrap(
                              spacing: AppSpacing.sm,
                              runSpacing: AppSpacing.sm,
                              children: categories.map((cat) {
                                final selected = category == cat;
                                final accent = needCategoryColor(cat);
                                return SizedBox(
                                  width: itemWidth,
                                  child: _SheetOptionTile(
                                    icon: needCategoryIcon(cat),
                                    label: cat,
                                    accent: accent,
                                    selected: selected,
                                    onTap: () =>
                                        setModalState(() => category = cat),
                                  ),
                                );
                              }).toList(),
                            );
                          },
                        ),
                        AppSpacing.vMd,
                        TextFormField(
                          controller: locCtrl,
                          textInputAction: TextInputAction.next,
                          textCapitalization: TextCapitalization.words,
                          decoration: const InputDecoration(
                            labelText: 'Location / Landmark',
                            hintText: 'e.g., West Gate Park',
                            prefixIcon: Icon(Icons.location_on_outlined),
                          ),
                          validator: (v) => (v == null || v.trim().length < 2)
                              ? 'Specify a location or landmark'
                              : null,
                        ),
                        AppSpacing.vMd,
                        TextFormField(
                          controller: descCtrl,
                          maxLines: 3,
                          maxLength: 300,
                          decoration: const InputDecoration(
                            labelText: 'Details & Impact',
                            hintText: 'Explain the issue and who it affects',
                            prefixIcon: Icon(Icons.notes_rounded),
                            alignLabelWithHint: true,
                          ),
                          validator: (v) => (v == null || v.trim().length < 8)
                              ? 'Describe the issue and impact (8+ characters)'
                              : null,
                        ),
                        AppSpacing.vMd,
                        Text(
                          'Priority Level',
                          style: Theme.of(context)
                              .textTheme
                              .labelLarge
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        AppSpacing.vXs,
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final itemWidth =
                                (constraints.maxWidth - AppSpacing.sm) / 2;
                            return Wrap(
                              spacing: AppSpacing.sm,
                              runSpacing: AppSpacing.sm,
                              children: NeedPriority.values.map((p) {
                                final selected = priority == p;
                                return SizedBox(
                                  width: itemWidth,
                                  child: _SheetOptionTile(
                                    icon: needPriorityIcon(p),
                                    label: p.label,
                                    accent: needPriorityColor(p),
                                    selected: selected,
                                    onTap: () =>
                                        setModalState(() => priority = p),
                                  ),
                                );
                              }).toList(),
                            );
                          },
                        ),
                        AppSpacing.vXs,
                        Text(
                          priority.guidance,
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(color: brand.mutedText),
                        ),
                        AppSpacing.vLg,
                        FilledButton.icon(
                          onPressed: isSaving
                              ? null
                              : () async {
                                  setModalState(() => submittedOnce = true);
                                  if (!formKey.currentState!.validate()) return;
                                  setModalState(() => isSaving = true);
                                  final user =
                                      ref.read(authControllerProvider).user;
                                  final need = CommunityNeed(
                                    id: 'need_${DateTime.now().microsecondsSinceEpoch}',
                                    title: titleCtrl.text.trim(),
                                    category: category,
                                    description: descCtrl.text.trim(),
                                    locationName: locCtrl.text.trim(),
                                    priority: priority,
                                    status: NeedStatus.open,
                                    requesterId: user?.id ?? 'resident',
                                    requesterName:
                                        user?.name ?? 'Community Resident',
                                    createdAt: DateTime.now(),
                                  );
                                  await ref
                                      .read(needControllerProvider.notifier)
                                      .submitNeed(need);
                                  if (sheetContext.mounted) {
                                    Navigator.of(sheetContext).pop();
                                  }
                                  if (mounted) {
                                    ScaffoldMessenger.of(this.context)
                                      ..hideCurrentSnackBar()
                                      ..showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            'Submitted "${need.title}" (${need.priority.label})',
                                          ),
                                        ),
                                      );
                                  }
                                },
                          icon: const Icon(
                            Icons.send_rounded,
                            color: AssetraPalette.goldBright,
                          ),
                          label: Text(isSaving ? 'Submitting...' : 'Submit Request'),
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

  Future<void> _confirmDeleteNeed(CommunityNeed need) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: AppRadius.xlBorder),
          title: const Text('Remove Request?'),
          content: Text('Delete "${need.title}" from Community Needs?'),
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
      await ref.read(needControllerProvider.notifier).deleteNeed(need.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Removed "${need.title}"')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final needs = ref.watch(needControllerProvider);
    final user = ref.watch(authControllerProvider).user;
    final filtered = _applyFilters(needs);
    final openCount = needs.where((n) => n.status == NeedStatus.open).length;
    final inProgressCount =
        needs.where((n) => n.status == NeedStatus.inProgress).length;
    final resolvedCount =
        needs.where((n) => n.status == NeedStatus.resolved).length;
    final urgentOpenCount = needs
        .where(
          (n) =>
              n.status != NeedStatus.resolved &&
              n.priority == NeedPriority.urgent,
        )
        .length;

    final hasFilters = _searchController.text.trim().isNotEmpty ||
        _statusFilter != null ||
        _priorityFilter != null ||
        _sortOrder != _NeedSortOrder.newest;

    final canTrackAll = user != null && user.isVolunteerOrAdmin;

    return Scaffold(
      appBar: widget.header == null
          ? AppBar(title: const Text('Community Needs'))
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
              title: 'Community Needs',
              subtitle:
                  '${openCount + inProgressCount} active · $resolvedCount resolved',
              trailing: FilledButton.icon(
                onPressed: _openCreateNeedSheet,
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 44),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                ),
                icon: const Icon(
                  Icons.add_rounded,
                  size: 18,
                  color: AssetraPalette.goldBright,
                ),
                label: const Text('New Need'),
              ),
            ),
            AppSpacing.vMd,

            // Live status summary counters strip.
            _NeedsSummaryStrip(
              openCount: openCount,
              inProgressCount: inProgressCount,
              resolvedCount: resolvedCount,
              urgentOpenCount: urgentOpenCount,
            ),
            AppSpacing.vMd,

            // Search bar.
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: _searchController,
              builder: (context, value, _) {
                return TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Search requests, location, category...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: value.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Clear request search',
                            onPressed: () =>
                                setState(() => _searchController.clear()),
                            icon: const Icon(Icons.close_rounded),
                          ),
                  ),
                );
              },
            ),
            AppSpacing.vMd,

            // Status filter chips.
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text('All (${needs.length})'),
                      selected: _statusFilter == null,
                      showCheckmark: false,
                      onSelected: (_) => setState(() => _statusFilter = null),
                    ),
                  ),
                  ...NeedStatus.values.map((status) {
                    final count = needs.where((n) => n.status == status).length;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        avatar: Icon(
                          needStatusIcon(status),
                          size: 16,
                          color: _statusFilter == status
                              ? AssetraPalette.surfaceWhite
                              : needStatusColor(status),
                        ),
                        label: Text('${status.label} ($count)'),
                        selected: _statusFilter == status,
                        showCheckmark: false,
                        onSelected: (_) => setState(() => _statusFilter = status),
                      ),
                    );
                  }),
                ],
              ),
            ),
            AppSpacing.vSm,

            // Priority filter & sort order bar.
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  ChoiceChip(
                    avatar: Icon(
                      _sortOrder == _NeedSortOrder.priorityFirst
                          ? Icons.priority_high_rounded
                          : Icons.sort_rounded,
                      size: 16,
                      color: _sortOrder == _NeedSortOrder.priorityFirst
                          ? AssetraPalette.surfaceWhite
                          : context.assetraColors.accentGreen,
                    ),
                    label: Text(_sortOrder.label),
                    selected: _sortOrder == _NeedSortOrder.priorityFirst,
                    showCheckmark: false,
                    onSelected: (_) => setState(() {
                      _sortOrder = _sortOrder == _NeedSortOrder.newest
                          ? _NeedSortOrder.priorityFirst
                          : _NeedSortOrder.newest;
                    }),
                  ),
                  AppSpacing.hSm,
                  ...NeedPriority.values.reversed.map((priority) {
                    final selected = _priorityFilter == priority;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        avatar: Icon(
                          needPriorityIcon(priority),
                          size: 15,
                          color: selected
                              ? AssetraPalette.surfaceWhite
                              : needPriorityColor(priority),
                        ),
                        label: Text(priority.label),
                        selected: selected,
                        showCheckmark: false,
                        onSelected: (_) => setState(() {
                          _priorityFilter = selected ? null : priority;
                        }),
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
                    : Icons.support_agent_rounded,
                title: hasFilters
                    ? 'No matching requests'
                    : 'No community requests yet',
                message: hasFilters
                    ? 'Try clearing your search or switching status/priority filters.'
                    : 'Submit maintenance alerts, missing resources, or accessibility needs for volunteers and admins to review.',
                actionLabel: hasFilters ? 'Clear Filters' : 'Submit Request',
                onAction: hasFilters ? _clearFilters : _openCreateNeedSheet,
              )
            else
              for (var i = 0; i < filtered.length; i++) ...[
                AnimatedEntrance(
                  delay: Duration(milliseconds: 40 * i.clamp(0, 6)),
                  offsetY: 0,
                  child: NeedRequestCard(
                    need: filtered[i],
                    canManageStatus:
                        canTrackAll || filtered[i].requesterId == user?.id,
                    canDelete: user != null &&
                        (user.isAdmin || filtered[i].requesterId == user.id),
                    onStatusSelected: (next) async {
                      await ref
                          .read(needControllerProvider.notifier)
                          .updateStatus(filtered[i].id, next);
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          SnackBar(
                            content: Text(
                              'Marked "${filtered[i].title}" as ${next.label}',
                            ),
                          ),
                        );
                    },
                    onPrioritySelected: (nextPriority) async {
                      await ref
                          .read(needControllerProvider.notifier)
                          .updatePriority(filtered[i].id, nextPriority);
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          SnackBar(
                            content: Text(
                              'Updated priority to ${nextPriority.label}',
                            ),
                          ),
                        );
                    },
                    onDelete: () => _confirmDeleteNeed(filtered[i]),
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

class _NeedsSummaryStrip extends StatelessWidget {
  const _NeedsSummaryStrip({
    required this.openCount,
    required this.inProgressCount,
    required this.resolvedCount,
    required this.urgentOpenCount,
  });

  final int openCount;
  final int inProgressCount;
  final int resolvedCount;
  final int urgentOpenCount;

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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: _CounterPill(
                  label: 'Open',
                  count: openCount,
                  color: AssetraPalette.warningAmber,
                ),
              ),
              AppSpacing.hSm,
              Expanded(
                child: _CounterPill(
                  label: 'In Progress',
                  count: inProgressCount,
                  color: AssetraPalette.infoTeal,
                ),
              ),
              AppSpacing.hSm,
              Expanded(
                child: _CounterPill(
                  label: 'Resolved',
                  count: resolvedCount,
                  color: AssetraPalette.forestPrimary,
                ),
              ),
            ],
          ),
          if (urgentOpenCount > 0) ...[
            AppSpacing.vSm,
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AssetraPalette.dangerCrimson
                    .withValues(alpha: brand.isDark ? 0.22 : 0.09),
                borderRadius: AppRadius.smBorder,
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.emergency_rounded,
                    size: 15,
                    color: AssetraPalette.dangerCrimson,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '$urgentOpenCount urgent active request${urgentOpenCount == 1 ? '' : 's'} needing priority attention',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AssetraPalette.dangerCrimson,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _CounterPill extends StatelessWidget {
  const _CounterPill({
    required this.label,
    required this.count,
    required this.color,
  });

  final String label;
  final int count;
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
            '$count',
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
            style: Theme.of(context)
                .textTheme
                .labelSmall
                ?.copyWith(color: brand.mutedText, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _SheetOptionTile extends StatelessWidget {
  const _SheetOptionTile({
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
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
          decoration: BoxDecoration(
            borderRadius: AppRadius.smBorder,
            border: Border.all(
              color: selected ? accent : brand.cardBorder,
              width: selected ? 1.5 : 1.0,
            ),
          ),
          child: Row(
            children: [
              Icon(icon, size: 16, color: selected ? accent : brand.mutedText),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
              ),
              if (selected)
                Icon(Icons.check_circle_rounded, size: 14, color: accent),
            ],
          ),
        ),
      ),
    );
  }
}
