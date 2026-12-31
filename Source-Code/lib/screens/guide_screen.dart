import 'package:flutter/material.dart';

import '../core/app_constants.dart';
import '../theme/app_theme.dart';
import '../utils/harvest_calculator.dart';
import '../widgets/animated_entrance.dart';

/// Water harvesting tips and site conservation reference guide.
class GuideScreen extends StatefulWidget {
  const GuideScreen({super.key, this.header});

  final Widget? header;

  @override
  State<GuideScreen> createState() => _GuideScreenState();
}

class _GuideScreenState extends State<GuideScreen> {
  String _selectedCategory = 'All';
  String? _expandedId = AppConstants.guideTips.first.id;

  static const _categories = [
    'All',
    'Roof & Gutter',
    'Filtration',
    'Storage',
    'Eco-Value',
  ];

  IconData _resolveIcon(String key) {
    return switch (key) {
      'roof' => Icons.roofing_rounded,
      'filter' => Icons.filter_alt_rounded,
      'storage' => Icons.propane_tank_rounded,
      _ => Icons.eco_rounded,
    };
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = Theme.of(context).colorScheme;
    final filteredTips = _selectedCategory == 'All'
        ? AppConstants.guideTips
        : AppConstants.guideTips
            .where((tip) => tip.category == _selectedCategory)
            .toList();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        children: [
          if (widget.header != null) ...[
            widget.header!,
            const SizedBox(height: 18),
          ] else ...[
            Text(
              'Water guide',
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 14),
          ],

          // Header banner preserving "Harvesting tips".
          AnimatedEntrance(
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: isDark ? AssetraPalette.darkCard : AssetraPalette.sageMist,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: isDark
                      ? AssetraPalette.darkBorder
                      : AssetraPalette.sageBorder,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AssetraPalette.forestPrimary,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.menu_book_rounded,
                      color: AssetraPalette.goldBright,
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Harvesting tips',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Practical engineering guidance for cleaner capture and resilient storage.',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: colors.onSurfaceVariant,
                                height: 1.35,
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Category filter bar.
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _categories.map((category) {
                final selected = category == _selectedCategory;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(category),
                    selected: selected,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _selectedCategory = category),
                  ),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 14),

          for (var i = 0; i < filteredTips.length; i++) ...[
            AnimatedEntrance(
              delay: Duration(milliseconds: 50 * i),
              child: _GuideTipCard(
                tip: filteredTips[i],
                icon: _resolveIcon(filteredTips[i].iconKey),
                expanded: _expandedId == filteredTips[i].id,
                isDark: isDark,
                onTap: () => setState(() {
                  _expandedId = _expandedId == filteredTips[i].id
                      ? null
                      : filteredTips[i].id;
                }),
              ),
            ),
            const SizedBox(height: 12),
          ],

          const SizedBox(height: 8),

          // Runoff coefficient reference table.
          AnimatedEntrance(
            delay: const Duration(milliseconds: 180),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.analytics_rounded,
                          color: AssetraPalette.gold,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Runoff Coefficient Reference',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    for (final preset in HarvestCalculator.surfacePresets) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    preset.label,
                                    style: const TextStyle(fontWeight: FontWeight.w700),
                                  ),
                                  Text(
                                    preset.subtitle,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(color: colors.onSurfaceVariant),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? AssetraPalette.gold.withValues(alpha: 0.22)
                                    : AssetraPalette.goldSoft,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                preset.coefficient.toStringAsFixed(2),
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: isDark
                                      ? AssetraPalette.goldBright
                                      : AssetraPalette.forestDeep,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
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

class _GuideTipCard extends StatelessWidget {
  const _GuideTipCard({
    required this.tip,
    required this.icon,
    required this.expanded,
    required this.isDark,
    required this.onTap,
  });

  final GuideTipData tip;
  final IconData icon;
  final bool expanded;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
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
                    child: Icon(
                      icon,
                      color: isDark
                          ? AssetraPalette.goldBright
                          : AssetraPalette.forestPrimary,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tip.title,
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          tip.category,
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: AssetraPalette.sage,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AssetraPalette.gold.withValues(alpha: 0.22)
                          : AssetraPalette.goldSoft,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      tip.metricBadge,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? AssetraPalette.goldBright
                            : AssetraPalette.forestDeep,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  AnimatedRotation(
                    turns: expanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 220),
                    child: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                tip.summary,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                      height: 1.4,
                    ),
              ),
              AnimatedCrossFade(
                duration: const Duration(milliseconds: 220),
                crossFadeState: expanded
                    ? CrossFadeState.showSecond
                    : CrossFadeState.showFirst,
                firstChild: const SizedBox.shrink(),
                secondChild: Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AssetraPalette.darkSurface
                          : AssetraPalette.ivoryWarm,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      tip.details,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            height: 1.5,
                          ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
