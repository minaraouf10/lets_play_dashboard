import 'dart:io';

import '../models/learner_profile_model.dart';
import 'profile_remote_data_source.dart';

/// In-memory stand-in for [ProfileRemoteDataSource], used before Firestore and
/// Storage are provisioned.
class FakeProfileDataSource implements ProfileRemoteDataSource {
  const FakeProfileDataSource();

  static const Duration _latency = Duration(milliseconds: 400);

  @override
  Future<LearnerProfileModel> fetchProfile(String userId) async {
    await Future<void>.delayed(_latency);
    return LearnerProfileModel(
      id: userId,
      displayName: 'Dev User',
      lettersMastered: 5,
      lessonsCompleted: 128,
      minutesLearned: 342,
      level: 1,
    );
  }

  @override
  Future<LearnerProfileModel> updateDisplayName({
    required String userId,
    required String displayName,
  }) async {
    await Future<void>.delayed(_latency);
    final LearnerProfileModel current = await fetchProfile(userId);
    return LearnerProfileModel(
      id: current.id,
      displayName: displayName,
      lettersMastered: current.lettersMastered,
      lessonsCompleted: current.lessonsCompleted,
      minutesLearned: current.minutesLearned,
      avatarUrl: current.avatarUrl,
      level: current.level,
    );
  }

  @override
  Future<String> uploadAvatar({
    required String userId,
    required File image,
  }) async {
    await Future<void>.delayed(_latency);
    // No Storage bucket to upload to; echo the local path back so callers
    // have something non-null to work with.
    return image.path;
  }
}
