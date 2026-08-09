import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/utils/usecase.dart';
import '../entities/game.dart';
import '../repositories/games_repository.dart';

/// Lists the games available at a level.
class GetGames extends UseCase<List<Game>, GetGamesParams> {
  const GetGames(this._repository);

  final GamesRepository _repository;

  @override
  Future<Either<Failure, List<Game>>> call(GetGamesParams params) =>
      _repository.getGames(level: params.level);
}

/// Loads one game by id.
class GetGame extends UseCase<Game, String> {
  const GetGame(this._repository);

  final GamesRepository _repository;

  @override
  Future<Either<Failure, Game>> call(String gameId) =>
      _repository.getGame(gameId);
}

/// Records the result of a play-through.
class SubmitGameScore extends UseCase<Unit, SubmitScoreParams> {
  const SubmitGameScore(this._repository);

  final GamesRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(SubmitScoreParams params) =>
      _repository.submitScore(gameId: params.gameId, score: params.score);
}

class GetGamesParams extends Equatable {
  const GetGamesParams({this.level = 1});

  final int level;

  @override
  List<Object?> get props => <Object?>[level];
}

class SubmitScoreParams extends Equatable {
  const SubmitScoreParams({required this.gameId, required this.score});

  final String gameId;
  final int score;

  @override
  List<Object?> get props => <Object?>[gameId, score];
}
