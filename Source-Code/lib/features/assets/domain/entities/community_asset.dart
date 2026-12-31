enum AssetCategory {
  waterAndSanitation,
  energyAndSolar,
  communitySpace,
  toolsAndEquipment,
  greenInfrastructure,
  emergencyResource;

  String get label => switch (this) {
        AssetCategory.waterAndSanitation => 'Water & Tanks',
        AssetCategory.energyAndSolar => 'Solar & Power',
        AssetCategory.communitySpace => 'Community Halls',
        AssetCategory.toolsAndEquipment => 'Shared Tools',
        AssetCategory.greenInfrastructure => 'Parks & Gardens',
        AssetCategory.emergencyResource => 'Emergency Kits',
      };

  static AssetCategory fromString(String? value) {
    return AssetCategory.values.firstWhere(
      (c) => c.name == value,
      orElse: () => AssetCategory.communitySpace,
    );
  }
}

enum AssetCondition {
  excellent,
  good,
  fair,
  needsRepair;

  String get label => switch (this) {
        AssetCondition.excellent => 'Excellent',
        AssetCondition.good => 'Good',
        AssetCondition.fair => 'Fair',
        AssetCondition.needsRepair => 'Needs Repair',
      };

  int get rank => switch (this) {
        AssetCondition.excellent => 0,
        AssetCondition.good => 1,
        AssetCondition.fair => 2,
        AssetCondition.needsRepair => 3,
      };

  static AssetCondition fromString(String? value) {
    return AssetCondition.values.firstWhere(
      (c) => c.name == value,
      orElse: () => AssetCondition.good,
    );
  }
}

enum AssetAvailability {
  available,
  inUse,
  reserved,
  maintenance;

  String get label => switch (this) {
        AssetAvailability.available => 'Available',
        AssetAvailability.inUse => 'In Use',
        AssetAvailability.reserved => 'Reserved',
        AssetAvailability.maintenance => 'Maintenance',
      };

  int get rank => switch (this) {
        AssetAvailability.available => 0,
        AssetAvailability.reserved => 1,
        AssetAvailability.inUse => 2,
        AssetAvailability.maintenance => 3,
      };

  static AssetAvailability fromString(String? value) {
    return AssetAvailability.values.firstWhere(
      (a) => a.name == value,
      orElse: () => AssetAvailability.available,
    );
  }
}

/// Core domain entity representing a registered shared community asset.
class CommunityAsset {
  const CommunityAsset({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.locationName,
    required this.latitude,
    required this.longitude,
    this.imagePath,
    required this.condition,
    required this.availability,
    required this.ownerId,
    required this.ownerName,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final AssetCategory category;
  final String description;
  final String locationName;
  final double latitude;
  final double longitude;
  final String? imagePath;
  final AssetCondition condition;
  final AssetAvailability availability;
  final String ownerId;
  final String ownerName;
  final DateTime updatedAt;

  /// Concatenated lowercase text index used by multi-token asset search.
  String get searchIndex =>
      '$name $description $locationName ${category.label} ${condition.label} ${availability.label} $ownerName'
          .toLowerCase();

  /// Returns true when every whitespace-separated lowercase token matches [searchIndex].
  bool matchesSearchTokens(List<String> tokens) {
    if (tokens.isEmpty) return true;
    final haystack = searchIndex;
    for (final token in tokens) {
      if (!haystack.contains(token)) return false;
    }
    return true;
  }

  CommunityAsset copyWith({
    String? name,
    AssetCategory? category,
    String? description,
    String? locationName,
    double? latitude,
    double? longitude,
    String? imagePath,
    bool clearImage = false,
    AssetCondition? condition,
    AssetAvailability? availability,
    DateTime? updatedAt,
  }) {
    return CommunityAsset(
      id: id,
      name: name ?? this.name,
      category: category ?? this.category,
      description: description ?? this.description,
      locationName: locationName ?? this.locationName,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      imagePath: clearImage ? null : (imagePath ?? this.imagePath),
      condition: condition ?? this.condition,
      availability: availability ?? this.availability,
      ownerId: ownerId,
      ownerName: ownerName,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'category': category.name,
      'description': description,
      'locationName': locationName,
      'latitude': latitude,
      'longitude': longitude,
      'imagePath': imagePath,
      'condition': condition.name,
      'availability': availability.name,
      'ownerId': ownerId,
      'ownerName': ownerName,
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory CommunityAsset.fromMap(Map<String, dynamic> map) {
    return CommunityAsset(
      id: (map['id'] as String?) ?? '',
      name: (map['name'] as String?) ?? '',
      category: AssetCategory.fromString(map['category'] as String?),
      description: (map['description'] as String?) ?? '',
      locationName: (map['locationName'] as String?) ?? '',
      latitude: ((map['latitude'] as num?) ?? 11.0168).toDouble(),
      longitude: ((map['longitude'] as num?) ?? 76.9558).toDouble(),
      imagePath: map['imagePath'] as String?,
      condition: AssetCondition.fromString(map['condition'] as String?),
      availability: AssetAvailability.fromString(map['availability'] as String?),
      ownerId: (map['ownerId'] as String?) ?? '',
      ownerName: (map['ownerName'] as String?) ?? 'Member',
      updatedAt: DateTime.tryParse((map['updatedAt'] as String?) ?? '') ?? DateTime.now(),
    );
  }
}
