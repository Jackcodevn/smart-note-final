import 'package:flutter/material.dart';

import '../../data/models/user_profile.dart';

/// Avatar image, or the user's initials when no custom avatar exists or the
/// image cannot be loaded.
class UserAvatar extends StatelessWidget {
  const UserAvatar({super.key, required this.profile, this.radius = 20});

  final UserProfile? profile;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final p = profile;
    final fallback = CircleAvatar(
      radius: radius,
      backgroundColor: scheme.primaryContainer,
      child: p == null
          ? Icon(Icons.person, size: radius, color: scheme.onPrimaryContainer)
          : Text(p.initials,
              style: TextStyle(fontSize: radius * 0.8, color: scheme.onPrimaryContainer)),
    );
    final url = p?.avatarUrl;
    if (url == null || url.isEmpty) return Semantics(label: 'Default avatar', child: fallback);
    return Semantics(
      label: 'Profile picture',
      child: ClipOval(
        child: Image.network(
          url,
          width: radius * 2,
          height: radius * 2,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => fallback,
        ),
      ),
    );
  }
}
