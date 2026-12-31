enum NeedPriority {
  low,
  medium,
  high,
  urgent;

  String get label => switch (this) {
        NeedPriority.low => 'Low',
        NeedPriority.medium => 'Medium',
        NeedPriority.high => 'High',
        NeedPriority.urgent => 'Urgent',
      };

  static NeedPriority fromString(String? value) {
    return NeedPriority.values.firstWhere(
      (p) => p.name == value,
      orElse: () => NeedPriority.medium,
    );
  }
}

enum NeedStatus {
  open,
  inProgress,
  resolved;

  String get label => switch (this) {
        NeedStatus.open => 'Open',
        NeedStatus.inProgress => 'In Progress',
        NeedStatus.resolved => 'Resolved',
      };

  static NeedStatus fromString(String? value) {
    return NeedStatus.values.firstWhere(
      (s) => s.name == value,
      orElse: () => NeedStatus.open,
    );
  }
}

class CommunityNeed {
  const CommunityNeed({
    required this.id,
    required this.title,
    required this.category,
    required this.description,
    required this.locationName,
    required this.priority,
    required this.status,
    required this.requesterId,
    required this.requesterName,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String category;
  final String description;
  final String locationName;
  final NeedPriority priority;
  final NeedStatus status;
  final String requesterId;
  final String requesterName;
  final DateTime createdAt;

  CommunityNeed copyWith({
    NeedPriority? priority,
    NeedStatus? status,
  }) {
    return CommunityNeed(
      id: id,
      title: title,
      category: category,
      description: description,
      locationName: locationName,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      requesterId: requesterId,
      requesterName: requesterName,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'category': category,
      'description': description,
      'locationName': locationName,
      'priority': priority.name,
      'status': status.name,
      'requesterId': requesterId,
      'requesterName': requesterName,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory CommunityNeed.fromMap(Map<String, dynamic> map) {
    return CommunityNeed(
      id: (map['id'] as String?) ?? '',
      title: (map['title'] as String?) ?? '',
      category: (map['category'] as String?) ?? 'Infrastructure',
      description: (map['description'] as String?) ?? '',
      locationName: (map['locationName'] as String?) ?? '',
      priority: NeedPriority.fromString(map['priority'] as String?),
      status: NeedStatus.fromString(map['status'] as String?),
      requesterId: (map['requesterId'] as String?) ?? '',
      requesterName: (map['requesterName'] as String?) ?? 'Resident',
      createdAt: DateTime.tryParse((map['createdAt'] as String?) ?? '') ?? DateTime.now(),
    );
  }
}
