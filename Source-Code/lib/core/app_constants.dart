/// Shared copy, constants, and curated guide content for Assetra.
abstract final class AppConstants {
  static const String appName = 'Assetra';
  static const String appTagline = 'Eco-Asset & Water Intelligence';
  static const String appSubtitle = 'Precision site collection & conservation planner';
  static const String versionLabel = 'v1.0.0';

  static const List<GuideTipData> guideTips = [
    GuideTipData(
      id: 'catchment',
      category: 'Roof & Gutter',
      title: 'Keep catchment surfaces debris-free',
      summary: 'Clean gutters and leaf screens before peak rain to maximize runoff yield and preserve water clarity.',
      details:
          'Organic debris lowers water quality and clogs downspouts during heavy downpours. Installing sloped mesh leaf guards (2–4 mm aperture) keeps up to 95% of coarse foliage out while maintaining high flow.',
      metricBadge: '+12% capture',
      iconKey: 'roof',
    ),
    GuideTipData(
      id: 'first-flush',
      category: 'Filtration',
      title: 'Install a first-flush diverter',
      summary: 'Divert the initial 0.5–1.0 mm of rainfall per storm to wash away dust, pollen, and bird droppings.',
      details:
          'A standalone first-flush vertical standpipe with a slow weep valve automatically drains settled sediment after each storm. As a rule of thumb, divert ~20–25 L per 100 m² of roof area.',
      metricBadge: 'Cleaner tank',
      iconKey: 'filter',
    ),
    GuideTipData(
      id: 'storage',
      category: 'Storage',
      title: 'Size storage for a 45-day dry buffer',
      summary: 'Pair opaque, UV-stabilized tanks with overflow recharge trenches to protect foundations and groundwater.',
      details:
          'Opaque food-grade tanks block sunlight and prevent algae growth. Routing tank overflow into a gravel soakaway or recharge pit turns excess storm runoff into groundwater reserves.',
      metricBadge: '45-day buffer',
      iconKey: 'storage',
    ),
    GuideTipData(
      id: 'eco-value',
      category: 'Eco-Value',
      title: 'Track property water-asset resilience',
      summary: 'Log each building or land parcel separately to compare capture potential across roof materials.',
      details:
          'Metal sheet roofs achieve ~0.90 runoff efficiency compared to 0.55 for vegetated green roofs. Recording each plot in Assetra lets you size pumps, filtration, and tanks accurately per location.',
      metricBadge: 'Site insights',
      iconKey: 'eco',
    ),
  ];
}

class GuideTipData {
  const GuideTipData({
    required this.id,
    required this.category,
    required this.title,
    required this.summary,
    required this.details,
    required this.metricBadge,
    required this.iconKey,
  });

  final String id;
  final String category;
  final String title;
  final String summary;
  final String details;
  final String metricBadge;
  final String iconKey;
}
