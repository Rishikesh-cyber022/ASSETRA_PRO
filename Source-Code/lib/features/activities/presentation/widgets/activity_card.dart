import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../domain/entities/community_activity.dart';

/// Semantic category icon helper for community activities.
IconData activityCategoryIcon(String category) {
  return switch (category) {
    'Maintenance Drive' => Icons.build_circle_rounded,
    'Water Audit' => Icons.water_drop_rounded,
    'Tree Planting' => Icons.park_rounded,
    'Community Workshop' => Icons.school_rounded,
    'Clean-Up Event' => Icons.cleaning_services_rounded,
    _ => Icons.event_available_rounded,
  };
}

/// Semantic category accent color helper for community activities.
Color activityCategoryColor(String category) {
  return switch (category) {
    'Maintenance Drive' => AssetraPalette.warningAmber,
    'Water Audit' => AssetraPalette.infoTeal,
    'Tree Planting' => AssetraPalette.forestPrimary,
    'Community Workshop' => AssetraPalette.gold,
    'Clean-Up Event' => AssetraPalette.sage,
    _ => AssetraPalette.forestMid,
  };
}

/// Reusable community event card displaying category, schedule date/time,
/// venue location, organizer, participants, and status controls.
class ActivityCard extends StatelessWidget {
  const ActivityCard({
    super.key,
    required this.activity,
    required this.isJoined,
    required this.canManage,
    required this.onToggleJoin,
    this.onToggleComplete,
    this.onDelete,
    this.onViewParticipants,
  });

  final CommunityActivity activity;
  final bool isJoined;
  final bool canManage;
  final VoidCallback onToggleJoin;
  final VoidCallback? onToggleComplete;
  final VoidCallback? onDelete;
  final VoidCallback? onViewParticipants;

  @override
  Widget build(BuildContext context) {
    final brand = context.assetraColors;
    final catColor = activityCategoryColor(activity.category);
    final catIcon = activityCategoryIcon(activity.category);
    final scheduleLabel =
        DateFormat('MMM d, y · h:mm a').format(activity.scheduledAt);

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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: catColor.withValues(alpha: brand.isDark ? 0.24 : 0.14),
                    borderRadius: AppRadius.smBorder,
                  ),
                  child: Icon(catIcon, size: 20, color: catColor),
                ),
                AppSpacing.hMd,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        activity.title,
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        activity.category,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: brand.mutedText,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ],
                  ),
                ),
                AppSpacing.hSm,
                StatusBadge(
                  label: activity.isCompleted ? 'Completed' : 'Upcoming',
                  icon: activity.isCompleted
                      ? Icons.task_alt_rounded
                      : Icons.event_available_rounded,
                  color: activity.isCompleted
                      ? AssetraPalette.sage
                      : AssetraPalette.forestPrimary,
                ),
              ],
            ),
            AppSpacing.vMd,
            Text(
              activity.description,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    height: 1.4,
                  ),
            ),
            AppSpacing.vMd,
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
                        size: 15,
                        color: AssetraPalette.gold,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          activity.locationName,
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
                        Icons.schedule_rounded,
                        size: 14,
                        color: brand.mutedText,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          '$scheduleLabel · By ${activity.organizerName}',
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
            AppSpacing.vMd,
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                ActionChip(
                  avatar: Icon(
                    Icons.groups_rounded,
                    size: 16,
                    color: brand.accentGreen,
                  ),
                  label: Text('${activity.participantIds.length} participants'),
                  onPressed: onViewParticipants,
                ),
                OutlinedButton.icon(
                  onPressed: onToggleJoin,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 38),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                  icon: Icon(
                    isJoined
                        ? Icons.check_circle_rounded
                        : Icons.how_to_reg_rounded,
                    size: 18,
                    color: isJoined
                        ? AssetraPalette.forestPrimary
                        : AssetraPalette.gold,
                  ),
                  label: Text(isJoined ? 'Participating' : 'Participate'),
                ),
                if (canManage && onToggleComplete != null)
                  IconButton.filledTonal(
                    tooltip: activity.isCompleted
                        ? 'Reopen event'
                        : 'Mark completed',
                    onPressed: onToggleComplete,
                    icon: Icon(
                      activity.isCompleted
                          ? Icons.replay_rounded
                          : Icons.task_alt_rounded,
                    ),
                  ),
                if (canManage && onDelete != null)
                  IconButton(
                    tooltip: 'Delete event',
                    onPressed: onDelete,
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      color: AssetraPalette.dangerCrimson,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
