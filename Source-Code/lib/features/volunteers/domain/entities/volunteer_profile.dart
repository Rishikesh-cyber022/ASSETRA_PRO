class VolunteerProfile {
  const VolunteerProfile({
    required this.id,
    required this.userId,
    required this.name,
    required this.skills,
    required this.availability,
    required this.neighborhood,
    required this.contactInfo,
    required this.isAvailableNow,
    required this.activitiesCompleted,
  });

  final String id;
  final String userId;
  final String name;
  final List<String> skills;
  final String availability;
  final String neighborhood;
  final String contactInfo;
  final bool isAvailableNow;
  final int activitiesCompleted;

  VolunteerProfile copyWith({
    String? name,
    List<String>? skills,
    String? availability,
    String? neighborhood,
    String? contactInfo,
    bool? isAvailableNow,
    int? activitiesCompleted,
  }) {
    return VolunteerProfile(
      id: id,
      userId: userId,
      name: name ?? this.name,
      skills: skills ?? this.skills,
      availability: availability ?? this.availability,
      neighborhood: neighborhood ?? this.neighborhood,
      contactInfo: contactInfo ?? this.contactInfo,
      isAvailableNow: isAvailableNow ?? this.isAvailableNow,
      activitiesCompleted: activitiesCompleted ?? this.activitiesCompleted,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'name': name,
      'skills': skills,
      'availability': availability,
      'neighborhood': neighborhood,
      'contactInfo': contactInfo,
      'isAvailableNow': isAvailableNow,
      'activitiesCompleted': activitiesCompleted,
    };
  }

  factory VolunteerProfile.fromMap(Map<String, dynamic> map) {
    return VolunteerProfile(
      id: (map['id'] as String?) ?? '',
      userId: (map['userId'] as String?) ?? '',
      name: (map['name'] as String?) ?? '',
      skills: List<String>.from((map['skills'] as List?) ?? const []),
      availability: (map['availability'] as String?) ?? 'Weekends',
      neighborhood: (map['neighborhood'] as String?) ?? '',
      contactInfo: (map['contactInfo'] as String?) ?? '',
      isAvailableNow: (map['isAvailableNow'] as bool?) ?? true,
      activitiesCompleted: ((map['activitiesCompleted'] as num?) ?? 0).toInt(),
    );
  }
}
