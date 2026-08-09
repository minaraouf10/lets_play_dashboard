import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/utils/usecase.dart';
import '../entities/learner_profile.dart';
import '../repositories/profile_repository.dart';

/// Loads a learner's profile.
class GetProfile extends UseCase<LearnerProfile, String> {
  const GetProfile(this._repository);

  final ProfileRepository _repository;

  @override
  Future<Either<Failure, LearnerProfile>> call(String userId) =>
      _repository.getProfile(userId);
}

/// Renames a learner.
class UpdateDisplayName
    extends UseCase<LearnerProfile, UpdateDisplayNameParams> {
  const UpdateDisplayName(this._repository);

  final ProfileRepository _repository;

  @override
  Future<Either<Failure, LearnerProfile>> call(
    UpdateDisplayNameParams params,
  ) {
    if (params.displayName.trim().isEmpty) {
      return Future<Either<Failure, LearnerProfile>>.value(
        const Left<Failure, LearnerProfile>(
          ValidationFailure(message: 'Enter a name.'),
        ),
      );
    }
    return _repository.updateDisplayName(
      userId: params.userId,
      displayName: params.displayName.trim(),
    );
  }
}

/// Uploads a new avatar and returns its download URL.
class UploadAvatar extends UseCase<String, UploadAvatarParams> {
  const UploadAvatar(this._repository);

  final ProfileRepository _repository;

  @override
  Future<Either<Failure, String>> call(UploadAvatarParams params) =>
      _repository.uploadAvatar(userId: params.userId, image: params.image);
}

class UpdateDisplayNameParams extends Equatable {
  const UpdateDisplayNameParams({
    required this.userId,
    required this.displayName,
  });

  final String userId;
  final String displayName;

  @override
  List<Object?> get props => <Object?>[userId, displayName];
}

class UploadAvatarParams extends Equatable {
  const UploadAvatarParams({required this.userId, required this.image});

  final String userId;
  final File image;

  @override
  List<Object?> get props => <Object?>[userId, image.path];
}
