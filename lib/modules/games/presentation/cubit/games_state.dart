part of 'games_cubit.dart';

enum GamesStatus { initial, loading, success, failure }

class GamesState extends Equatable {
  const GamesState({
    this.status = GamesStatus.initial,
    this.games = const <Game>[],
    this.level = 1,
    this.failure,
  });

  final GamesStatus status;
  final List<Game> games;
  final int level;
  final Failure? failure;

  GamesState copyWith({
    GamesStatus? status,
    List<Game>? games,
    int? level,
    Failure? failure,
    bool clearFailure = false,
  }) {
    return GamesState(
      status: status ?? this.status,
      games: games ?? this.games,
      level: level ?? this.level,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }

  @override
  List<Object?> get props => <Object?>[status, games, level, failure];
}
