import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../../widgets/animated_entrance.dart';
import '../../../activities/presentation/providers/activity_provider.dart';
import '../../../assets/domain/entities/community_asset.dart';
import '../../../assets/presentation/providers/asset_provider.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../needs/domain/entities/community_need.dart';
import '../../../needs/presentation/providers/need_provider.dart';
import '../../../volunteers/presentation/providers/volunteer_provider.dart';

/// Main Community Dashboard displaying accurate live database metrics (zero
/// invented statistics), quick actions, recent updates, and direct navigation.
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
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final availableAssets = assets
        .where((a) => a.availability == AssetAvailability.available)
        .length;
    final openNeeds =
        needs.where((n) => n.status != NeedStatus.resolved).length;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        children: [
          if (header != null) ...[
            AnimatedEntrance(child: header!),
            const SizedBox(height: 16),
          ],

          // Hero greeting & primary register action.
          AnimatedEntrance(
            delay: const Duration(milliseconds: 50),
            child: Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AssetraPalette.forestDeep,
                    AssetraPalette.forestPrimary,
                    AssetraPalette.forestRich,
                  ],
                ),
                borderRadius: BorderRadius.circular(26),
                border: Border.all(
                  color: AssetraPalette.gold.withValues(alpha: 0.40),
                ),
                boxShadow: [
                  BoxShadow(
                    color: AssetraPalette.forestDeep.withValues(alpha: 0.22),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      StatusBadge(
                        label: user?.role.label ?? 'Community Member',
                        color: AssetraPalette.goldBright,
                        icon: Icons.verified_user_rounded,
                      ),
                      const Spacer(),
                      const Icon(
                        Icons.eco_rounded,
                        color: AssetraPalette.mint,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Hello, ${user?.name ?? 'Neighbor'}',
                    style: const TextStyle(
                      color: AssetraPalette.ivory,
                      fontSize: 23,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Track shared neighborhood assets, coordinate community requests, and steward local resources together.',
                    style: TextStyle(
                      color: AssetraPalette.mint,
                      fontSize: 13.5,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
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

          const SizedBox(height: 18),

          // Accurate live database metrics (0 when empty; never fabricated).
          AnimatedEntrance(
            delay: const Duration(milliseconds: 90),
            child: Row(
              children: [
                Expanded(
                  child: _DashboardStatCard(
                    icon: Icons.inventory_2_rounded,
                    label: 'Registered Assets',
                    value: '${assets.length}',
                    subtitle: '$availableAssets available',
                    accent: AssetraPalette.forestPrimary,
                    isDark: isDark,
                    onTap: () => context.go('/assets'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _DashboardStatCard(
                    icon: Icons.support_agent_rounded,
                    label: 'Community Needs',
                    value: '${needs.length}',
                    subtitle: '$openNeeds open',
                    accent: AssetraPalette.gold,
                    isDark: isDark,
                    onTap: () => context.push('/needs'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          AnimatedEntrance(
            delay: const Duration(milliseconds: 130),
            child: Row(
              children: [
                Expanded(
                  child: _DashboardStatCard(
                    icon: Icons.volunteer_activism_rounded,
                    label: 'Volunteers',
                    value: '${volunteers.length}',
                    subtitle: 'Enrolled helpers',
                    accent: AssetraPalette.sage,
                    isDark: isDark,
                    onTap: () => context.push('/volunteers'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _DashboardStatCard(
                    icon: Icons.event_available_rounded,
                    label: 'Activities',
                    value: '${activities.length}',
                    subtitle: 'Community drives',
                    accent: AssetraPalette.forestMid,
                    isDark: isDark,
                    onTap: () => context.push('/activities'),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          Text(
            'Quick Actions',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 10),
          AnimatedEntrance(
            delay: const Duration(milliseconds: 160),
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _QuickActionChip(
                  icon: Icons.map_rounded,
                  label: 'Community Map',
                  onTap: () => context.go('/map'),
                ),
                _QuickActionChip(
                  icon: Icons.report_problem_outlined,
                  label: 'Submit Need',
                  onTap: () => context.push('/needs'),
                ),
                _QuickActionChip(
                  icon: Icons.menu_book_rounded,
                  label: 'Learning Centre',
                  onTap: () => context.push('/learning'),
                ),
                _QuickActionChip(
                  icon: Icons.calculate_rounded,
                  label: 'Rainwater Estimator',
                  onTap: () => context.push('/learning?tab=1'),
                ),
                _QuickActionChip(
                  icon: Icons.bar_chart_rounded,
                  label: 'Reports',
                  onTap: () => context.push('/reports'),
                ),
                if (user?.isAdmin == true)
                  _QuickActionChip(
                    icon: Icons.admin_panel_settings_rounded,
                    label: 'Admin Panel',
                    onTap: () => context.push('/admin'),
                  ),
              ],
            ),
          ),

          const SizedBox(height: 22),

          Row(
            children: [
              Expanded(
                child: Text(
                  'Recent Community Activity',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              if (activities.isNotEmpty)
                TextButton(
                  onPressed: () => context.push('/activities'),
                  child: const Text('See all'),
                ),
            ],
          ),
          const SizedBox(height: 8),

          if (activities.isEmpty && assets.isEmpty && needs.isEmpty)
            EmptyStateCard(
              icon: Icons.explore_outlined,
              title: 'Your community register is ready',
              message:
                  'Register your first community asset, submit a local need, or schedule an activity—live records will appear here immediately.',
              actionLabel: 'Register First Asset',
              onAction: () => context.push('/assets/new'),
            )
          else ...[
            if (assets.isNotEmpty)
              Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: AssetraPalette.mint,
                    child: Icon(
                      Icons.inventory_2_rounded,
                      color: AssetraPalette.forestPrimary,
                    ),
                  ),
                  title: Text(
                    assets.first.name,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    '${assets.first.category.label} · ${assets.first.locationName}',
                  ),
                  trailing: StatusBadge(
                    label: assets.first.availability.label,
                    color: AssetraPalette.forestPrimary,
                  ),
                  onTap: () => context.push('/assets/${assets.first.id}'),
                ),
              ),
            if (activities.isNotEmpty) ...[
              const SizedBox(height: 10),
              Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: AssetraPalette.goldSoft,
                    child: Icon(
                      Icons.event_available_rounded,
                      color: AssetraPalette.forestDeep,
                    ),
                  ),
                  title: Text(
                    activities.first.title,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    '${activities.first.locationName} · ${activities.first.participantIds.length} joined',
                  ),
                  onTap: () => context.push('/activities'),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _DashboardStatCard extends StatelessWidget {
  const _DashboardStatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.subtitle,
    required this.accent,
    required this.isDark,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final String subtitle;
  final Color accent;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: isDark ? 0.22 : 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 20, color: accent),
              ),
              const SizedBox(height: 12),
              Text(
                value,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickActionChip extends StatelessWidget {
  const _QuickActionChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      avatar: Icon(icon, size: 17, color: AssetraPalette.forestPrimary),
      label: Text(label),
      onPressed: onTap,
    );
  }
}
