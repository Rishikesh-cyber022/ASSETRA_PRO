enum NotificationType {
  asset,
  need,
  activity,
  system;

  String get label => switch (this) {
        NotificationType.asset => 'Asset Update',
        NotificationType.need => 'Community Need',
        NotificationType.activity => 'Activity',
        NotificationType.system => 'System',
      };

  static NotificationType fromString(String? value) {
    return switch (value) {
      'asset' => NotificationType.asset,
      'need' => NotificationType.need,
      'activity' => NotificationType.activity,
      _ => NotificationType.system,
    };
  }
}

class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.createdAt,
    this.isRead = false,
    this.targetRoute,
  });

  final String id;
  final String title;
  final String body;
  final NotificationType type;
  final DateTime createdAt;
  final bool isRead;
  final String? targetRoute;

  AppNotification copyWith({bool? isRead}) {
    return AppNotification(
      id: id,
      title: title,
      body: body,
      type: type,
      createdAt: createdAt,
      isRead: isRead ?? this.isRead,
      targetRoute: targetRoute,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'body': body,
      'type': type.name,
      'createdAt': createdAt.toIso8601String(),
      'isRead': isRead,
      'targetRoute': targetRoute,
    };
  }

  factory AppNotification.fromMap(Map<String, dynamic> map) {
    return AppNotification(
      id: (map['id'] as String?) ?? '',
      title: (map['title'] as String?) ?? '',
      body: (map['body'] as String?) ?? '',
      type: NotificationType.fromString(map['type'] as String?),
      createdAt: DateTime.tryParse((map['createdAt'] as String?) ?? '') ?? DateTime.now(),
      isRead: (map['isRead'] as bool?) ?? false,
      targetRoute: map['targetRoute'] as String?,
    );
  }
}
