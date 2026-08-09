import 'package:get_it/get_it.dart';

import '../../../modules/games/data/datasources/fake_games_data_source.dart';
import '../../../modules/games/data/datasources/games_remote_data_source.dart';
import '../../../modules/games/data/repositories/games_repository_impl.dart';
import '../../../modules/games/domain/repositories/games_repository.dart';
import '../../../modules/games/domain/usecases/games_usecases.dart';
import '../../../modules/games/presentation/cubit/games_cubit.dart';
import '../../constants/dev_flags.dart';
import '../../networking/network_info.dart';
import '../../services/firestore_service.dart';

/// Registers the games module.
void registerGamesModule(GetIt sl) {
  sl
    // Data sources
    ..registerLazySingleton<GamesRemoteDataSource>(
      () => DevFlags.useFakeBackend
          ? const FakeGamesDataSource()
          : GamesRemoteDataSourceImpl(sl<FirestoreService>()),
    )

    // Repository
    ..registerLazySingleton<GamesRepository>(
      () => GamesRepositoryImpl(
        remote: sl<GamesRemoteDataSource>(),
        networkInfo: sl<NetworkInfo>(),
      ),
    )

    // Use cases
    ..registerLazySingleton<GetGames>(() => GetGames(sl<GamesRepository>()))
    ..registerLazySingleton<GetGame>(() => GetGame(sl<GamesRepository>()))
    ..registerLazySingleton<SubmitGameScore>(
      () => SubmitGameScore(sl<GamesRepository>()),
    )

    // Presentation
    ..registerFactory<GamesCubit>(
      () => GamesCubit(getGames: sl<GetGames>()),
    );
}
