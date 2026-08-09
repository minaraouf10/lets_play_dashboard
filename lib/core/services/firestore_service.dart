import 'package:cloud_firestore/cloud_firestore.dart';

import '../errors/exceptions.dart';

/// Typed, exception-normalising facade over Cloud Firestore.
///
/// Data sources depend on this instead of on [FirebaseFirestore] directly, so
/// swapping the backing store (or faking it in tests) touches one file.
abstract class FirestoreService {
  Future<Map<String, dynamic>> getDocument({
    required String collection,
    required String documentId,
  });

  Future<List<Map<String, dynamic>>> getCollection({
    required String collection,
    Query<Map<String, dynamic>> Function(CollectionReference<Map<String, dynamic>>)?
        queryBuilder,
  });

  Stream<Map<String, dynamic>> watchDocument({
    required String collection,
    required String documentId,
  });

  Stream<List<Map<String, dynamic>>> watchCollection({
    required String collection,
    Query<Map<String, dynamic>> Function(CollectionReference<Map<String, dynamic>>)?
        queryBuilder,
  });

  Future<void> setDocument({
    required String collection,
    required String documentId,
    required Map<String, dynamic> data,
    bool merge = true,
  });

  Future<String> addDocument({
    required String collection,
    required Map<String, dynamic> data,
  });

  Future<void> deleteDocument({
    required String collection,
    required String documentId,
  });
}

class FirestoreServiceImpl implements FirestoreService {
  const FirestoreServiceImpl(this._firestore);

  final FirebaseFirestore _firestore;

  /// Firestore hands back the document id separately from its fields; every
  /// read funnels through here so callers always see an `id` key.
  Map<String, dynamic> _withId(DocumentSnapshot<Map<String, dynamic>> doc) =>
      <String, dynamic>{...?doc.data(), 'id': doc.id};

  @override
  Future<Map<String, dynamic>> getDocument({
    required String collection,
    required String documentId,
  }) async {
    try {
      final DocumentSnapshot<Map<String, dynamic>> snapshot =
          await _firestore.collection(collection).doc(documentId).get();

      if (!snapshot.exists) {
        throw NotFoundException(
          message: 'No document "$documentId" in "$collection".',
        );
      }
      return _withId(snapshot);
    } on FirebaseException catch (e) {
      throw ServerException(message: e.message ?? e.code, code: e.code);
    }
  }

  @override
  Future<List<Map<String, dynamic>>> getCollection({
    required String collection,
    Query<Map<String, dynamic>> Function(CollectionReference<Map<String, dynamic>>)?
        queryBuilder,
  }) async {
    try {
      final CollectionReference<Map<String, dynamic>> ref =
          _firestore.collection(collection);
      final Query<Map<String, dynamic>> query =
          queryBuilder == null ? ref : queryBuilder(ref);

      final QuerySnapshot<Map<String, dynamic>> snapshot = await query.get();
      return snapshot.docs.map(_withId).toList(growable: false);
    } on FirebaseException catch (e) {
      throw ServerException(message: e.message ?? e.code, code: e.code);
    }
  }

  @override
  Stream<Map<String, dynamic>> watchDocument({
    required String collection,
    required String documentId,
  }) =>
      _firestore
          .collection(collection)
          .doc(documentId)
          .snapshots()
          .map((DocumentSnapshot<Map<String, dynamic>> doc) {
        if (!doc.exists) {
          throw NotFoundException(
            message: 'No document "$documentId" in "$collection".',
          );
        }
        return _withId(doc);
      }).handleError(
        (Object error) => throw ServerException(
          message: (error as FirebaseException).message ?? error.code,
          code: error.code,
        ),
        test: (dynamic error) => error is FirebaseException,
      );

  @override
  Stream<List<Map<String, dynamic>>> watchCollection({
    required String collection,
    Query<Map<String, dynamic>> Function(CollectionReference<Map<String, dynamic>>)?
        queryBuilder,
  }) {
    final CollectionReference<Map<String, dynamic>> ref =
        _firestore.collection(collection);
    final Query<Map<String, dynamic>> query =
        queryBuilder == null ? ref : queryBuilder(ref);

    return query.snapshots().map(
      (QuerySnapshot<Map<String, dynamic>> snapshot) =>
          snapshot.docs.map(_withId).toList(growable: false),
    ).handleError(
      (Object error) => throw ServerException(
        message: (error as FirebaseException).message ?? error.code,
        code: error.code,
      ),
      test: (dynamic error) => error is FirebaseException,
    );
  }

  @override
  Future<void> setDocument({
    required String collection,
    required String documentId,
    required Map<String, dynamic> data,
    bool merge = true,
  }) async {
    try {
      await _firestore
          .collection(collection)
          .doc(documentId)
          .set(data, SetOptions(merge: merge));
    } on FirebaseException catch (e) {
      throw ServerException(message: e.message ?? e.code, code: e.code);
    }
  }

  @override
  Future<String> addDocument({
    required String collection,
    required Map<String, dynamic> data,
  }) async {
    try {
      final DocumentReference<Map<String, dynamic>> ref =
          await _firestore.collection(collection).add(data);
      return ref.id;
    } on FirebaseException catch (e) {
      throw ServerException(message: e.message ?? e.code, code: e.code);
    }
  }

  @override
  Future<void> deleteDocument({
    required String collection,
    required String documentId,
  }) async {
    try {
      await _firestore.collection(collection).doc(documentId).delete();
    } on FirebaseException catch (e) {
      throw ServerException(message: e.message ?? e.code, code: e.code);
    }
  }
}
