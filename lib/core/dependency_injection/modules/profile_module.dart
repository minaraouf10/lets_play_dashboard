import 'package:get_it/get_it.dart';

import '../../../modules/profile/data/datasources/fake_profile_data_source.dart';
import '../../../modules/profile/data/datasources/profile_remote_data_source.dart';
import '../../../modules/profile/data/repositories/profile_repository_impl.dart';
import '../../../modules/profile/domain/repositories/profile_repository.dart';
import '../../../modules/profile/domain/usecases/profile_usecases.dart';
import '../../../modules/profile/presentation/cubit/profile_cubit.dart';
import '../../constants/dev_flags.dart';
import '../../networking/network_info.dart';
import '../../services/firebase_storage_service.dart';
import '../../services/firestore_service.dart';

/// Registers the profile module.
void registerProfileModule(GetIt sl) {
  sl
    // Data sources
    ..registerLazySingleton<ProfileRemoteDataSource>(
      () => DevFlags.useFakeBackend
          ? const FakeProfileDataSource()
          : ProfileRemoteDataSourceImpl(
              firestore: sl<FirestoreService>(),
              storage: sl<MediaStorageService>(),
            ),
    )

    // Repository
    ..registerLazySingleton<ProfileRepository>(
      () => ProfileRepositoryImpl(
        remote: sl<ProfileRemoteDataSource>(),
        networkInfo: sl<NetworkInfo>(),
      ),
    )

    // Use cases
    ..registerLazySingleton<GetProfile>(
      () => GetProfile(sl<ProfileRepository>()),
    )
    ..registerLazySingleton<UpdateDisplayName>(
      () => UpdateDisplayName(sl<ProfileRepository>()),
    )
    ..registerLazySingleton<UploadAvatar>(
      () => UploadAvatar(sl<ProfileRepository>()),
    )

    // Presentation
    ..registerFactory<ProfileCubit>(
      () => ProfileCubit(
        getProfile: sl<GetProfile>(),
        updateDisplayName: sl<UpdateDisplayName>(),
      ),
    );
}
