import 'package:get_it/get_it.dart';

import '../../../modules/learning/data/datasources/dashboard_local_data_source.dart';
import '../../../modules/learning/data/datasources/dashboard_remote_data_source.dart';
import '../../../modules/learning/data/datasources/fake_dashboard_data_source.dart';
import '../../../modules/learning/data/repositories/dashboard_repository_impl.dart';
import '../../../modules/learning/domain/repositories/dashboard_repository.dart';
import '../../../modules/learning/domain/usecases/get_dashboard_snapshot.dart';
import '../../../modules/learning/presentation/cubit/dashboard_cubit.dart';
import '../../constants/dev_flags.dart';
import '../../networking/network_info.dart';
import '../../services/firestore_service.dart';
import '../../services/storage_service.dart';

/// Registers the learning module, innermost layer outward: data sources →
/// repository → use cases → cubit.
void registerLearningModule(GetIt sl) {
  // Data sources — the fake serves the illustrative sample dataset so the
  // dashboard renders before any `dashboard_snapshots` documents exist.
  sl
    ..registerLazySingleton<DashboardRemoteDataSource>(
      () => DevFlags.useFakeBackend
          ? const FakeDashboardDataSource()
          : DashboardRemoteDataSourceImpl(sl<FirestoreService>()),
    )
    ..registerLazySingleton<DashboardLocalDataSource>(
      () => DashboardLocalDataSourceImpl(sl<StorageService>()),
    )

    // Repository
    ..registerLazySingleton<DashboardRepository>(
      () => DashboardRepositoryImpl(
        remote: sl<DashboardRemoteDataSource>(),
        local: sl<DashboardLocalDataSource>(),
        networkInfo: sl<NetworkInfo>(),
      ),
    )

    // Use cases
    ..registerLazySingleton<GetDashboardSnapshot>(
      () => GetDashboardSnapshot(sl<DashboardRepository>()),
    )
    ..registerLazySingleton<WatchDashboardSnapshot>(
      () => WatchDashboardSnapshot(sl<DashboardRepository>()),
    )
    ..registerLazySingleton<RefreshDashboard>(
      () => RefreshDashboard(sl<DashboardRepository>()),
    )

    // Presentation — a factory, so each route gets a fresh cubit.
    ..registerFactory<DashboardCubit>(
      () => DashboardCubit(
        getSnapshot: sl<GetDashboardSnapshot>(),
        watchSnapshot: sl<WatchDashboardSnapshot>(),
        refreshDashboard: sl<RefreshDashboard>(),
      ),
    );
}
