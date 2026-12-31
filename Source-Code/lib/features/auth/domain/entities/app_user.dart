/// Role-based access levels inside the Assetra Community Asset Register.
enum UserRole {
  resident,
  volunteer,
  admin;

  String get label => switch (this) {
        UserRole.resident => 'Resident',
        UserRole.volunteer => 'Volunteer',
        UserRole.admin => 'Admin',
      };

  String get description => switch (this) {
        UserRole.resident =>
          'Browse community assets, submit needs, join activities, and manage own registrations.',
        UserRole.volunteer =>
          'Inspect & update asset availability, join community drives, and respond to local needs.',
        UserRole.admin =>
          'Full moderation access across users, community assets, requests, activities, and reports.',
      };

  static UserRole fromString(String? value) {
    return switch (value?.toLowerCase()) {
      'volunteer' => UserRole.volunteer,
      'admin' => UserRole.admin,
      _ => UserRole.resident,
    };
  }
}

/// Authenticated user domain entity.
class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.phone = '',
    this.neighborhood = '',
    this.bio = '',
    this.skills = const [],
    this.availability = 'Weekends',
    this.avatarPath,
    this.isGuest = false,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String email;
  final UserRole role;
  final String phone;
  final String neighborhood;
  final String bio;
  final List<String> skills;
  final String availability;
  final String? avatarPath;
  final bool isGuest;
  final DateTime createdAt;

  bool get isAdmin => role == UserRole.admin;
  bool get isVolunteerOrAdmin => role == UserRole.volunteer || role == UserRole.admin;

  AppUser copyWith({
    String? id,
    String? name,
    String? email,
    UserRole? role,
    String? phone,
    String? neighborhood,
    String? bio,
    List<String>? skills,
    String? availability,
    String? avatarPath,
    bool clearAvatar = false,
    bool? isGuest,
    DateTime? createdAt,
  }) {
    return AppUser(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      phone: phone ?? this.phone,
      neighborhood: neighborhood ?? this.neighborhood,
      bio: bio ?? this.bio,
      skills: skills ?? this.skills,
      availability: availability ?? this.availability,
      avatarPath: clearAvatar ? null : (avatarPath ?? this.avatarPath),
      isGuest: isGuest ?? this.isGuest,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role.name,
      'phone': phone,
      'neighborhood': neighborhood,
      'bio': bio,
      'skills': skills,
      'availability': availability,
      'avatarPath': avatarPath,
      'isGuest': isGuest,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory AppUser.fromMap(Map<String, dynamic> map) {
    return AppUser(
      id: (map['id'] as String?) ?? '',
      name: (map['name'] as String?) ?? 'Community Member',
      email: (map['email'] as String?) ?? '',
      role: UserRole.fromString(map['role'] as String?),
      phone: (map['phone'] as String?) ?? '',
      neighborhood: (map['neighborhood'] as String?) ?? '',
      bio: (map['bio'] as String?) ?? '',
      skills: List<String>.from((map['skills'] as List?) ?? const []),
      availability: (map['availability'] as String?) ?? 'Weekends',
      avatarPath: map['avatarPath'] as String?,
      isGuest: (map['isGuest'] as bool?) ?? false,
      createdAt: DateTime.tryParse((map['createdAt'] as String?) ?? '') ?? DateTime.now(),
    );
  }
}
