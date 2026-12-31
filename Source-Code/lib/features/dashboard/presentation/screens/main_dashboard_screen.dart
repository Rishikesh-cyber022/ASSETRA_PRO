import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../../services/core_providers.dart';
import '../../../../widgets/animated_entrance.dart';
import '../../../activities/presentation/providers/activity_provider.dart';
import '../../../assets/domain/entities/community_asset.dart';
import '../../../assets/presentation/providers/asset_provider.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../needs/domain/entities/community_need.dart';
import '../../../needs/presentation/providers/need_provider.dart';
import '../../../notifications/presentation/providers/notification_provider.dart';
import '../../../volunteers/presentation/providers/volunteer_provider.dart';
import '../widgets/dashboard_widgets.dart';

/// Redesigned Assetra Community Dashboard powered exclusively by live database
/// state (Assets, Needs, Volunteers, Activities, Notifications, and Sync).
class MainDashboardScreen extends ConsumerWidget {
  const MainDashboardScreen({super.key, this.header});

  final Widget? header;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).user;
    final assets = ref.watch(assetControllerProvider).assets;
    final needs = ref.watch(needControllerProvider);
    final volunteers = ref.watch(volunteerControllerProvider);
    final activities = ref.watch(activityControllerProvider);
    final notifications = ref.watch(notificationControllerProvider);
    final syncState = ref.watch(connectivitySyncProvider);
    final firebase = ref.watch(firebaseServiceProvider);
    final brand = context.assetraColors;

    final availableAssets = assets
        .where((a) => a.availability == AssetAvailability.available)
        .length;
    final maintenanceAssets = assets
        .where((a) => a.availability == AssetAvailability.maintenance)
        .length;
    final openNeeds =
        needs.where((n) => n.status != NeedStatus.resolved).length;
    final urgentNeeds = needs
        .where(
          (n) =>
              n.status != NeedStatus.resolved &&
              n.priority == NeedPriority.urgent,
        )
        .length;
    final activeVolunteers = volunteers.where((v) => v.isAvailableNow).length;
    final upcomingActivities = activities.where((a) => !a.isCompleted).length;
    final totalParticipants = activities.fold<int>(
      0,
      (sum, act) => sum + act.participantIds.length,
    );

    final sortedActivities = [...activities]
      ..sort((a, b) => b.scheduledAt.compareTo(a.scheduledAt));

    final updatesFeed = CommunityUpdateRecord.buildFeed(
      notifications: notifications.items,
      assets: assets,
      needs: needs,
      activities: activities,
      navigate: (route) =>
          route == '/activities' ? context.go(route) : context.push(route),
      markRead: (id) =>
          ref.read(notificationControllerProvider.notifier).markAsRead(id),
    );

    final quickActions = <QuickActionItem>[
      QuickActionItem(
        icon: Icons.add_location_alt_rounded,
        label: 'Register Asset',
        subtitle: 'Catalog property',
        accent: brand.accentGreen,
        onTap: () => context.push('/assets/new'),
      ),
      QuickActionItem(
        icon: Icons.map_rounded,
        label: 'Community Map',
        subtitle: '${assets.length} mapped pins',
        accent: AssetraPalette.forestMid,
        onTap: () => context.push('/map'),
      ),
      QuickActionItem(
        icon: Icons.report_problem_outlined,
        label: 'Submit Need',
        subtitle: '$openNeeds open now',
        accent: AssetraPalette.gold,
        onTap: () => context.push('/needs'),
      ),
      QuickActionItem(
        icon: Icons.event_available_rounded,
        label: 'Activities',
        subtitle: '$upcomingActivities upcoming',
        accent: AssetraPalette.sage,
        onTap: () => context.go('/activities'),
      ),
      QuickActionItem(
        icon: Icons.menu_book_rounded,
        label: 'Learning Centre',
        subtitle: 'Guides & estimator',
        accent: AssetraPalette.infoTeal,
        onTap: () => context.push('/learning'),
      ),
      QuickActionItem(
        icon: Icons.bar_chart_rounded,
        label: 'Reports',
        subtitle: 'Live DB charts',
        accent: brand.accentGreen,
        onTap: () => context.push('/reports'),
      ),
      QuickActionItem(
        icon: Icons.volunteer_activism_rounded,
        label: 'Volunteers',
        subtitle: '$activeVolunteers ready',
        accent: AssetraPalette.gold,
        onTap: () => context.push('/volunteers'),
      ),
      if (user?.isAdmin == true)
        QuickActionItem(
          icon: Icons.admin_panel_settings_rounded,
          label: 'Admin Panel',
          subtitle: 'Moderation tools',
          accent: AssetraPalette.forestPrimary,
          onTap: () => context.push('/admin'),
        ),
    ];

    final assetReadyRatio =
        assets.isEmpty ? null : (availableAssets / assets.length);
    final needResolvedRatio = needs.isEmpty
        ? null
        : ((needs.length - openNeeds) / needs.length);

    return SafeArea(
      child: ListView(
        padding: AppSpacing.screenPadding,
        children: [
          if (header != null) ...[
            AnimatedEntrance(child: header!),
            AppSpacing.vLg,
          ],

          // Hero workspace overview card.
          AnimatedEntrance(
            delay: const Duration(milliseconds: 45),
            child: AssetraHeroSurface(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.xs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      StatusBadge(
                        label: user?.role.label ?? 'Community Member',
                        color: AssetraPalette.goldBright,
                        icon: Icons.verified_user_rounded,
                      ),
                      StatusBadge(
                        label: firebase.isConfigured
                            ? 'Firebase Synced'
                            : (syncState.isOnline
                                ? 'Local Cache Ready'
                                : 'Offline Queued (${syncState.pendingCount})'),
                        color: AssetraPalette.mint,
                        icon: syncState.isOnline
                            ? Icons.cloud_done_rounded
                            : Icons.cloud_off_rounded,
                      ),
                    ],
                  ),
                  AppSpacing.vMd,
                  Text(
                    'Hello, ${user?.name ?? 'Neighbor'}',
                    style: const TextStyle(
                      color: AssetraPalette.ivory,
                      fontSize: 23,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                    ),
                  ),
                  AppSpacing.vXs,
                  Text(
                    user?.neighborhood.isNotEmpty == true
                        ? 'Stewarding shared community assets in ${user!.neighborhood}.'
                        : 'Track shared neighborhood assets, coordinate community requests, and steward local resources together.',
                    style: const TextStyle(
                      color: AssetraPalette.mint,
                      fontSize: 13.5,
                      height: 1.45,
                    ),
                  ),
                  if (assets.isNotEmpty) ...[
                    AppSpacing.vMd,
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.08),
                        borderRadius: AppRadius.mdBorder,
                        border: Border.all(
                          color: AssetraPalette.mint.withValues(alpha: 0.22),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Text(
                                'Asset Readiness',
                                style: TextStyle(
                                  color: AssetraPalette.ivory,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                '$availableAssets of ${assets.length} available',
                                style: const TextStyle(
                                  color: AssetraPalette.goldBright,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                          AppSpacing.vXs,
                          ClipRRect(
                            borderRadius: AppRadius.pillBorder,
                            child: LinearProgressIndicator(
                              minHeight: 6,
                              value: assetReadyRatio,
                              backgroundColor: Colors.white.withValues(alpha: 0.14),
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                AssetraPalette.goldBright,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  AppSpacing.vLg,
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      FilledButton.icon(
                        onPressed: () => context.push('/assets/new'),
                        style: FilledButton.styleFrom(
                          backgroundColor: AssetraPalette.surfaceWhite,
                          foregroundColor: AssetraPalette.forestDeep,
                          minimumSize: const Size(0, 44),
                        ),
                        icon: const Icon(
                          Icons.add_location_alt_rounded,
                          color: AssetraPalette.gold,
                        ),
                        label: const Text('Register Asset'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => context.go('/assets'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AssetraPalette.ivory,
                          side: BorderSide(
                            color: AssetraPalette.mint.withValues(alpha: 0.45),
                          ),
                          minimumSize: const Size(0, 44),
                        ),
                        icon: const Icon(Icons.inventory_2_outlined),
                        label: const Text('Browse Register'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          AppSpacing.vXl,

          // Live database summary KPI grid.
          const AssetraSectionHeader(
            title: 'Community Overview',
            subtitle: 'Live metrics synced from your local & cloud database',
          ),
          AppSpacing.vMd,
          AnimatedEntrance(
            delay: const Duration(milliseconds: 90),
            child: Row(
              children: [
                Expanded(
                  child: DashboardSummaryCard(
                    icon: Icons.inventory_2_rounded,
                    label: 'Registered Assets',
                    value: '${assets.length}',
                    subtitle: maintenanceAssets > 0
                        ? '$availableAssets ready · $maintenanceAssets repair'
                        : '$availableAssets available',
                    accent: brand.accentGreen,
                    progress: assetReadyRatio,
                    onTap: () => context.go('/assets'),
                  ),
                ),
                AppSpacing.hMd,
                Expanded(
                  child: DashboardSummaryCard(
                    icon: Icons.support_agent_rounded,
                    label: 'Community Needs',
                    value: '${needs.length}',
                    subtitle: urgentNeeds > 0
                        ? '$openNeeds open · $urgentNeeds urgent'
                        : '$openNeeds open requests',
                    accent: AssetraPalette.gold,
                    progress: needResolvedRatio,
                    onTap: () => context.push('/needs'),
                  ),
                ),
              ],
            ),
          ),
          AppSpacing.vMd,
          AnimatedEntrance(
            delay: const Duration(milliseconds: 130),
            child: Row(
              children: [
                Expanded(
                  child: DashboardSummaryCard(
                    icon: Icons.volunteer_activism_rounded,
                    label: 'Volunteers',
                    value: '${volunteers.length}',
                    subtitle: '$activeVolunteers available now',
                    accent: AssetraPalette.sage,
                    onTap: () => context.push('/volunteers'),
                  ),
                ),
                AppSpacing.hMd,
                Expanded(
                  child: DashboardSummaryCard(
                    icon: Icons.event_available_rounded,
                    label: 'Activities',
                    value: '${activities.length}',
                    subtitle: '$totalParticipants participant sign-ups',
                    accent: AssetraPalette.forestMid,
                    onTap: () => context.go('/activities'),
                  ),
                ),
              ],
            ),
          ),

          AppSpacing.vXl,

          // Modern Quick Actions 2-column grid.
          const AssetraSectionHeader(
            title: 'Quick Actions',
            subtitle: 'Start a community workflow in one tap',
          ),
          AppSpacing.vMd,
          AnimatedEntrance(
            delay: const Duration(milliseconds: 120),
            offsetY: 0,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final itemWidth = (constraints.maxWidth - AppSpacing.sm) / 2;
                return Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: quickActions.map((item) {
                    return SizedBox(
                      width: itemWidth,
                      child: DashboardQuickActionTile(item: item),
                    );
                  }).toList(),
                );
              },
            ),
          ),

          AppSpacing.vXl,

          // Recent Activities driven by real ActivityController records.
          AssetraSectionHeader(
            title: 'Recent Activities',
            subtitle: 'Scheduled drives & community participation',
            trailing: TextButton(
              onPressed: () => context.go('/activities'),
              child: Text(activities.isEmpty ? 'Create' : 'See all'),
            ),
          ),
          AppSpacing.vMd,
          if (sortedActivities.isEmpty)
            EmptyStateCard(
              icon: Icons.event_note_outlined,
              title: 'No community activities logged',
              message:
                  'Create a neighborhood clean-up, tank inspection, or volunteer drive to coordinate participants here.',
              actionLabel: 'Schedule Activity',
              onAction: () => context.go('/activities'),
            )
          else
            for (var i = 0; i < sortedActivities.take(3).length; i++) ...[
              AnimatedEntrance(
                delay: Duration(milliseconds: 40 * i),
                offsetY: 0,
                child: DashboardActivityTile(
                  activity: sortedActivities[i],
                  isJoined: sortedActivities[i]
                      .participantIds
                      .contains(user?.id ?? 'guest'),
                  onToggleJoin: () => ref
                      .read(activityControllerProvider.notifier)
                      .toggleParticipation(
                        activityId: sortedActivities[i].id,
                        userId: user?.id ?? 'guest',
                        userName: user?.name ?? 'Neighbor',
                      ),
                  onTap: () => context.go('/activities'),
                ),
              ),
              if (i < sortedActivities.take(3).length - 1) AppSpacing.vMd,
            ],

          AppSpacing.vXl,

          // Community Updates timeline driven by real DB records & alerts.
          AssetraSectionHeader(
            title: 'Community Updates',
            subtitle: 'Real-time updates from assets, needs, and alerts',
            trailing: TextButton(
              onPressed: () => context.push('/notifications'),
              child: Text(
                notifications.unreadCount > 0
                    ? '${notifications.unreadCount} unread'
                    : 'Alerts',
              ),
            ),
          ),
          AppSpacing.vMd,
          if (updatesFeed.isEmpty)
            EmptyStateCard(
              icon: Icons.dynamic_feed_outlined,
              title: 'No community updates yet',
              message:
                  'Register an asset, report a neighborhood need, or join an activity—live community updates will populate automatically.',
              actionLabel: 'Register First Asset',
              onAction: () => context.push('/assets/new'),
            )
          else
            for (var i = 0; i < updatesFeed.length; i++) ...[
              AnimatedEntrance(
                delay: Duration(milliseconds: 35 * i),
                offsetY: 0,
                child: DashboardUpdateTile(record: updatesFeed[i]),
              ),
              if (i < updatesFeed.length - 1) AppSpacing.vMd,
            ],
        ],
      ),
    );
  }
}
