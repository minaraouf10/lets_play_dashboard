import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/services/firestore_service.dart';
import '../models/game_model.dart';

/// Reads game definitions and writes play-through results to Firestore.
abstract class GamesRemoteDataSource {
  Future<List<GameModel>> fetchGames({required int level});

  Future<GameModel> fetchGame(String gameId);

  Future<void> submitScore({required String gameId, required int score});
}

class GamesRemoteDataSourceImpl implements GamesRemoteDataSource {
  const GamesRemoteDataSourceImpl(this._firestore);

  final FirestoreService _firestore;

  @override
  Future<List<GameModel>> fetchGames({required int level}) async {
    final List<Map<String, dynamic>> docs = await _firestore.getCollection(
      collection: FirestorePaths.games,
      queryBuilder: (CollectionReference<Map<String, dynamic>> ref) =>
          ref.where('level', isEqualTo: level).orderBy('order'),
    );
    return docs.map(GameModel.fromJson).toList(growable: false);
  }

  @override
  Future<GameModel> fetchGame(String gameId) async {
    final Map<String, dynamic> doc = await _firestore.getDocument(
      collection: FirestorePaths.games,
      documentId: gameId,
    );
    return GameModel.fromJson(doc);
  }

  @override
  Future<void> submitScore({
    required String gameId,
    required int score,
  }) =>
      _firestore.addDocument(
        collection: FirestorePaths.gameSessions,
        data: <String, dynamic>{
          'gameId': gameId,
          'score': score,
          'playedAt': FieldValue.serverTimestamp(),
        },
      );
}
