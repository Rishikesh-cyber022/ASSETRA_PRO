import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../../models/calculation_entry.dart';
import '../../../../utils/harvest_calculator.dart';
import '../../../../widgets/animated_entrance.dart';
import '../providers/calculator_history_provider.dart';

/// Learning & Guidance Centre combining searchable community guides with the
/// preserved Rainwater / Eco-Asset Estimator & saved calculation history.
class LearningCenterScreen extends ConsumerStatefulWidget {
  const LearningCenterScreen({
    super.key,
    this.header,
    this.initialSegment = 0,
  });

  final Widget? header;
  final int initialSegment;

  @override
  ConsumerState<LearningCenterScreen> createState() => _LearningCenterScreenState();
}

class _LearningCenterScreenState extends ConsumerState<LearningCenterScreen> {
  late int _segment;
  final _guideSearchCtrl = TextEditingController();
  String _selectedCategory = 'All';
  String? _expandedArticleId = AppConstants.learningArticles.first.id;
  final Set<String> _bookmarkedIds = <String>{};
  bool _onlyBookmarked = false;

  // Preserved calculator inputs
  final _calcFormKey = GlobalKey<FormState>();
  final _siteCtrl = TextEditingController(text: 'Community Hall Roof');
  final _locCtrl = TextEditingController(text: 'Ward 1');
  final _areaCtrl = TextEditingController(text: '140');
  final _rainCtrl = TextEditingController(text: '920');
  SurfacePreset _surface = HarvestCalculator.surfacePresets[1];
  double _efficiency = 85;

  @override
  void initState() {
    super.initState();
    _segment = widget.initialSegment;
  }

  @override
  void dispose() {
    _guideSearchCtrl.dispose();
    _siteCtrl.dispose();
    _locCtrl.dispose();
    _areaCtrl.dispose();
    _rainCtrl.dispose();
    super.dispose();
  }

  IconData _articleIcon(String key) {
    return switch (key) {
      'asset' => Icons.inventory_2_rounded,
      'water' => Icons.water_drop_rounded,
      'volunteer' => Icons.volunteer_activism_rounded,
      _ => Icons.cloud_sync_rounded,
    };
  }

  @override
  Widget build(BuildContext context) {
    final history = ref.watch(calculatorHistoryProvider);

    return Scaffold(
      appBar: widget.header == null
          ? AppBar(title: const Text('Learning & Guidance Centre'))
          : null,
      body: SafeArea(
        child: ListView(
          padding: AppSpacing.screenPadding,
          children: [
            if (widget.header != null) ...[
              widget.header!,
              AppSpacing.vLg,
            ],
            const AssetraSectionHeader(
              title: 'Learning & Guidance Centre',
              subtitle:
                  'Community playbooks, water harvesting tips, and eco-asset estimator',
            ),
            AppSpacing.vMd,
            SegmentedButton<int>(
              segments: const [
                ButtonSegment(
                  value: 0,
                  label: Text('Guides'),
                  icon: Icon(Icons.menu_book_rounded),
                ),
                ButtonSegment(
                  value: 1,
                  label: Text('Estimator'),
                  icon: Icon(Icons.calculate_rounded),
                ),
                ButtonSegment(
                  value: 2,
                  label: Text('Saved'),
                  icon: Icon(Icons.history_rounded),
                ),
              ],
              selected: {_segment},
              onSelectionChanged: (sel) => setState(() => _segment = sel.first),
            ),
            const SizedBox(height: 16),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 240),
              child: switch (_segment) {
                0 => _buildGuidesTab(),
                1 => _buildCalculatorTab(),
                _ => _buildHistoryTab(history),
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGuidesTab() {
    final brand = context.assetraColors;
    final query = _guideSearchCtrl.text.trim().toLowerCase();
    final categories = [
      'All',
      ...AppConstants.learningArticles.map((a) => a.category).toSet(),
    ];

    final filtered = AppConstants.learningArticles.where((article) {
      if (_onlyBookmarked && !_bookmarkedIds.contains(article.id)) {
        return false;
      }
      if (_selectedCategory != 'All' && article.category != _selectedCategory) {
        return false;
      }
      if (query.isEmpty) return true;
      return article.title.toLowerCase().contains(query) ||
          article.summary.toLowerCase().contains(query) ||
          article.body.toLowerCase().contains(query);
    }).toList();

    return Column(
      key: const ValueKey('guides-tab'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: _guideSearchCtrl,
          builder: (context, value, _) {
            return TextField(
              controller: _guideSearchCtrl,
              onChanged: (_) => setState(() {}),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search guides, harvesting tips, or offline sync...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: value.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear guide search',
                        onPressed: () => setState(() => _guideSearchCtrl.clear()),
                        icon: const Icon(Icons.close_rounded),
                      ),
              ),
            );
          },
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  avatar: Icon(
                    Icons.bookmark_rounded,
                    size: 16,
                    color: _onlyBookmarked
                        ? AssetraPalette.goldBright
                        : AssetraPalette.gold,
                  ),
                  label: Text('Bookmarked (${_bookmarkedIds.length})'),
                  selected: _onlyBookmarked,
                  showCheckmark: false,
                  onSelected: (v) => setState(() => _onlyBookmarked = v),
                ),
              ),
              ...categories.map((cat) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(cat),
                    selected: _selectedCategory == cat,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _selectedCategory = cat),
                  ),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (filtered.isEmpty)
          EmptyStateCard(
            icon: Icons.menu_book_outlined,
            title: 'No matching learning resources',
            message: 'Clear your search query or choose another guide category.',
            actionLabel: 'Show All Guides',
            onAction: () => setState(() {
              _guideSearchCtrl.clear();
              _selectedCategory = 'All';
              _onlyBookmarked = false;
            }),
          )
        else
          for (var i = 0; i < filtered.length; i++) ...[
            AnimatedEntrance(
              delay: Duration(milliseconds: 40 * i),
              offsetY: 0,
              child: Card(
                child: InkWell(
                  borderRadius: BorderRadius.circular(22),
                  onTap: () => setState(() {
                    _expandedArticleId = _expandedArticleId == filtered[i].id
                        ? null
                        : filtered[i].id;
                  }),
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
                                color: brand.mintContainer,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(
                                _articleIcon(filtered[i].iconKey),
                                color: brand.accentGreen,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    filtered[i].title,
                                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                          fontWeight: FontWeight.w800,
                                        ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    filtered[i].category,
                                    style: Theme.of(context).textTheme.labelSmall,
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: _bookmarkedIds.contains(filtered[i].id)
                                  ? 'Remove bookmark'
                                  : 'Bookmark guide',
                              visualDensity: VisualDensity.compact,
                              onPressed: () {
                                setState(() {
                                  if (!_bookmarkedIds.remove(filtered[i].id)) {
                                    _bookmarkedIds.add(filtered[i].id);
                                  }
                                });
                              },
                              icon: Icon(
                                _bookmarkedIds.contains(filtered[i].id)
                                    ? Icons.bookmark_rounded
                                    : Icons.bookmark_outline_rounded,
                                color: AssetraPalette.gold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        StatusBadge(
                          label: filtered[i].badge,
                          color: AssetraPalette.gold,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          filtered[i].summary,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        if (_expandedArticleId == filtered[i].id) ...[
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: brand.subtleSurface,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Text(
                              filtered[i].body,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
      ],
    );
  }

  void _resetEstimatorInputs() {
    setState(() {
      _siteCtrl.text = 'Community Hall Roof';
      _locCtrl.text = 'Ward 1';
      _areaCtrl.text = '140';
      _rainCtrl.text = '920';
      _surface = HarvestCalculator.surfacePresets[1];
      _efficiency = 85;
    });
  }

  Widget _buildCalculatorTab() {
    final area = double.tryParse(_areaCtrl.text.trim()) ?? 0;
    final rain = double.tryParse(_rainCtrl.text.trim()) ?? 0;
    final estimate = HarvestCalculator.compute(
      roofAreaSqM: area,
      annualRainfallMm: rain,
      runoffCoefficient: _surface.coefficient,
      efficiencyPercent: _efficiency,
    );

    return Form(
      key: _calcFormKey,
      child: Column(
        key: const ValueKey('calculator-tab'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AssetraPalette.forestDeep, AssetraPalette.forestPrimary],
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: AssetraPalette.gold.withValues(alpha: 0.45),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  children: [
                    const Text(
                      'ESTIMATED ANNUAL RAINWATER POTENTIAL',
                      style: TextStyle(
                        color: AssetraPalette.goldBright,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                      ),
                    ),
                    StatusBadge(
                      label: 'Eco Score: ${estimate.ecoScorePercent}%',
                      color: AssetraPalette.goldBright,
                      icon: Icons.eco_rounded,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  HarvestCalculator.formatLiters(estimate.annualYieldLiters),
                  style: const TextStyle(
                    color: AssetraPalette.ivory,
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Monthly avg: ${HarvestCalculator.formatLiters(estimate.monthlyYieldLiters)}/mo · Tank: ${HarvestCalculator.formatLiters(estimate.recommendedTankLiters.toDouble())}',
                  style: const TextStyle(
                    color: AssetraPalette.mint,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${estimate.householdDaysSupply} days supply · ${_surface.subtitle}',
                  style: TextStyle(
                    color: AssetraPalette.ivory.withValues(alpha: 0.85),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.xs,
                    children: [
                      Text(
                        'Site Parameters',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      TextButton.icon(
                        onPressed: _resetEstimatorInputs,
                        icon: const Icon(Icons.refresh_rounded, size: 17),
                        label: const Text('Reset'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _siteCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Asset / Site Name',
                      prefixIcon: Icon(Icons.home_work_outlined),
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Enter site name' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _locCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Location / Ward',
                      prefixIcon: Icon(Icons.location_on_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _areaCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          onChanged: (_) => setState(() {}),
                          decoration: const InputDecoration(labelText: 'Roof Area (m²)'),
                          validator: (v) {
                            final d = double.tryParse(v?.trim() ?? '');
                            return (d == null || d <= 0) ? 'Invalid' : null;
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          controller: _rainCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          onChanged: (_) => setState(() {}),
                          decoration:
                              const InputDecoration(labelText: 'Rainfall (mm/yr)'),
                          validator: (v) {
                            final d = double.tryParse(v?.trim() ?? '');
                            return (d == null || d <= 0) ? 'Invalid' : null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: HarvestCalculator.surfacePresets.map((preset) {
                      return ChoiceChip(
                        label: Text(preset.label),
                        selected: preset.label == _surface.label,
                        showCheckmark: false,
                        onSelected: (_) => setState(() => _surface = preset),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Text('System Efficiency'),
                      const Spacer(),
                      Text(
                        '${_efficiency.round()}%',
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                  Slider(
                    value: _efficiency,
                    min: 50,
                    max: 98,
                    divisions: 48,
                    onChanged: (v) => setState(() => _efficiency = v),
                  ),
                  const SizedBox(height: 8),
                  FilledButton.icon(
                    onPressed: () async {
                      if (!_calcFormKey.currentState!.validate()) return;
                      final entry = CalculationEntry(
                        id: DateTime.now().microsecondsSinceEpoch.toString(),
                        siteName: _siteCtrl.text.trim(),
                        locationName: _locCtrl.text.trim(),
                        roofAreaSqM: area,
                        annualRainfallMm: rain,
                        runoffCoefficient: _surface.coefficient,
                        surfaceLabel: _surface.label,
                        efficiencyPercent: _efficiency,
                        annualYieldLiters: estimate.annualYieldLiters,
                        monthlyYieldLiters: estimate.monthlyYieldLiters,
                        recommendedTankLiters: estimate.recommendedTankLiters,
                        householdDaysSupply: estimate.householdDaysSupply,
                        createdAt: DateTime.now(),
                      );
                      await ref
                          .read(calculatorHistoryProvider.notifier)
                          .addEntry(entry);
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Saved estimate for ${entry.siteName}')),
                      );
                    },
                    icon: const Icon(
                      Icons.bookmark_add_rounded,
                      color: AssetraPalette.goldBright,
                    ),
                    label: const Text('Save Estimate to History'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _loadCalculationIntoEstimator(CalculationEntry entry) {
    final matchingSurface = HarvestCalculator.surfacePresets.firstWhere(
      (s) => s.label == entry.surfaceLabel,
      orElse: () => HarvestCalculator.surfacePresets[1],
    );
    setState(() {
      _siteCtrl.text = entry.siteName;
      _locCtrl.text = entry.locationName;
      _areaCtrl.text = entry.roofAreaSqM.toStringAsFixed(0);
      _rainCtrl.text = entry.annualRainfallMm.toStringAsFixed(0);
      _surface = matchingSurface;
      _efficiency = entry.efficiencyPercent.clamp(50, 98).toDouble();
      _segment = 1;
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('Loaded "${entry.siteName}" into Estimator')),
      );
  }

  Widget _buildHistoryTab(List<CalculationEntry> history) {
    final brand = context.assetraColors;
    if (history.isEmpty) {
      return EmptyStateCard(
        key: const ValueKey('history-empty'),
        icon: Icons.history_toggle_off_rounded,
        title: 'No saved calculations',
        message:
            'Run a rainwater capture estimate in the Estimator tab and save it for site planning.',
        actionLabel: 'Open Estimator',
        onAction: () => setState(() => _segment = 1),
      );
    }

    return Column(
      key: const ValueKey('history-list'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          children: [
            Text(
              '${history.length} saved assessments',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            TextButton(
              onPressed: () async {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (dialogContext) => AlertDialog(
                    shape: RoundedRectangleBorder(
                      borderRadius: AppRadius.xlBorder,
                    ),
                    title: const Text('Clear Saved Calculations?'),
                    content: const Text(
                      'Remove all saved rainwater estimates from local history?',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(dialogContext).pop(false),
                        child: const Text('Cancel'),
                      ),
                      FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: AssetraPalette.dangerCrimson,
                          foregroundColor: AssetraPalette.surfaceWhite,
                        ),
                        onPressed: () => Navigator.of(dialogContext).pop(true),
                        child: const Text('Clear All'),
                      ),
                    ],
                  ),
                );
                if (confirmed == true) {
                  await ref
                      .read(calculatorHistoryProvider.notifier)
                      .clearAll();
                }
              },
              child: const Text('Clear All'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        for (final entry in history) ...[
          Card(
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 8,
              ),
              leading: CircleAvatar(
                backgroundColor: brand.mintContainer,
                child: Icon(
                  Icons.water_drop_rounded,
                  color: brand.accentGreen,
                ),
              ),
              title: Text(
                entry.siteName,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(
                '${entry.locationName} · ${entry.surfaceLabel} · ${HarvestCalculator.formatLiters(entry.annualYieldLiters)}/yr · Tank ${HarvestCalculator.formatLiters(entry.recommendedTankLiters.toDouble())}',
              ),
              onTap: () => _loadCalculationIntoEstimator(entry),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'Load into Estimator',
                    icon: Icon(
                      Icons.play_arrow_rounded,
                      color: brand.accentGreen,
                    ),
                    onPressed: () => _loadCalculationIntoEstimator(entry),
                  ),
                  IconButton(
                    tooltip: 'Remove saved entry',
                    icon: const Icon(Icons.delete_outline_rounded),
                    onPressed: () => ref
                        .read(calculatorHistoryProvider.notifier)
                        .removeEntry(entry.id),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}
