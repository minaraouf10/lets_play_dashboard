import 'dart:io';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/services/firebase_storage_service.dart';
import '../../../../core/services/firestore_service.dart';
import '../models/learner_profile_model.dart';

/// Reads and writes learner profiles in Firestore, and avatars in Storage.
abstract class ProfileRemoteDataSource {
  Future<LearnerProfileModel> fetchProfile(String userId);

  Future<LearnerProfileModel> updateDisplayName({
    required String userId,
    required String displayName,
  });

  Future<String> uploadAvatar({
    required String userId,
    required File image,
  });
}

class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  const ProfileRemoteDataSourceImpl({
    required FirestoreService firestore,
    required MediaStorageService storage,
  })  : _firestore = firestore,
        _storage = storage;

  final FirestoreService _firestore;
  final MediaStorageService _storage;

  @override
  Future<LearnerProfileModel> fetchProfile(String userId) async {
    final Map<String, dynamic> doc = await _firestore.getDocument(
      collection: FirestorePaths.learners,
      documentId: userId,
    );
    return LearnerProfileModel.fromJson(doc);
  }

  @override
  Future<LearnerProfileModel> updateDisplayName({
    required String userId,
    required String displayName,
  }) async {
    await _firestore.setDocument(
      collection: FirestorePaths.learners,
      documentId: userId,
      data: <String, dynamic>{'displayName': displayName},
    );
    return fetchProfile(userId);
  }

  @override
  Future<String> uploadAvatar({
    required String userId,
    required File image,
  }) async {
    final String url = await _storage.uploadFile(
      path: '${StoragePaths.avatars}/$userId.jpg',
      file: image,
      contentType: 'image/jpeg',
    );

    // Persist the URL so other screens can read it without a Storage call.
    await _firestore.setDocument(
      collection: FirestorePaths.learners,
      documentId: userId,
      data: <String, dynamic>{'avatarUrl': url},
    );
    return url;
  }
}
