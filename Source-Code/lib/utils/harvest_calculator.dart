/// Surface material option with standard rainwater runoff coefficient.
class SurfacePreset {
  const SurfacePreset({
    required this.label,
    required this.coefficient,
    required this.subtitle,
  });

  final String label;
  final double coefficient;
  final String subtitle;
}

/// Output metrics derived from catchment dimensions and local rainfall.
class HarvestEstimate {
  const HarvestEstimate({
    required this.annualYieldLiters,
    required this.monthlyYieldLiters,
    required this.recommendedTankLiters,
    required this.householdDaysSupply,
    required this.ecoScorePercent,
  });

  final double annualYieldLiters;
  final double monthlyYieldLiters;
  final int recommendedTankLiters;
  final int householdDaysSupply;
  final int ecoScorePercent;
}

/// Pure rainwater harvesting calculation helpers.
abstract final class HarvestCalculator {
  static const List<SurfacePreset> surfacePresets = [
    SurfacePreset(
      label: 'Metal Sheet',
      coefficient: 0.90,
      subtitle: 'High capture · 90% runoff',
    ),
    SurfacePreset(
      label: 'Concrete Roof',
      coefficient: 0.80,
      subtitle: 'Balanced terrace · 80% runoff',
    ),
    SurfacePreset(
      label: 'Clay Tiles',
      coefficient: 0.75,
      subtitle: 'Pitched roof · 75% runoff',
    ),
    SurfacePreset(
      label: 'Eco Green Roof',
      coefficient: 0.55,
      subtitle: 'Vegetated retention · 55% runoff',
    ),
  ];

  static const List<int> _standardTankSizes = [
    1000,
    2000,
    3000,
    5000,
    7500,
    10000,
    15000,
    20000,
    30000,
    50000,
  ];

  static HarvestEstimate compute({
    required double roofAreaSqM,
    required double annualRainfallMm,
    required double runoffCoefficient,
    required double efficiencyPercent,
  }) {
    final safeArea = roofAreaSqM.clamp(0, 100000).toDouble();
    final safeRain = annualRainfallMm.clamp(0, 12000).toDouble();
    final safeCoeff = runoffCoefficient.clamp(0.1, 1.0).toDouble();
    final safeEfficiency = (efficiencyPercent / 100).clamp(0.1, 1.0).toDouble();

    // 1 mm rainfall on 1 m² equals 1 liter of water.
    final annualLiters = safeArea * safeRain * safeCoeff * safeEfficiency;
    final monthlyLiters = annualLiters / 12;

    // Recommend buffer storage sized around ~45 days (1.5 months) of average yield.
    final targetBuffer = monthlyLiters * 1.5;
    int tankSize = _standardTankSizes.last;
    for (final size in _standardTankSizes) {
      if (size >= targetBuffer) {
        tankSize = size;
        break;
      }
    }

    // Approximate 200 L/day household non-potable & garden demand.
    final daysSupply = (annualLiters / 200).round();
    final ecoScore = ((safeCoeff * safeEfficiency) * 100).round().clamp(1, 100);

    return HarvestEstimate(
      annualYieldLiters: annualLiters,
      monthlyYieldLiters: monthlyLiters,
      recommendedTankLiters: tankSize,
      householdDaysSupply: daysSupply,
      ecoScorePercent: ecoScore,
    );
  }

  static String formatLiters(double liters) {
    if (liters >= 1000000) {
      return '${(liters / 1000000).toStringAsFixed(2)} ML';
    }
    if (liters >= 1000) {
      return '${(liters / 1000).toStringAsFixed(1)} kL';
    }
    return '${liters.round()} L';
  }
}
