import 'dart:io';
import 'dart:typed_data';

import 'package:firebase_storage/firebase_storage.dart';

import '../errors/exceptions.dart';

/// Uploads and downloads media (avatars, lesson audio, recordings).
abstract class MediaStorageService {
  /// Uploads a file and returns its public download URL.
  Future<String> uploadFile({
    required String path,
    required File file,
    String? contentType,
  });

  /// Uploads raw bytes — the web-friendly counterpart of [uploadFile].
  Future<String> uploadBytes({
    required String path,
    required Uint8List bytes,
    String? contentType,
  });

  /// Reports upload progress as a 0–1 fraction, completing with the URL.
  Stream<double> uploadFileWithProgress({
    required String path,
    required File file,
    String? contentType,
  });

  Future<String> getDownloadUrl(String path);

  Future<void> delete(String path);
}

class FirebaseStorageServiceImpl implements MediaStorageService {
  const FirebaseStorageServiceImpl(this._storage);

  final FirebaseStorage _storage;

  @override
  Future<String> uploadFile({
    required String path,
    required File file,
    String? contentType,
  }) async {
    try {
      final Reference ref = _storage.ref(path);
      await ref.putFile(file, SettableMetadata(contentType: contentType));
      return await ref.getDownloadURL();
    } on FirebaseException catch (e) {
      throw ServerException(message: e.message ?? e.code, code: e.code);
    }
  }

  @override
  Future<String> uploadBytes({
    required String path,
    required Uint8List bytes,
    String? contentType,
  }) async {
    try {
      final Reference ref = _storage.ref(path);
      await ref.putData(bytes, SettableMetadata(contentType: contentType));
      return await ref.getDownloadURL();
    } on FirebaseException catch (e) {
      throw ServerException(message: e.message ?? e.code, code: e.code);
    }
  }

  @override
  Stream<double> uploadFileWithProgress({
    required String path,
    required File file,
    String? contentType,
  }) {
    final UploadTask task = _storage.ref(path).putFile(
          file,
          SettableMetadata(contentType: contentType),
        );

    return task.snapshotEvents.map<double>((TaskSnapshot snapshot) {
      if (snapshot.totalBytes == 0) return 0;
      return snapshot.bytesTransferred / snapshot.totalBytes;
    }).handleError(
      (Object error) => throw ServerException(
        message: (error as FirebaseException).message ?? error.code,
        code: error.code,
      ),
      test: (dynamic error) => error is FirebaseException,
    );
  }

  @override
  Future<String> getDownloadUrl(String path) async {
    try {
      return await _storage.ref(path).getDownloadURL();
    } on FirebaseException catch (e) {
      throw ServerException(message: e.message ?? e.code, code: e.code);
    }
  }

  @override
  Future<void> delete(String path) async {
    try {
      await _storage.ref(path).delete();
    } on FirebaseException catch (e) {
      throw ServerException(message: e.message ?? e.code, code: e.code);
    }
  }
}
