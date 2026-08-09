import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/game.dart';
import '../../domain/usecases/games_usecases.dart';

part 'games_state.dart';

/// Loads the game list for a level.
class GamesCubit extends Cubit<GamesState> {
  GamesCubit({required GetGames getGames})
      : _getGames = getGames,
        super(const GamesState());

  final GetGames _getGames;

  Future<void> load({int level = 1}) async {
    emit(state.copyWith(status: GamesStatus.loading, level: level));

    final Either<Failure, List<Game>> result =
        await _getGames(GetGamesParams(level: level));

    if (isClosed) return;

    emit(
      result.fold(
        (Failure failure) => state.copyWith(
          status: GamesStatus.failure,
          failure: failure,
        ),
        (List<Game> games) => state.copyWith(
          status: GamesStatus.success,
          games: games,
          clearFailure: true,
        ),
      ),
    );
  }
}
