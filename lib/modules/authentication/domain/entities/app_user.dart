import 'package:equatable/equatable.dart';

/// What the app is allowed to do, independent of who the person is.
enum UserRole {
  /// A child using the learning app.
  learner,

  /// A parent or teacher monitoring learners.
  guardian,

  /// Programme staff with access to the impact dashboard.
  administrator;

  bool get canViewDashboard =>
      this == UserRole.administrator || this == UserRole.guardian;
}

/// An authenticated account, free of any Firebase types.
class AppUser extends Equatable {
  const AppUser({
    required this.id,
    required this.email,
    this.displayName,
    this.photoUrl,
    this.role = UserRole.learner,
    this.isEmailVerified = false,
  });

  final String id;
  final String email;
  final String? displayName;
  final String? photoUrl;
  final UserRole role;
  final bool isEmailVerified;

  /// Falls back to the email's local part when no display name is set.
  String get initials {
    final String source = (displayName?.trim().isNotEmpty ?? false)
        ? displayName!.trim()
        : email.split('@').first;

    final List<String> parts = source
        .split(RegExp(r'\s+'))
        .where((String part) => part.isNotEmpty)
        .toList(growable: false);

    if (parts.isEmpty) return '?';
    if (parts.length == 1) {
      final String word = parts.first;
      return (word.length >= 2 ? word.substring(0, 2) : word).toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  @override
  List<Object?> get props =>
      <Object?>[id, email, displayName, photoUrl, role, isEmailVerified];
}
