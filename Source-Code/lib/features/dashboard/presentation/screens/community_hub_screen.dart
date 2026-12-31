import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../widgets/animated_entrance.dart';
import '../../../activities/presentation/providers/activity_provider.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../needs/presentation/providers/need_provider.dart';
import '../../../notifications/presentation/providers/notification_provider.dart';
import '../../../volunteers/presentation/providers/volunteer_provider.dart';

/// Community Hub aggregating Needs, Volunteers, Activities, Learning Centre,
/// Reports & Analytics, Notifications, and Admin Console.
class CommunityHubScreen extends ConsumerWidget {
  const CommunityHubScreen({super.key, this.header});

  final Widget? header;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).user;
    final needsCount = ref.watch(needControllerProvider).length;
    final volunteersCount = ref.watch(volunteerControllerProvider).length;
    final activitiesCount = ref.watch(activityControllerProvider).length;
    final unreadAlerts = ref.watch(notificationControllerProvider).unreadCount;

    final tiles = <_HubTileData>[
      _HubTileData(
        icon: Icons.support_agent_rounded,
        title: 'Community Needs',
        subtitle: '$needsCount requests tracked',
        color: AssetraPalette.gold,
        route: '/needs',
      ),
      _HubTileData(
        icon: Icons.volunteer_activism_rounded,
        title: 'Volunteer Directory',
        subtitle: '$volunteersCount enrolled members',
        color: AssetraPalette.forestPrimary,
        route: '/volunteers',
      ),
      _HubTileData(
        icon: Icons.event_available_rounded,
        title: 'Activity Tracker',
        subtitle: '$activitiesCount community events',
        color: AssetraPalette.forestMid,
        route: '/activities',
      ),
      const _HubTileData(
        icon: Icons.menu_book_rounded,
        title: 'Learning & Estimator',
        subtitle: 'Guides & rainwater sizing tool',
        color: AssetraPalette.sage,
        route: '/learning',
      ),
      const _HubTileData(
        icon: Icons.bar_chart_rounded,
        title: 'Reports & Analytics',
        subtitle: 'Live database charts & metrics',
        color: AssetraPalette.infoTeal,
        route: '/reports',
      ),
      _HubTileData(
        icon: Icons.notifications_active_rounded,
        title: 'Notification Centre',
        subtitle: unreadAlerts > 0 ? '$unreadAlerts unread updates' : 'All caught up',
        color: AssetraPalette.gold,
        route: '/notifications',
      ),
      if (user?.isAdmin == true)
        const _HubTileData(
          icon: Icons.admin_panel_settings_rounded,
          title: 'Admin Dashboard',
          subtitle: 'Manage users, assets & requests',
          color: AssetraPalette.forestDeep,
          route: '/admin',
        ),
    ];

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        children: [
          if (header != null) ...[
            header!,
            const SizedBox(height: 16),
          ],
          Text(
            'Community Services',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 4),
          Text(
            'Navigate every Assetra neighborhood module',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 16),
          for (var i = 0; i < tiles.length; i++) ...[
            AnimatedEntrance(
              delay: Duration(milliseconds: 35 * i),
              child: Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  leading: Container(
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      color: tiles[i].color.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(tiles[i].icon, color: tiles[i].color),
                  ),
                  title: Text(
                    tiles[i].title,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  subtitle: Text(tiles[i].subtitle),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push(tiles[i].route),
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

class _HubTileData {
  const _HubTileData({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.route,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final String route;
}
