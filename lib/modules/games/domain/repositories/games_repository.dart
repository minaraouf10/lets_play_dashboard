import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/game.dart';

/// What the games module needs from the outside world.
abstract class GamesRepository {
  /// All games for a level, in play order.
  Future<Either<Failure, List<Game>>> getGames({required int level});

  Future<Either<Failure, Game>> getGame(String gameId);

  /// Records a completed play-through.
  Future<Either<Failure, Unit>> submitScore({
    required String gameId,
    required int score,
  });
}
