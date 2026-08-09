import 'package:dartz/dartz.dart';

import '../../../../core/errors/failure_mapper.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/networking/network_info.dart';
import '../../domain/entities/game.dart';
import '../../domain/repositories/games_repository.dart';
import '../datasources/games_remote_data_source.dart';

/// Fulfils [GamesRepository] against Firestore.
class GamesRepositoryImpl with RemoteRepositoryGuard implements GamesRepository {
  const GamesRepositoryImpl({
    required GamesRemoteDataSource remote,
    required this.networkInfo,
  }) : _remote = remote;

  final GamesRemoteDataSource _remote;

  @override
  final NetworkInfo networkInfo;

  @override
  Future<Either<Failure, List<Game>>> getGames({required int level}) =>
      guard(() => _remote.fetchGames(level: level));

  @override
  Future<Either<Failure, Game>> getGame(String gameId) =>
      guard(() => _remote.fetchGame(gameId));

  @override
  Future<Either<Failure, Unit>> submitScore({
    required String gameId,
    required int score,
  }) =>
      guard(() async {
        await _remote.submitScore(gameId: gameId, score: score);
        return unit;
      });
}
