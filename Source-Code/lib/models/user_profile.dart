import 'package:flutter/foundation.dart';

@immutable
class UserProfile {
  const UserProfile({
    required this.email,
    required this.displayName,
    this.isGuest = false,
  });

  final String email;
  final String displayName;
  final bool isGuest;

  String get initials {
    final trimmed = displayName.trim();
    if (trimmed.isEmpty) return 'L';
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}
