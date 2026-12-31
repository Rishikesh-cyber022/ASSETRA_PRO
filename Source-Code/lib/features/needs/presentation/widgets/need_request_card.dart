import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../domain/entities/community_need.dart';

/// Semantic color mapping for [NeedPriority].
Color needPriorityColor(NeedPriority priority) {
  return switch (priority) {
    NeedPriority.low => AssetraPalette.sage,
    NeedPriority.medium => AssetraPalette.infoTeal,
    NeedPriority.high => AssetraPalette.warningAmber,
    NeedPriority.urgent => AssetraPalette.dangerCrimson,
  };
}

/// Semantic icon mapping for [NeedPriority].
IconData needPriorityIcon(NeedPriority priority) {
  return switch (priority) {
    NeedPriority.low => Icons.low_priority_rounded,
    NeedPriority.medium => Icons.flag_rounded,
    NeedPriority.high => Icons.priority_high_rounded,
    NeedPriority.urgent => Icons.emergency_rounded,
  };
}

/// Semantic color mapping for [NeedStatus].
Color needStatusColor(NeedStatus status) {
  return switch (status) {
    NeedStatus.open => AssetraPalette.warningAmber,
    NeedStatus.inProgress => AssetraPalette.infoTeal,
    NeedStatus.resolved => AssetraPalette.forestPrimary,
  };
}

/// Semantic icon mapping for [NeedStatus].
IconData needStatusIcon(NeedStatus status) {
  return switch (status) {
    NeedStatus.open => Icons.radio_button_checked_rounded,
    NeedStatus.inProgress => Icons.autorenew_rounded,
    NeedStatus.resolved => Icons.check_circle_rounded,
  };
}

/// Category icon mapping for community need categories.
IconData needCategoryIcon(String category) {
  return switch (category) {
    'Water & Drainage' => Icons.water_drop_rounded,
    'Street Lighting' => Icons.lightbulb_rounded,
    'Waste & Recycling' => Icons.recycling_rounded,
    'Asset Repair' => Icons.build_rounded,
    'Accessibility' => Icons.accessible_rounded,
    'Safety & Emergency' => Icons.shield_rounded,
    _ => Icons.support_agent_rounded,
  };
}

/// Category accent color mapping for community need categories.
Color needCategoryColor(String category) {
  return switch (category) {
    'Water & Drainage' => AssetraPalette.infoTeal,
    'Street Lighting' => AssetraPalette.gold,
    'Waste & Recycling' => AssetraPalette.forestPrimary,
    'Asset Repair' => AssetraPalette.warningAmber,
    'Accessibility' => AssetraPalette.sage,
    'Safety & Emergency' => AssetraPalette.dangerCrimson,
    _ => AssetraPalette.forestMid,
  };
}

/// Modern community request card featuring category emblem, priority & status
/// badges, visual 3-step resolution progress tracker, location strip, and
/// authorized status management actions.
class NeedRequestCard extends StatelessWidget {
  const NeedRequestCard({
    super.key,
    required this.need,
    required this.canManageStatus,
    required this.canDelete,
    required this.onStatusSelected,
    this.onPrioritySelected,
    this.onDelete,
  });

  final CommunityNeed need;
  final bool canManageStatus;
  final bool canDelete;
  final ValueChanged<NeedStatus> onStatusSelected;
  final ValueChanged<NeedPriority>? onPrioritySelected;
  final VoidCallback? onDelete;

  NeedStatus? get _nextStatus => switch (need.status) {
        NeedStatus.open => NeedStatus.inProgress,
        NeedStatus.inProgress => NeedStatus.resolved,
        NeedStatus.resolved => null,
      };

  String? get _nextActionLabel => switch (need.status) {
        NeedStatus.open => 'Start Progress',
        NeedStatus.inProgress => 'Mark Resolved',
        NeedStatus.resolved => null,
      };

  @override
  Widget build(BuildContext context) {
    final brand = context.assetraColors;
    final priorityColor = needPriorityColor(need.priority);
    final statusColor = needStatusColor(need.status);
    final categoryIcon = needCategoryIcon(need.category);
    final categoryColor = needCategoryColor(need.category);
    final nextStatus = _nextStatus;
    final nextActionLabel = _nextActionLabel;

    return Container(
      decoration: BoxDecoration(
        color: brand.cardSurface,
        borderRadius: AppRadius.lgBorder,
        border: Border.all(
          color: need.priority == NeedPriority.urgent &&
                  need.status != NeedStatus.resolved
              ? AssetraPalette.dangerCrimson.withValues(alpha: 0.45)
              : brand.cardBorder,
        ),
        boxShadow: AssetraShadows.softCard(isDark: brand.isDark),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Tinted top accent strip pairing category + priority at a glance.
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.card,
              vertical: AppSpacing.md,
            ),
            decoration: BoxDecoration(
              color: brand.isDark
                  ? AssetraPalette.darkSurface
                  : categoryColor.withValues(alpha: 0.08),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(AppRadius.lg - 1),
              ),
              border: Border(bottom: BorderSide(color: brand.cardBorder)),
            ),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: categoryColor.withValues(
                          alpha: brand.isDark ? 0.24 : 0.14,
                        ),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        categoryIcon,
                        size: 16,
                        color: categoryColor,
                      ),
                    ),
                    AppSpacing.hSm,
                    Flexible(
                      child: Text(
                        need.category,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context)
                            .textTheme
                            .labelLarge
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ],
                ),
                StatusBadge(
                  label: 'Priority: ${need.priority.label}',
                  icon: needPriorityIcon(need.priority),
                  color: priorityColor,
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(AppSpacing.card),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title + active Status pill.
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        need.title,
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ),
                    AppSpacing.hSm,
                    StatusBadge(
                      label: need.status.label,
                      icon: needStatusIcon(need.status),
                      color: statusColor,
                    ),
                  ],
                ),
                AppSpacing.vSm,
                Text(
                  need.description,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        height: 1.4,
                      ),
                ),
                AppSpacing.vMd,

                // 3-step visual status tracking stepper.
                _RequestStatusStepper(status: need.status),
                AppSpacing.vMd,

                // Location & requester details strip.
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: brand.subtleSurface,
                    borderRadius: AppRadius.smBorder,
                    border: Border.all(color: brand.cardBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on_rounded,
                            size: 16,
                            color: AssetraPalette.gold,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              need.locationName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.person_outline_rounded,
                            size: 14,
                            color: brand.mutedText,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'By ${need.requesterName} · ${DateFormat.MMMd().add_jm().format(need.createdAt)}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context)
                                  .textTheme
                                  .labelSmall
                                  ?.copyWith(color: brand.mutedText),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                if (canManageStatus || canDelete) ...[
                  AppSpacing.vMd,
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (canManageStatus &&
                          nextStatus != null &&
                          nextActionLabel != null)
                        FilledButton.tonalIcon(
                          onPressed: () => onStatusSelected(nextStatus),
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(0, 38),
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                          ),
                          icon: Icon(needStatusIcon(nextStatus), size: 16),
                          label: Text(nextActionLabel),
                        ),
                      if (canManageStatus)
                        PopupMenuButton<NeedStatus>(
                          tooltip: 'Update request status',
                          onSelected: onStatusSelected,
                          itemBuilder: (_) => NeedStatus.values
                              .map(
                                (st) => PopupMenuItem(
                                  value: st,
                                  child: Row(
                                    children: [
                                      Icon(
                                        needStatusIcon(st),
                                        size: 17,
                                        color: needStatusColor(st),
                                      ),
                                      const SizedBox(width: 8),
                                      Text('Mark ${st.label}'),
                                    ],
                                  ),
                                ),
                              )
                              .toList(),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: brand.subtleSurface,
                              borderRadius: AppRadius.pillBorder,
                              border: Border.all(color: brand.cardBorder),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.sync_alt_rounded,
                                  size: 15,
                                  color: brand.accentGreen,
                                ),
                                const SizedBox(width: 5),
                                const Text(
                                  'Update Status',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      if (canManageStatus && onPrioritySelected != null)
                        PopupMenuButton<NeedPriority>(
                          tooltip: 'Adjust priority',
                          onSelected: onPrioritySelected,
                          itemBuilder: (_) => NeedPriority.values
                              .map(
                                (p) => PopupMenuItem(
                                  value: p,
                                  child: Row(
                                    children: [
                                      Icon(
                                        needPriorityIcon(p),
                                        size: 17,
                                        color: needPriorityColor(p),
                                      ),
                                      const SizedBox(width: 8),
                                      Text('${p.label} Priority'),
                                    ],
                                  ),
                                ),
                              )
                              .toList(),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: brand.subtleSurface,
                              borderRadius: AppRadius.pillBorder,
                              border: Border.all(color: brand.cardBorder),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.flag_outlined, size: 15),
                                SizedBox(width: 5),
                                Text(
                                  'Priority',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      if (canDelete && onDelete != null)
                        IconButton(
                          tooltip: 'Delete request',
                          visualDensity: VisualDensity.compact,
                          onPressed: onDelete,
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            size: 20,
                            color: AssetraPalette.dangerCrimson,
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RequestStatusStepper extends StatelessWidget {
  const _RequestStatusStepper({required this.status});

  final NeedStatus status;

  @override
  Widget build(BuildContext context) {
    final brand = context.assetraColors;
    final activeStep = status.stepIndex;
    final activeColor = needStatusColor(status);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: activeColor.withValues(alpha: brand.isDark ? 0.14 : 0.06),
        borderRadius: AppRadius.smBorder,
        border: Border.all(color: activeColor.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              for (var i = 0; i < NeedStatus.values.length; i++) ...[
                _StepDot(
                  completed: i < activeStep || status == NeedStatus.resolved,
                  current: i == activeStep,
                  activeColor: activeColor,
                ),
                if (i < NeedStatus.values.length - 1)
                  Expanded(
                    child: Container(
                      height: 3,
                      margin: const EdgeInsets.symmetric(horizontal: 6),
                      decoration: BoxDecoration(
                        borderRadius: AppRadius.pillBorder,
                        color: i < activeStep ? activeColor : brand.cardBorder,
                      ),
                    ),
                  ),
              ],
            ],
          ),
          AppSpacing.vXs,
          Row(
            children: [
              for (var i = 0; i < NeedStatus.values.length; i++)
                Expanded(
                  child: Text(
                    NeedStatus.values[i].label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: switch (i) {
                      0 => TextAlign.left,
                      1 => TextAlign.center,
                      _ => TextAlign.right,
                    },
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: (i <= activeStep)
                          ? FontWeight.w800
                          : FontWeight.w500,
                      color: (i <= activeStep)
                          ? Theme.of(context).colorScheme.onSurface
                          : brand.mutedText,
                    ),
                  ),
                ),
            ],
          ),
          AppSpacing.vXs,
          Text(
            status.summary,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: brand.mutedText,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}

class _StepDot extends StatelessWidget {
  const _StepDot({
    required this.completed,
    required this.current,
    required this.activeColor,
  });

  final bool completed;
  final bool current;
  final Color activeColor;

  @override
  Widget build(BuildContext context) {
    final brand = context.assetraColors;
    final highlighted = completed || current;

    return Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: highlighted ? activeColor : brand.cardSurface,
        border: Border.all(
          color: highlighted ? activeColor : brand.cardBorder,
          width: 1.5,
        ),
      ),
      child: Icon(
        completed
            ? Icons.check_rounded
            : (current ? Icons.circle : Icons.circle_outlined),
        size: completed ? 12 : 8,
        color: highlighted ? AssetraPalette.surfaceWhite : brand.mutedText,
      ),
    );
  }
}
