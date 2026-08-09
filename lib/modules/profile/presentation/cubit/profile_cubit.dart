import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/learner_profile.dart';
import '../../domain/usecases/profile_usecases.dart';

part 'profile_state.dart';

/// Loads and edits a learner's profile.
class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit({
    required GetProfile getProfile,
    required UpdateDisplayName updateDisplayName,
  })  : _getProfile = getProfile,
        _updateDisplayName = updateDisplayName,
        super(const ProfileState());

  final GetProfile _getProfile;
  final UpdateDisplayName _updateDisplayName;

  Future<void> load(String userId) async {
    emit(state.copyWith(status: ProfileStatus.loading));

    final Either<Failure, LearnerProfile> result = await _getProfile(userId);
    if (isClosed) return;

    emit(
      result.fold(
        (Failure failure) => state.copyWith(
          status: ProfileStatus.failure,
          failure: failure,
        ),
        (LearnerProfile profile) => state.copyWith(
          status: ProfileStatus.success,
          profile: profile,
          clearFailure: true,
        ),
      ),
    );
  }

  Future<void> rename({
    required String userId,
    required String displayName,
  }) async {
    final Either<Failure, LearnerProfile> result = await _updateDisplayName(
      UpdateDisplayNameParams(userId: userId, displayName: displayName),
    );
    if (isClosed) return;

    emit(
      result.fold(
        (Failure failure) => state.copyWith(failure: failure),
        (LearnerProfile profile) =>
            state.copyWith(profile: profile, clearFailure: true),
      ),
    );
  }
}
