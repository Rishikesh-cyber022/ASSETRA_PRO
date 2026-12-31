import 'package:flutter/material.dart';

import '../models/calculation_entry.dart';
import '../theme/app_theme.dart';
import '../utils/harvest_calculator.dart';
import '../widgets/animated_entrance.dart';

/// Home dashboard preserving the primary calculation trigger alongside
/// Assetra KPI summaries, rounded cards, and quick navigation shortcuts.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.onCalculate,
    this.onOpenHistory,
    this.onOpenGuide,
    this.history = const [],
    this.header,
  });

  final VoidCallback onCalculate;
  final VoidCallback? onOpenHistory;
  final VoidCallback? onOpenGuide;
  final List<CalculationEntry> history;
  final Widget? header;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = Theme.of(context).colorScheme;
    final latest = history.isNotEmpty ? history.first : null;
    final totalAnnual = history.fold<double>(0, (sum, e) => sum + e.annualYieldLiters);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        children: [
          if (header != null) ...[
            AnimatedEntrance(child: header!),
            const SizedBox(height: 18),
          ] else ...[
            Text(
              'Assetra',
              style: Theme.of(context)
                  .textTheme
                  .headlineMedium
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            Text(
              'Collection planner',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 18),
          ],

          // Hero planning card in Forest Green + Sage + Gold accents.
          AnimatedEntrance(
            delay: const Duration(milliseconds: 60),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AssetraPalette.forestDeep,
                    AssetraPalette.forestPrimary,
                    AssetraPalette.forestMid,
                  ],
                ),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(
                  color: AssetraPalette.gold.withValues(alpha: 0.35),
                ),
                boxShadow: [
                  BoxShadow(
                    color: AssetraPalette.forestDeep.withValues(alpha: 0.22),
                    blurRadius: 24,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AssetraPalette.gold.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: AssetraPalette.goldBright.withValues(alpha: 0.45),
                          ),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.auto_awesome_rounded,
                              size: 14,
                              color: AssetraPalette.goldBright,
                            ),
                            SizedBox(width: 6),
                            Text(
                              'READY TO PLAN?',
                              style: TextStyle(
                                color: AssetraPalette.goldBright,
                                fontWeight: FontWeight.w800,
                                fontSize: 11,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      Icon(
                        Icons.water_drop_rounded,
                        color: AssetraPalette.sageMist.withValues(alpha: 0.85),
                        size: 24,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Estimate your rainwater potential',
                    style: TextStyle(
                      color: AssetraPalette.ivory,
                      fontSize: 23,
                      height: 1.2,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Measure rooftop capture, size your buffer storage tank, and track conservation assets across every site.',
                    style: TextStyle(
                      color: AssetraPalette.sageMist,
                      fontSize: 13.5,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: onCalculate,
                    style: FilledButton.styleFrom(
                      backgroundColor: AssetraPalette.ivoryCard,
                      foregroundColor: AssetraPalette.forestDeep,
                      minimumSize: const Size(0, 48),
                    ),
                    icon: const Icon(
                      Icons.calculate_rounded,
                      color: AssetraPalette.gold,
                    ),
                    label: const Text('Start calculation'),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // KPI Snapshot Grid.
          AnimatedEntrance(
            delay: const Duration(milliseconds: 120),
            child: Row(
              children: [
                Expanded(
                  child: _MetricTile(
                    icon: Icons.water_rounded,
                    label: 'Total Potential',
                    value: history.isEmpty
                        ? '0 L'
                        : HarvestCalculator.formatLiters(totalAnnual),
                    accent: AssetraPalette.forestMid,
                    isDark: isDark,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _MetricTile(
                    icon: Icons.propane_tank_rounded,
                    label: 'Recommended Tank',
                    value: latest == null
                        ? '--'
                        : HarvestCalculator.formatLiters(
                            latest.recommendedTankLiters.toDouble(),
                          ),
                    accent: AssetraPalette.gold,
                    isDark: isDark,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          AnimatedEntrance(
            delay: const Duration(milliseconds: 160),
            child: Row(
              children: [
                Expanded(
                  child: _MetricTile(
                    icon: Icons.location_on_rounded,
                    label: 'Saved Sites',
                    value: '${history.length}',
                    accent: AssetraPalette.sage,
                    isDark: isDark,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _MetricTile(
                    icon: Icons.eco_rounded,
                    label: 'Supply Buffer',
                    value: latest == null ? '--' : '${latest.householdDaysSupply} days',
                    accent: AssetraPalette.gold,
                    isDark: isDark,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),

          // Latest site or starter action card.
          AnimatedEntrance(
            delay: const Duration(milliseconds: 210),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: latest == null
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? AssetraPalette.darkSurface
                                      : AssetraPalette.sageMist,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: const Icon(
                                  Icons.tips_and_updates_rounded,
                                  color: AssetraPalette.gold,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'Begin your first site assessment',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w800),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Add your roof area, surface material, and local rainfall to generate tailored tank recommendations and save sites to History.',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: colors.onSurfaceVariant,
                                  height: 1.45,
                                ),
                          ),
                          const SizedBox(height: 16),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: [
                              OutlinedButton.icon(
                                onPressed: onCalculate,
                                icon: const Icon(Icons.add_chart_rounded),
                                label: const Text('New Estimate'),
                              ),
                              if (onOpenGuide != null)
                                OutlinedButton.icon(
                                  onPressed: onOpenGuide,
                                  icon: const Icon(Icons.menu_book_rounded),
                                  label: const Text('Harvesting Guide'),
                                ),
                            ],
                          ),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.location_on_rounded,
                                color: AssetraPalette.gold,
                                size: 22,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Latest Site · ${latest.siteName}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w800),
                                ),
                              ),
                              if (onOpenHistory != null)
                                TextButton(
                                  onPressed: onOpenHistory,
                                  child: const Text('View all'),
                                ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${latest.locationName} · ${latest.surfaceLabel} (${latest.roofAreaSqM.round()} m²)',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              _TagChip(
                                label:
                                    '${HarvestCalculator.formatLiters(latest.annualYieldLiters)} / yr',
                                isDark: isDark,
                              ),
                              const SizedBox(width: 8),
                              _TagChip(
                                label:
                                    'Tank ${HarvestCalculator.formatLiters(latest.recommendedTankLiters.toDouble())}',
                                isDark: isDark,
                              ),
                            ],
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.accent,
    required this.isDark,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color accent;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Card(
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
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                  ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TagChip extends StatelessWidget {
  const _TagChip({required this.label, required this.isDark});

  final String label;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isDark ? AssetraPalette.darkSurface : AssetraPalette.sageMist,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}
