import 'package:flutter/material.dart';

import '../models/calculation_entry.dart';
import '../theme/app_theme.dart';
import '../utils/harvest_calculator.dart';
import '../widgets/animated_entrance.dart';

/// Interactive rainwater harvesting & site asset calculator screen.
class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({
    super.key,
    this.onSaveEntry,
    this.header,
  });

  final Future<void> Function(CalculationEntry entry)? onSaveEntry;
  final Widget? header;

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _siteController = TextEditingController(text: 'Main Residence');
  final _locationController = TextEditingController(text: 'Green Valley Plot');
  final _areaController = TextEditingController(text: '140');
  final _rainfallController = TextEditingController(text: '920');

  SurfacePreset _selectedSurface = HarvestCalculator.surfacePresets[1];
  double _efficiencyPercent = 85;
  bool _saving = false;

  @override
  void dispose() {
    _siteController.dispose();
    _locationController.dispose();
    _areaController.dispose();
    _rainfallController.dispose();
    super.dispose();
  }

  double get _parsedArea => double.tryParse(_areaController.text.trim()) ?? 0;
  double get _parsedRainfall => double.tryParse(_rainfallController.text.trim()) ?? 0;

  HarvestEstimate get _liveEstimate => HarvestCalculator.compute(
        roofAreaSqM: _parsedArea,
        annualRainfallMm: _parsedRainfall,
        runoffCoefficient: _selectedSurface.coefficient,
        efficiencyPercent: _efficiencyPercent,
      );

  Future<void> _saveCalculation() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final estimate = _liveEstimate;
      final entry = CalculationEntry(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        siteName: _siteController.text.trim().isEmpty
            ? 'Property Site'
            : _siteController.text.trim(),
        locationName: _locationController.text.trim().isEmpty
            ? 'Local Plot'
            : _locationController.text.trim(),
        roofAreaSqM: _parsedArea,
        annualRainfallMm: _parsedRainfall,
        runoffCoefficient: _selectedSurface.coefficient,
        surfaceLabel: _selectedSurface.label,
        efficiencyPercent: _efficiencyPercent,
        annualYieldLiters: estimate.annualYieldLiters,
        monthlyYieldLiters: estimate.monthlyYieldLiters,
        recommendedTankLiters: estimate.recommendedTankLiters,
        householdDaysSupply: estimate.householdDaysSupply,
        createdAt: DateTime.now(),
      );

      if (widget.onSaveEntry != null) {
        await widget.onSaveEntry!(entry);
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Saved "${entry.siteName}" (${HarvestCalculator.formatLiters(entry.annualYieldLiters)}/yr)',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final estimate = _liveEstimate;

    return SafeArea(
      child: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
          children: [
            if (widget.header != null) ...[
              widget.header!,
              const SizedBox(height: 18),
            ] else ...[
              Text(
                'Rainwater calculator',
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 16),
            ],

            // Animated live estimate banner.
            AnimatedEntrance(
              child: Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AssetraPalette.forestDeep,
                      AssetraPalette.forestPrimary,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(
                    color: AssetraPalette.gold.withValues(alpha: 0.45),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.water_drop_rounded,
                          color: AssetraPalette.goldBright,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'ESTIMATED ANNUAL HARVEST',
                          style: TextStyle(
                            color: AssetraPalette.goldBright,
                            fontWeight: FontWeight.w800,
                            fontSize: 11,
                            letterSpacing: 0.9,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AssetraPalette.forestMid,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '${estimate.ecoScorePercent}% yield factor',
                            style: const TextStyle(
                              color: AssetraPalette.ivory,
                              fontWeight: FontWeight.w700,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 240),
                      child: Text(
                        HarvestCalculator.formatLiters(estimate.annualYieldLiters),
                        key: ValueKey(estimate.annualYieldLiters.round()),
                        style: const TextStyle(
                          color: AssetraPalette.ivory,
                          fontSize: 34,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.6,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: _ResultPill(
                            label: 'Monthly Avg',
                            value: HarvestCalculator.formatLiters(
                              estimate.monthlyYieldLiters,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _ResultPill(
                            label: 'Tank Size',
                            value: HarvestCalculator.formatLiters(
                              estimate.recommendedTankLiters.toDouble(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _ResultPill(
                            label: 'Days Supply',
                            value: '${estimate.householdDaysSupply} d',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 18),

            // Site & location card.
            AnimatedEntrance(
              delay: const Duration(milliseconds: 70),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Site & Location',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _siteController,
                        decoration: const InputDecoration(
                          labelText: 'Property / Asset Name',
                          prefixIcon: Icon(Icons.home_work_rounded),
                        ),
                        validator: (value) => (value == null || value.trim().isEmpty)
                            ? 'Enter a site name'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _locationController,
                        decoration: const InputDecoration(
                          labelText: 'Location / Region',
                          prefixIcon: Icon(Icons.location_on_rounded),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 14),

            // Catchment dimensions & surface card.
            AnimatedEntrance(
              delay: const Duration(milliseconds: 120),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Catchment Parameters',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _areaController,
                              keyboardType: const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              onChanged: (_) => setState(() {}),
                              decoration: const InputDecoration(
                                labelText: 'Roof Area (m²)',
                                prefixIcon: Icon(Icons.square_foot_rounded),
                              ),
                              validator: (value) {
                                final numVal = double.tryParse(value?.trim() ?? '');
                                if (numVal == null || numVal <= 0) {
                                  return 'Enter > 0';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _rainfallController,
                              keyboardType: const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              onChanged: (_) => setState(() {}),
                              decoration: const InputDecoration(
                                labelText: 'Rainfall (mm/yr)',
                                prefixIcon: Icon(Icons.cloudy_snowing),
                              ),
                              validator: (value) {
                                final numVal = double.tryParse(value?.trim() ?? '');
                                if (numVal == null || numVal <= 0) {
                                  return 'Enter > 0';
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Text(
                        'Roof Surface Material',
                        style: Theme.of(context)
                            .textTheme
                            .labelLarge
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: HarvestCalculator.surfacePresets.map((preset) {
                          final selected = preset.label == _selectedSurface.label;
                          return ChoiceChip(
                            selected: selected,
                            showCheckmark: false,
                            avatar: Icon(
                              Icons.layers_rounded,
                              size: 16,
                              color: selected
                                  ? AssetraPalette.goldBright
                                  : AssetraPalette.sage,
                            ),
                            label: Text(
                              '${preset.label} (${preset.coefficient.toStringAsFixed(2)})',
                            ),
                            onSelected: (_) => setState(() => _selectedSurface = preset),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _selectedSurface.subtitle,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Text(
                            'System Collection Efficiency',
                            style: Theme.of(context)
                                .textTheme
                                .labelLarge
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const Spacer(),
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
                              '${_efficiencyPercent.round()}%',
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
                      Slider(
                        value: _efficiencyPercent,
                        min: 50,
                        max: 98,
                        divisions: 48,
                        activeColor: isDark
                            ? AssetraPalette.goldBright
                            : AssetraPalette.forestPrimary,
                        onChanged: (value) =>
                            setState(() => _efficiencyPercent = value),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 18),

            AnimatedEntrance(
              delay: const Duration(milliseconds: 170),
              child: FilledButton.icon(
                onPressed: _saving ? null : _saveCalculation,
                icon: const Icon(
                  Icons.bookmark_add_rounded,
                  color: AssetraPalette.goldBright,
                ),
                label: Text(_saving ? 'Saving...' : 'Save Calculation to History'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ResultPill extends StatelessWidget {
  const _ResultPill({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AssetraPalette.sageMuted.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AssetraPalette.sageMist,
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: const TextStyle(
              color: AssetraPalette.ivory,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
