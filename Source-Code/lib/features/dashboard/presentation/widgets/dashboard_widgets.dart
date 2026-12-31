import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../activities/domain/entities/community_activity.dart';
import '../../../assets/domain/entities/community_asset.dart';
import '../../../needs/domain/entities/community_need.dart';
import '../../../notifications/domain/entities/app_notification.dart';

/// Modern summary KPI card backed by live database counts and optional ratio bar.
class DashboardSummaryCard extends StatelessWidget {
  const DashboardSummaryCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.subtitle,
    required this.accent,
    required this.onTap,
    this.progress,
  });

  final IconData icon;
  final String label;
  final String value;
  final String subtitle;
  final Color accent;
  final VoidCallback onTap;
  final double? progress;

  @override
  Widget build(BuildContext context) {
    final brand = context.assetraColors;
    return Container(
      decoration: BoxDecoration(
        color: brand.cardSurface,
        borderRadius: AppRadius.lgBorder,
        border: Border.all(color: brand.cardBorder),
        boxShadow: AssetraShadows.softCard(isDark: brand.isDark),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: AppRadius.lgBorder,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.lgBorder,
          child: Padding(
            padding: AppSpacing.compactCardPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(9),
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: brand.isDark ? 0.22 : 0.14),
                        borderRadius: AppRadius.smBorder,
                      ),
                      child: Icon(icon, size: 19, color: accent),
                    ),
                    const Spacer(),
                    Icon(
                      Icons.arrow_outward_rounded,
                      size: 16,
                      color: brand.mutedText,
                    ),
                  ],
                ),
                AppSpacing.vMd,
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: Text(
                    value,
                    key: ValueKey('${label}_$value'),
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                if (progress != null) ...[
                  AppSpacing.vSm,
                  ClipRRect(
                    borderRadius: AppRadius.pillBorder,
                    child: LinearProgressIndicator(
                      minHeight: 5,
                      value: progress!.clamp(0.0, 1.0),
                      backgroundColor: brand.subtleSurface,
                      valueColor: AlwaysStoppedAnimation<Color>(accent),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Action data model for the dashboard quick-action tile grid.
class QuickActionItem {
  const QuickActionItem({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.accent,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String subtitle;
  final Color accent;
  final VoidCallback onTap;
}

/// Clean 2-column quick action grid with rounded icon pills and subtle borders.
class DashboardQuickActionTile extends StatelessWidget {
  const DashboardQuickActionTile({super.key, required this.item});

  final QuickActionItem item;

  @override
  Widget build(BuildContext context) {
    final brand = context.assetraColors;
    return Container(
      decoration: BoxDecoration(
        color: brand.cardSurface,
        borderRadius: AppRadius.mdBorder,
        border: Border.all(color: brand.cardBorder),
        boxShadow: AssetraShadows.softCard(isDark: brand.isDark),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: AppRadius.mdBorder,
        child: InkWell(
          onTap: item.onTap,
          borderRadius: AppRadius.mdBorder,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.md,
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: item.accent.withValues(alpha: brand.isDark ? 0.22 : 0.13),
                    borderRadius: AppRadius.smBorder,
                  ),
                  child: Icon(item.icon, size: 18, color: item.accent),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        item.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                            ),
                      ),
                      Text(
                        item.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontSize: 11,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Interactive recent community activity card backed directly by `CommunityActivity`.
class DashboardActivityTile extends StatelessWidget {
  const DashboardActivityTile({
    super.key,
    required this.activity,
    required this.isJoined,
    required this.onToggleJoin,
    required this.onTap,
  });

  final CommunityActivity activity;
  final bool isJoined;
  final VoidCallback onToggleJoin;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final brand = context.assetraColors;
    return Container(
      decoration: BoxDecoration(
        color: brand.cardSurface,
        borderRadius: AppRadius.lgBorder,
        border: Border.all(color: brand.cardBorder),
        boxShadow: AssetraShadows.softCard(isDark: brand.isDark),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: AppRadius.lgBorder,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.lgBorder,
          child: Padding(
            padding: AppSpacing.compactCardPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: brand.goldContainer,
                        borderRadius: AppRadius.smBorder,
                      ),
                      child: Icon(
                        Icons.event_available_rounded,
                        size: 20,
                        color: brand.onGoldContainer,
                      ),
                    ),
                    AppSpacing.hMd,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            activity.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${activity.locationName} · ${DateFormat.yMMMd().format(activity.scheduledAt)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    AppSpacing.hSm,
                    StatusBadge(
                      label: activity.isCompleted ? 'Completed' : 'Upcoming',
                      color: activity.isCompleted
                          ? AssetraPalette.sage
                          : brand.accentGreen,
                    ),
                  ],
                ),
                AppSpacing.vMd,
                Row(
                  children: [
                    StatusBadge(
                      label: activity.category,
                      color: AssetraPalette.gold,
                    ),
                    AppSpacing.hSm,
                    StatusBadge(
                      label: '${activity.participantIds.length} joined',
                      color: AssetraPalette.sage,
                      icon: Icons.groups_rounded,
                    ),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: onToggleJoin,
                      style: TextButton.styleFrom(
                        minimumSize: const Size(0, 34),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                      ),
                      icon: Icon(
                        isJoined
                            ? Icons.check_circle_rounded
                            : Icons.how_to_reg_rounded,
                        size: 16,
                      ),
                      label: Text(isJoined ? 'Joined' : 'Join'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Real-data timeline update entry compiled from database records.
class CommunityUpdateRecord {
  const CommunityUpdateRecord({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.timestamp,
    required this.icon,
    required this.color,
    required this.onTap,
    this.isUnread = false,
  });

  final String id;
  final String title;
  final String subtitle;
  final String badge;
  final DateTime timestamp;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final bool isUnread;

  static List<CommunityUpdateRecord> buildFeed({
    required List<AppNotification> notifications,
    required List<CommunityAsset> assets,
    required List<CommunityNeed> needs,
    required List<CommunityActivity> activities,
    required void Function(String route) navigate,
    required void Function(String notificationId) markRead,
  }) {
    final feed = <CommunityUpdateRecord>[];

    // Prefer persisted notifications first (which capture live creations/edits),
    // then supplement with recent asset/need/activity records if notifications
    // were cleared so the Community Updates feed always reflects live DB state.
    for (final item in notifications.take(5)) {
      feed.add(
        CommunityUpdateRecord(
          id: item.id,
          title: item.title,
          subtitle: item.body,
          badge: item.type.label,
          timestamp: item.createdAt,
          icon: switch (item.type) {
            NotificationType.asset => Icons.inventory_2_rounded,
            NotificationType.need => Icons.support_agent_rounded,
            NotificationType.activity => Icons.event_available_rounded,
            NotificationType.system => Icons.notifications_active_rounded,
          },
          color: switch (item.type) {
            NotificationType.asset => AssetraPalette.forestPrimary,
            NotificationType.need => AssetraPalette.gold,
            NotificationType.activity => AssetraPalette.forestMid,
            NotificationType.system => AssetraPalette.infoTeal,
          },
          isUnread: !item.isRead,
          onTap: () {
            markRead(item.id);
            navigate(item.targetRoute ?? '/notifications');
          },
        ),
      );
    }

    if (feed.length < 4) {
      for (final asset in assets.take(2)) {
        final alreadyPresent = feed.any((f) => f.subtitle.contains(asset.name));
        if (!alreadyPresent) {
          feed.add(
            CommunityUpdateRecord(
              id: 'asset_${asset.id}',
              title: asset.name,
              subtitle:
                  '${asset.category.label} · ${asset.locationName} (${asset.availability.label})',
              badge: 'Asset Record',
              timestamp: asset.updatedAt,
              icon: Icons.location_on_rounded,
              color: AssetraPalette.forestPrimary,
              onTap: () => navigate('/assets/${asset.id}'),
            ),
          );
        }
      }
      for (final need in needs.take(2)) {
        final alreadyPresent = feed.any((f) => f.subtitle.contains(need.title));
        if (!alreadyPresent) {
          feed.add(
            CommunityUpdateRecord(
              id: 'need_${need.id}',
              title: need.title,
              subtitle:
                  '${need.category} · ${need.locationName} (${need.status.label})',
              badge: 'Priority: ${need.priority.label}',
              timestamp: need.createdAt,
              icon: Icons.report_problem_rounded,
              color: AssetraPalette.gold,
              onTap: () => navigate('/needs'),
            ),
          );
        }
      }
      for (final act in activities.take(2)) {
        final alreadyPresent = feed.any((f) => f.subtitle.contains(act.title));
        if (!alreadyPresent) {
          feed.add(
            CommunityUpdateRecord(
              id: 'act_${act.id}',
              title: act.title,
              subtitle:
                  '${act.category} · ${act.locationName} (${act.participantIds.length} joined)',
              badge: act.isCompleted ? 'Completed' : 'Upcoming Drive',
              timestamp: act.scheduledAt,
              icon: Icons.groups_rounded,
              color: AssetraPalette.forestMid,
              onTap: () => navigate('/activities'),
            ),
          );
        }
      }
    }

    feed.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return feed.take(5).toList();
  }
}

/// Clean card row displaying an item from the live Community Updates feed.
class DashboardUpdateTile extends StatelessWidget {
  const DashboardUpdateTile({super.key, required this.record});

  final CommunityUpdateRecord record;

  @override
  Widget build(BuildContext context) {
    final brand = context.assetraColors;
    return Container(
      decoration: BoxDecoration(
        color: brand.cardSurface,
        borderRadius: AppRadius.lgBorder,
        border: Border.all(
          color: record.isUnread
              ? AssetraPalette.gold.withValues(alpha: 0.65)
              : brand.cardBorder,
        ),
        boxShadow: AssetraShadows.softCard(isDark: brand.isDark),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: AppRadius.lgBorder,
        child: InkWell(
          onTap: record.onTap,
          borderRadius: AppRadius.lgBorder,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.md,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: record.color.withValues(alpha: brand.isDark ? 0.22 : 0.13),
                    borderRadius: AppRadius.smBorder,
                  ),
                  child: Icon(record.icon, size: 19, color: record.color),
                ),
                AppSpacing.hMd,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              record.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontWeight: FontWeight.w800),
                            ),
                          ),
                          if (record.isUnread) ...[
                            AppSpacing.hXs,
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: AssetraPalette.gold,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        record.subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      AppSpacing.vSm,
                      Row(
                        children: [
                          StatusBadge(label: record.badge, color: record.color),
                          const Spacer(),
                          Text(
                            DateFormat.MMMd().add_jm().format(record.timestamp),
                            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                  color: brand.mutedText,
                                ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
