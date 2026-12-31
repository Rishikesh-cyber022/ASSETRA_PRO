import 'dart:convert';

/// Immutable record of a saved rainwater & eco-asset estimation.
class CalculationEntry {
  const CalculationEntry({
    required this.id,
    required this.siteName,
    required this.locationName,
    required this.roofAreaSqM,
    required this.annualRainfallMm,
    required this.runoffCoefficient,
    required this.surfaceLabel,
    required this.efficiencyPercent,
    required this.annualYieldLiters,
    required this.monthlyYieldLiters,
    required this.recommendedTankLiters,
    required this.householdDaysSupply,
    required this.createdAt,
  });

  final String id;
  final String siteName;
  final String locationName;
  final double roofAreaSqM;
  final double annualRainfallMm;
  final double runoffCoefficient;
  final String surfaceLabel;
  final double efficiencyPercent;
  final double annualYieldLiters;
  final double monthlyYieldLiters;
  final int recommendedTankLiters;
  final int householdDaysSupply;
  final DateTime createdAt;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'siteName': siteName,
      'locationName': locationName,
      'roofAreaSqM': roofAreaSqM,
      'annualRainfallMm': annualRainfallMm,
      'runoffCoefficient': runoffCoefficient,
      'surfaceLabel': surfaceLabel,
      'efficiencyPercent': efficiencyPercent,
      'annualYieldLiters': annualYieldLiters,
      'monthlyYieldLiters': monthlyYieldLiters,
      'recommendedTankLiters': recommendedTankLiters,
      'householdDaysSupply': householdDaysSupply,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory CalculationEntry.fromMap(Map<String, dynamic> map) {
    return CalculationEntry(
      id: (map['id'] as String?) ?? '',
      siteName: (map['siteName'] as String?) ?? 'Property Plot',
      locationName: (map['locationName'] as String?) ?? 'Local Site',
      roofAreaSqM: ((map['roofAreaSqM'] as num?) ?? 0).toDouble(),
      annualRainfallMm: ((map['annualRainfallMm'] as num?) ?? 0).toDouble(),
      runoffCoefficient: ((map['runoffCoefficient'] as num?) ?? 0.8).toDouble(),
      surfaceLabel: (map['surfaceLabel'] as String?) ?? 'Concrete Roof',
      efficiencyPercent: ((map['efficiencyPercent'] as num?) ?? 85).toDouble(),
      annualYieldLiters: ((map['annualYieldLiters'] as num?) ?? 0).toDouble(),
      monthlyYieldLiters: ((map['monthlyYieldLiters'] as num?) ?? 0).toDouble(),
      recommendedTankLiters: ((map['recommendedTankLiters'] as num?) ?? 1000).toInt(),
      householdDaysSupply: ((map['householdDaysSupply'] as num?) ?? 0).toInt(),
      createdAt: DateTime.tryParse((map['createdAt'] as String?) ?? '') ?? DateTime.now(),
    );
  }

  static List<CalculationEntry> decodeList(String? raw) {
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map>()
          .map((item) => CalculationEntry.fromMap(Map<String, dynamic>.from(item)))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  static String encodeList(List<CalculationEntry> entries) {
    return jsonEncode(entries.map((entry) => entry.toMap()).toList());
  }
}
