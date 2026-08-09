import '../../domain/entities/game.dart';
import '../models/game_model.dart';
import 'games_remote_data_source.dart';

/// In-memory stand-in for [GamesRemoteDataSource], used before the `games`
/// collection exists.
///
/// Mirrors the six lesson stages the dashboard reports on, for the five
/// letters unlocked in Level 1.
class FakeGamesDataSource implements GamesRemoteDataSource {
  const FakeGamesDataSource();

  static const Duration _latency = Duration(milliseconds: 500);

  /// Level 1 letters, matching the mastered set on the dashboard.
  static const List<String> _letters = <String>['ا', 'ب', 'ت', 'ث', 'ج'];

  @override
  Future<List<GameModel>> fetchGames({required int level}) async {
    await Future<void>.delayed(_latency);

    return <GameModel>[
      for (final String letter in _letters)
        for (final GameType type in GameType.values)
          GameModel(
            id: '${letter}_${type.name}',
            type: type,
            letter: letter,
            level: level,
            // Everything is unlocked for the first letter only, so the locked
            // state is visible in the list too.
            isUnlocked: letter == _letters.first,
          ),
    ];
  }

  @override
  Future<GameModel> fetchGame(String gameId) async {
    await Future<void>.delayed(_latency);
    final List<GameModel> games = await fetchGames(level: 1);
    return games.firstWhere(
      (GameModel game) => game.id == gameId,
      orElse: () => games.first,
    );
  }

  @override
  Future<void> submitScore({
    required String gameId,
    required int score,
  }) =>
      Future<void>.delayed(_latency);
}
