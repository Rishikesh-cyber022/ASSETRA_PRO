import 'package:flutter/material.dart';

import '../models/calculation_entry.dart';
import '../theme/app_theme.dart';
import '../utils/harvest_calculator.dart';
import '../widgets/animated_entrance.dart';

/// Saved calculation archive screen preserving empty-state feedback and adding
/// rounded site cards, deletion, and clear-all management.
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({
    super.key,
    this.history = const [],
    this.onDeleteEntry,
    this.onClearAll,
    this.onGoToCalculator,
    this.header,
  });

  final List<CalculationEntry> history;
  final Future<void> Function(String id)? onDeleteEntry;
  final Future<void> Function()? onClearAll;
  final VoidCallback? onGoToCalculator;
  final Widget? header;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = Theme.of(context).colorScheme;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        children: [
          if (header != null) ...[
            header!,
            const SizedBox(height: 18),
          ] else ...[
            Text(
              'History',
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 16),
          ],
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 280),
            child: history.isEmpty
                ? _EmptyHistoryCard(
                    key: const ValueKey('empty-history'),
                    isDark: isDark,
                    onGoToCalculator: onGoToCalculator,
                  )
                : Column(
                    key: ValueKey('history-list-${history.length}'),
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Text(
                            '${history.length} saved ${history.length == 1 ? 'assessment' : 'assessments'}',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                          const Spacer(),
                          if (onClearAll != null)
                            TextButton.icon(
                              onPressed: () => _confirmClearAll(context),
                              icon: const Icon(Icons.delete_sweep_rounded, size: 18),
                              label: const Text('Clear all'),
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      for (var i = 0; i < history.length; i++) ...[
                        AnimatedEntrance(
                          delay: Duration(milliseconds: 45 * i.clamp(0, 6)),
                          child: _HistoryEntryCard(
                            entry: history[i],
                            isDark: isDark,
                            colors: colors,
                            onDelete: onDeleteEntry == null
                                ? null
                                : () => onDeleteEntry!(history[i].id),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmClearAll(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: const Text('Clear saved history?'),
          content: const Text(
            'This removes all locally stored site assessments from this device.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Clear all'),
            ),
          ],
        );
      },
    );
    if (confirmed == true && onClearAll != null) {
      await onClearAll!();
    }
  }
}

class _EmptyHistoryCard extends StatelessWidget {
  const _EmptyHistoryCard({
    super.key,
    required this.isDark,
    this.onGoToCalculator,
  });

  final bool isDark;
  final VoidCallback? onGoToCalculator;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 34),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDark ? AssetraPalette.darkSurface : AssetraPalette.sageMist,
                border: Border.all(
                  color: AssetraPalette.gold.withValues(alpha: 0.45),
                ),
              ),
              child: const Icon(
                Icons.history_toggle_off_rounded,
                size: 38,
                color: AssetraPalette.gold,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'No saved calculations',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Run an assessment in the Calculator tab and save your site yield to track storage recommendations over time.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                    height: 1.45,
                  ),
            ),
            if (onGoToCalculator != null) ...[
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: onGoToCalculator,
                icon: const Icon(
                  Icons.calculate_rounded,
                  color: AssetraPalette.goldBright,
                ),
                label: const Text('Open Calculator'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _HistoryEntryCard extends StatelessWidget {
  const _HistoryEntryCard({
    required this.entry,
    required this.isDark,
    required this.colors,
    this.onDelete,
  });

  final CalculationEntry entry;
  final bool isDark;
  final ColorScheme colors;
  final VoidCallback? onDelete;

  String _formatDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AssetraPalette.forestMid.withValues(alpha: 0.45)
                        : AssetraPalette.sageMist,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.location_on_rounded,
                    color: AssetraPalette.gold,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        entry.siteName,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${entry.locationName} · ${_formatDate(entry.createdAt)}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                      ),
                    ],
                  ),
                ),
                if (onDelete != null)
                  IconButton(
                    tooltip: 'Remove entry',
                    onPressed: onDelete,
                    icon: Icon(
                      Icons.delete_outline_rounded,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _InfoBadge(
                  icon: Icons.water_drop_rounded,
                  label: '${HarvestCalculator.formatLiters(entry.annualYieldLiters)}/yr',
                  highlight: true,
                  isDark: isDark,
                ),
                _InfoBadge(
                  icon: Icons.propane_tank_rounded,
                  label:
                      'Tank ${HarvestCalculator.formatLiters(entry.recommendedTankLiters.toDouble())}',
                  isDark: isDark,
                ),
                _InfoBadge(
                  icon: Icons.layers_rounded,
                  label: '${entry.surfaceLabel} · ${entry.roofAreaSqM.round()} m²',
                  isDark: isDark,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoBadge extends StatelessWidget {
  const _InfoBadge({
    required this.icon,
    required this.label,
    required this.isDark,
    this.highlight = false,
  });

  final IconData icon;
  final String label;
  final bool isDark;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final bg = highlight
        ? (isDark
            ? AssetraPalette.gold.withValues(alpha: 0.20)
            : AssetraPalette.goldSoft)
        : (isDark ? AssetraPalette.darkSurface : AssetraPalette.ivoryWarm);
    final fg = highlight
        ? (isDark ? AssetraPalette.goldBright : AssetraPalette.forestDeep)
        : Theme.of(context).colorScheme.onSurface;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: highlight ? AssetraPalette.gold : fg),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}
