class UserProfile {
  const UserProfile({
    required this.id,
    required this.email,
    required this.displayName,
    this.avatarUrl,
    this.emailVerified = false,
    this.preferences = const {},
  });

  final String id;
  final String email;
  final String displayName;
  final String? avatarUrl;
  final bool emailVerified;
  final Map<String, dynamic> preferences;

  String get initials {
    final source = displayName.trim().isNotEmpty ? displayName.trim() : email;
    final parts = source.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1)).toUpperCase();
  }

  UserProfile copyWith({
    String? displayName,
    String? avatarUrl,
    bool? emailVerified,
    Map<String, dynamic>? preferences,
  }) =>
      UserProfile(
        id: id,
        email: email,
        displayName: displayName ?? this.displayName,
        avatarUrl: avatarUrl ?? this.avatarUrl,
        emailVerified: emailVerified ?? this.emailVerified,
        preferences: preferences ?? this.preferences,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'email': email,
        'display_name': displayName,
        'avatar_url': avatarUrl,
        'email_verified': emailVerified,
        'preferences': preferences,
      };

  factory UserProfile.fromRow(Map<String, dynamic> r) => UserProfile(
        id: r['id'] as String,
        email: (r['email'] ?? '') as String,
        displayName: (r['display_name'] ?? '') as String,
        avatarUrl: r['avatar_url'] as String?,
        emailVerified: r['email_verified'] == true,
        preferences: r['preferences'] is Map
            ? Map<String, dynamic>.from(r['preferences'] as Map)
            : const {},
      );
}
