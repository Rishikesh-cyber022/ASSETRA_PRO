import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../../widgets/animated_entrance.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../domain/entities/community_need.dart';
import '../providers/need_provider.dart';

/// Community Needs module allowing residents to submit prioritized requests
/// and volunteers/admins to track and update resolution status.
class NeedsScreen extends ConsumerStatefulWidget {
  const NeedsScreen({super.key, this.header});

  final Widget? header;

  @override
  ConsumerState<NeedsScreen> createState() => _NeedsScreenState();
}

class _NeedsScreenState extends ConsumerState<NeedsScreen> {
  NeedStatus? _statusFilter;

  Color _priorityColor(NeedPriority priority) {
    return switch (priority) {
      NeedPriority.low => AssetraPalette.sage,
      NeedPriority.medium => AssetraPalette.infoTeal,
      NeedPriority.high => AssetraPalette.warningAmber,
      NeedPriority.urgent => AssetraPalette.dangerCrimson,
    };
  }

  Color _statusColor(NeedStatus status) {
    return switch (status) {
      NeedStatus.open => AssetraPalette.warningAmber,
      NeedStatus.inProgress => AssetraPalette.infoTeal,
      NeedStatus.resolved => AssetraPalette.forestPrimary,
    };
  }

  void _openCreateNeedSheet() {
    final formKey = GlobalKey<FormState>();
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final locCtrl = TextEditingController();
    String category = 'Water & Drainage';
    NeedPriority priority = NeedPriority.medium;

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
                          'Submit Community Need',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: titleCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Request Title',
                            hintText: 'e.g., Repair leaking tank valve',
                            prefixIcon: Icon(Icons.report_problem_outlined),
                          ),
                          validator: (v) => (v == null || v.trim().length < 3)
                              ? 'Enter a request title'
                              : null,
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          initialValue: category,
                          decoration: const InputDecoration(
                            labelText: 'Category',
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
                            labelText: 'Location / Landmark',
                            prefixIcon: Icon(Icons.location_on_outlined),
                          ),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Specify a location'
                              : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: descCtrl,
                          maxLines: 3,
                          decoration: const InputDecoration(
                            labelText: 'Details & Impact',
                            prefixIcon: Icon(Icons.notes_rounded),
                          ),
                          validator: (v) => (v == null || v.trim().length < 5)
                              ? 'Describe the issue'
                              : null,
                        ),
                        const SizedBox(height: 14),
                        Text(
                          'Priority Level',
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: NeedPriority.values.map((p) {
                            return ChoiceChip(
                              label: Text(p.label),
                              selected: priority == p,
                              showCheckmark: false,
                              onSelected: (_) => setModalState(() => priority = p),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 18),
                        FilledButton.icon(
                          onPressed: () async {
                            if (!formKey.currentState!.validate()) return;
                            final user = ref.read(authControllerProvider).user;
                            final need = CommunityNeed(
                              id: 'need_${DateTime.now().microsecondsSinceEpoch}',
                              title: titleCtrl.text.trim(),
                              category: category,
                              description: descCtrl.text.trim(),
                              locationName: locCtrl.text.trim(),
                              priority: priority,
                              status: NeedStatus.open,
                              requesterId: user?.id ?? 'resident',
                              requesterName: user?.name ?? 'Community Resident',
                              createdAt: DateTime.now(),
                            );
                            await ref.read(needControllerProvider.notifier).submitNeed(need);
                            if (sheetContext.mounted) Navigator.of(sheetContext).pop();
                          },
                          icon: const Icon(
                            Icons.send_rounded,
                            color: AssetraPalette.goldBright,
                          ),
                          label: const Text('Submit Request'),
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
    final needs = ref.watch(needControllerProvider);
    final user = ref.watch(authControllerProvider).user;
    final filtered = _statusFilter == null
        ? needs
        : needs.where((n) => n.status == _statusFilter).toList();
    final canTrackStatus = user != null && (user.isVolunteerOrAdmin);

    return Scaffold(
      appBar: widget.header == null ? AppBar(title: const Text('Community Needs')) : null,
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
                        'Community Needs',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      Text(
                        '${needs.where((n) => n.status != NeedStatus.resolved).length} active requests',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                FilledButton.icon(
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
              ],
            ),
            const SizedBox(height: 12),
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
            const SizedBox(height: 16),
            if (filtered.isEmpty)
              EmptyStateCard(
                icon: Icons.support_agent_rounded,
                title: 'No community requests yet',
                message:
                    'Submit maintenance alerts, missing resources, or accessibility needs for volunteers and admins to review.',
                actionLabel: 'Submit Request',
                onAction: _openCreateNeedSheet,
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
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Text(
                                  filtered[i].title,
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                              ),
                              const SizedBox(width: 8),
                              StatusBadge(
                                label: filtered[i].status.label,
                                color: _statusColor(filtered[i].status),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            filtered[i].description,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              StatusBadge(
                                label: 'Priority: ${filtered[i].priority.label}',
                                color: _priorityColor(filtered[i].priority),
                              ),
                              StatusBadge(
                                label: filtered[i].category,
                                color: AssetraPalette.sage,
                              ),
                              StatusBadge(
                                label: filtered[i].locationName,
                                color: AssetraPalette.forestMid,
                                icon: Icons.location_on_rounded,
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'By ${filtered[i].requesterName} · ${DateFormat.yMMMd().format(filtered[i].createdAt)}',
                                  style: Theme.of(context).textTheme.labelSmall,
                                ),
                              ),
                              if (canTrackStatus || filtered[i].requesterId == user?.id)
                                PopupMenuButton<NeedStatus>(
                                  tooltip: 'Update request status',
                                  onSelected: (next) => ref
                                      .read(needControllerProvider.notifier)
                                      .updateStatus(filtered[i].id, next),
                                  itemBuilder: (_) => NeedStatus.values
                                      .map(
                                        (st) => PopupMenuItem(
                                          value: st,
                                          child: Text('Mark ${st.label}'),
                                        ),
                                      )
                                      .toList(),
                                  child: const Chip(
                                    label: Text('Update Status'),
                                    avatar: Icon(Icons.sync_alt_rounded, size: 16),
                                  ),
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
