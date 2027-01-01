import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../activities/presentation/providers/activity_provider.dart';
import '../../../assets/domain/entities/community_asset.dart';
import '../../../assets/presentation/providers/asset_provider.dart';
import '../../../needs/domain/entities/community_need.dart';
import '../../../needs/presentation/providers/need_provider.dart';
import '../../../volunteers/presentation/providers/volunteer_provider.dart';

/// Reports & Analytics screen computing all charts directly from live
/// Asset, Need, Volunteer, and Activity repositories (zero invented figures).
class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final assets = ref.watch(assetControllerProvider).assets;
    final needs = ref.watch(needControllerProvider);
    final volunteers = ref.watch(volunteerControllerProvider);
    final activities = ref.watch(activityControllerProvider);

    final totalParticipants = activities.fold<int>(
      0,
      (sum, act) => sum + act.participantIds.length,
    );

    final categoryCounts = {
      for (final c in AssetCategory.values)
        c.label: assets.where((a) => a.category == c).length,
    };

    final availabilityCounts = {
      for (final av in AssetAvailability.values)
        av.label: assets.where((a) => a.availability == av).length,
    };

    final needStatusCounts = {
      for (final st in NeedStatus.values)
        st.label: needs.where((n) => n.status == st).length,
    };

    final conditionCounts = {
      for (final cond in AssetCondition.values)
        cond.label: assets.where((a) => a.condition == cond).length,
    };

    final needPriorityCounts = {
      for (final p in NeedPriority.values)
        p.label: needs.where((n) => n.priority == p).length,
    };

    final volunteerAvailabilityCounts = {
      'Available Now': volunteers.where((v) => v.isAvailableNow).length,
      'Busy / Scheduled': volunteers.where((v) => !v.isAvailableNow).length,
    };

    final activityStatusCounts = {
      'Upcoming': activities.where((a) => !a.isCompleted).length,
      'Completed': activities.where((a) => a.isCompleted).length,
    };

    return Scaffold(
      appBar: AppBar(title: const Text('Reports & Analytics')),
      body: SafeArea(
        child: ListView(
          padding: AppSpacing.screenPadding,
          children: [
            Card(
              child: Padding(
                padding: AppSpacing.cardPadding,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.insights_rounded, color: AssetraPalette.gold),
                        AppSpacing.hSm,
                        Expanded(
                          child: AssetraSectionHeader(
                            title: 'Live Database Totals',
                            subtitle: 'Calculated directly from local & synced records',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: _SummaryBox(
                            label: 'Registered Assets',
                            value: '${assets.length}',
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _SummaryBox(
                            label: 'Community Needs',
                            value: '${needs.length}',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _SummaryBox(
                            label: 'Volunteers',
                            value: '${volunteers.length}',
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _SummaryBox(
                            label: 'Activity Sign-ups',
                            value: '$totalParticipants',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            _BarChartCard(
              title: 'Assets by Category',
              emptyMessage: 'Register community assets to visualize category distribution.',
              data: categoryCounts,
              barColor: AssetraPalette.forestPrimary,
              onHeaderTap: () => context.go('/assets'),
            ),
            const SizedBox(height: 14),
            _BarChartCard(
              title: 'Asset Availability Breakdown',
              emptyMessage: 'Availability metrics update automatically as assets are added.',
              data: availabilityCounts,
              barColor: AssetraPalette.gold,
              onHeaderTap: () => context.go('/assets'),
            ),
            const SizedBox(height: 14),
            _BarChartCard(
              title: 'Assets by Condition',
              emptyMessage: 'Condition grading metrics appear once assets are registered.',
              data: conditionCounts,
              barColor: AssetraPalette.infoTeal,
              onHeaderTap: () => context.go('/assets'),
            ),
            const SizedBox(height: 14),
            _BarChartCard(
              title: 'Community Requests by Status',
              emptyMessage: 'Submit community needs to track open vs resolved progress.',
              data: needStatusCounts,
              barColor: AssetraPalette.sage,
              onHeaderTap: () => context.push('/needs'),
            ),
            const SizedBox(height: 14),
            _BarChartCard(
              title: 'Community Requests by Priority',
              emptyMessage: 'Priority charts update automatically as resident needs arrive.',
              data: needPriorityCounts,
              barColor: AssetraPalette.warningAmber,
              onHeaderTap: () => context.push('/needs'),
            ),
            const SizedBox(height: 14),
            _BarChartCard(
              title: 'Volunteer Availability',
              emptyMessage: 'Enrolled volunteers appear here with current readiness counts.',
              data: volunteerAvailabilityCounts,
              barColor: AssetraPalette.forestMid,
              onHeaderTap: () => context.push('/volunteers'),
            ),
            const SizedBox(height: 14),
            _BarChartCard(
              title: 'Community Activities Status',
              emptyMessage: 'Create neighborhood drives to track upcoming vs completed events.',
              data: activityStatusCounts,
              barColor: AssetraPalette.forestPrimary,
              onHeaderTap: () => context.go('/activities'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryBox extends StatelessWidget {
  const _SummaryBox({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final brand = context.assetraColors;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: brand.subtleSurface,
        borderRadius: AppRadius.mdBorder,
        border: Border.all(color: brand.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: brand.accentGreen,
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _BarChartCard extends StatelessWidget {
  const _BarChartCard({
    required this.title,
    required this.emptyMessage,
    required this.data,
    required this.barColor,
    this.onHeaderTap,
  });

  final String title;
  final String emptyMessage;
  final Map<String, int> data;
  final Color barColor;
  final VoidCallback? onHeaderTap;

  @override
  Widget build(BuildContext context) {
    final brand = context.assetraColors;
    final total = data.values.fold<int>(0, (sum, v) => sum + v);
    final maxVal = data.values.fold<int>(0, (m, v) => v > m ? v : m);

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
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                ),
                StatusBadge(label: 'Total: $total', color: barColor),
                if (onHeaderTap != null) ...[
                  const SizedBox(width: 4),
                  IconButton(
                    tooltip: 'Open module',
                    visualDensity: VisualDensity.compact,
                    onPressed: onHeaderTap,
                    icon: Icon(
                      Icons.open_in_new_rounded,
                      size: 17,
                      color: brand.mutedText,
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 14),
            if (total == 0)
              Text(emptyMessage, style: Theme.of(context).textTheme.bodySmall)
            else
              for (final entry in data.entries) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              entry.key,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          Text(
                            '${entry.value} (${((entry.value / total) * 100).round()}%)',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 12.5,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      ClipRRect(
                        borderRadius: AppRadius.pillBorder,
                        child: LinearProgressIndicator(
                          minHeight: 8,
                          value: maxVal == 0 ? 0 : entry.value / maxVal,
                          backgroundColor: brand.subtleSurface,
                          valueColor: AlwaysStoppedAnimation<Color>(barColor),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
          ],
        ),
      ),
    );
  }
}
