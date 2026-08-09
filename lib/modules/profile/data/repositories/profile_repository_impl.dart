import 'dart:io';

import 'package:dartz/dartz.dart';

import '../../../../core/errors/failure_mapper.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/networking/network_info.dart';
import '../../domain/entities/learner_profile.dart';
import '../../domain/repositories/profile_repository.dart';
import '../datasources/profile_remote_data_source.dart';

/// Fulfils [ProfileRepository] against Firestore and Firebase Storage.
class ProfileRepositoryImpl
    with RemoteRepositoryGuard
    implements ProfileRepository {
  const ProfileRepositoryImpl({
    required ProfileRemoteDataSource remote,
    required this.networkInfo,
  }) : _remote = remote;

  final ProfileRemoteDataSource _remote;

  @override
  final NetworkInfo networkInfo;

  @override
  Future<Either<Failure, LearnerProfile>> getProfile(String userId) =>
      guard(() => _remote.fetchProfile(userId));

  @override
  Future<Either<Failure, LearnerProfile>> updateDisplayName({
    required String userId,
    required String displayName,
  }) =>
      guard(
        () => _remote.updateDisplayName(
          userId: userId,
          displayName: displayName,
        ),
      );

  @override
  Future<Either<Failure, String>> uploadAvatar({
    required String userId,
    required File image,
  }) =>
      guard(() => _remote.uploadAvatar(userId: userId, image: image));
}
