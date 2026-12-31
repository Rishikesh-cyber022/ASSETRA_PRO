import 'dart:convert';

/// Persisted sign-in session state for Assetra.
class UserSession {
  const UserSession({
    required this.email,
    required this.displayName,
    required this.isGuest,
    required this.rememberMe,
    required this.signedInAt,
  });

  final String email;
  final String displayName;
  final bool isGuest;
  final bool rememberMe;
  final DateTime signedInAt;

  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'displayName': displayName,
      'isGuest': isGuest,
      'rememberMe': rememberMe,
      'signedInAt': signedInAt.toIso8601String(),
    };
  }

  String toJson() => jsonEncode(toMap());

  factory UserSession.fromJson(String raw) {
    final map = jsonDecode(raw) as Map<String, dynamic>;
    return UserSession(
      email: (map['email'] as String?) ?? '',
      displayName: (map['displayName'] as String?) ?? 'Assetra Member',
      isGuest: (map['isGuest'] as bool?) ?? false,
      rememberMe: (map['rememberMe'] as bool?) ?? true,
      signedInAt: DateTime.tryParse((map['signedInAt'] as String?) ?? '') ?? DateTime.now(),
    );
  }
}
