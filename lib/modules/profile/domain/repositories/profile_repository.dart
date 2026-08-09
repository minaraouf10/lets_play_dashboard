import 'dart:io';

import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/learner_profile.dart';

/// What the profile module needs from the outside world.
abstract class ProfileRepository {
  Future<Either<Failure, LearnerProfile>> getProfile(String userId);

  Future<Either<Failure, LearnerProfile>> updateDisplayName({
    required String userId,
    required String displayName,
  });

  /// Uploads an avatar to Firebase Storage and stores its URL on the profile.
  Future<Either<Failure, String>> uploadAvatar({
    required String userId,
    required File image,
  });
}
