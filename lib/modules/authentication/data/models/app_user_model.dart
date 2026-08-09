import 'package:firebase_auth/firebase_auth.dart' as fb;

import '../../domain/entities/app_user.dart';

/// Maps between Firebase/Firestore shapes and the [AppUser] entity.
class AppUserModel extends AppUser {
  const AppUserModel({
    required super.id,
    required super.email,
    super.displayName,
    super.photoUrl,
    super.role,
    super.isEmailVerified,
  });

  /// Builds from a Firebase account. [role] comes from the user's Firestore
  /// profile document, since Firebase Auth itself has no role concept.
  factory AppUserModel.fromFirebaseUser(
    fb.User user, {
    UserRole role = UserRole.learner,
  }) {
    return AppUserModel(
      id: user.uid,
      email: user.email ?? '',
      displayName: user.displayName,
      photoUrl: user.photoURL,
      role: role,
      isEmailVerified: user.emailVerified,
    );
  }

  factory AppUserModel.fromJson(Map<String, dynamic> json) {
    return AppUserModel(
      id: json['id'] as String? ?? '',
      email: json['email'] as String? ?? '',
      displayName: json['displayName'] as String?,
      photoUrl: json['photoUrl'] as String?,
      role: _roleFromKey(json['role'] as String?),
      isEmailVerified: json['isEmailVerified'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'email': email,
        'displayName': displayName,
        'photoUrl': photoUrl,
        'role': role.name,
        'isEmailVerified': isEmailVerified,
      };

  static UserRole _roleFromKey(String? key) => switch (key) {
        'administrator' => UserRole.administrator,
        'guardian' => UserRole.guardian,
        _ => UserRole.learner,
      };
}
