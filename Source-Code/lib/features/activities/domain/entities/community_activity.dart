class CommunityActivity {
  const CommunityActivity({
    required this.id,
    required this.title,
    required this.category,
    required this.description,
    required this.locationName,
    required this.scheduledAt,
    required this.organizerId,
    required this.organizerName,
    required this.participantIds,
    required this.participantNames,
    this.isCompleted = false,
  });

  final String id;
  final String title;
  final String category;
  final String description;
  final String locationName;
  final DateTime scheduledAt;
  final String organizerId;
  final String organizerName;
  final List<String> participantIds;
  final List<String> participantNames;
  final bool isCompleted;

  CommunityActivity copyWith({
    List<String>? participantIds,
    List<String>? participantNames,
    bool? isCompleted,
  }) {
    return CommunityActivity(
      id: id,
      title: title,
      category: category,
      description: description,
      locationName: locationName,
      scheduledAt: scheduledAt,
      organizerId: organizerId,
      organizerName: organizerName,
      participantIds: participantIds ?? this.participantIds,
      participantNames: participantNames ?? this.participantNames,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'category': category,
      'description': description,
      'locationName': locationName,
      'scheduledAt': scheduledAt.toIso8601String(),
      'organizerId': organizerId,
      'organizerName': organizerName,
      'participantIds': participantIds,
      'participantNames': participantNames,
      'isCompleted': isCompleted,
    };
  }

  factory CommunityActivity.fromMap(Map<String, dynamic> map) {
    return CommunityActivity(
      id: (map['id'] as String?) ?? '',
      title: (map['title'] as String?) ?? '',
      category: (map['category'] as String?) ?? 'Maintenance Drive',
      description: (map['description'] as String?) ?? '',
      locationName: (map['locationName'] as String?) ?? '',
      scheduledAt:
          DateTime.tryParse((map['scheduledAt'] as String?) ?? '') ?? DateTime.now(),
      organizerId: (map['organizerId'] as String?) ?? '',
      organizerName: (map['organizerName'] as String?) ?? 'Organizer',
      participantIds: List<String>.from((map['participantIds'] as List?) ?? const []),
      participantNames:
          List<String>.from((map['participantNames'] as List?) ?? const []),
      isCompleted: (map['isCompleted'] as bool?) ?? false,
    );
  }
}
