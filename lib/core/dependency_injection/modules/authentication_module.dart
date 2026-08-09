import 'package:get_it/get_it.dart';

import '../../../modules/authentication/data/datasources/auth_remote_data_source.dart';
import '../../../modules/authentication/data/datasources/fake_auth_data_source.dart';
import '../../../modules/authentication/data/repositories/auth_repository_impl.dart';
import '../../../modules/authentication/domain/repositories/auth_repository.dart';
import '../../../modules/authentication/domain/usecases/auth_usecases.dart';
import '../../../modules/authentication/presentation/cubit/auth_cubit.dart';
import '../../constants/dev_flags.dart';
import '../../services/firebase_auth_service.dart';
import '../../services/firestore_service.dart';

/// Registers the authentication module.
///
/// [AuthCubit] is a lazy singleton, not a factory: the router redirects on it
/// and every screen must observe the same session.
void registerAuthenticationModule(GetIt sl) {
  sl
    // Data sources — the fake accepts any credentials and never calls
    // Firebase. Only the data source swaps; every layer above is unchanged.
    ..registerLazySingleton<AuthRemoteDataSource>(
      () => DevFlags.useFakeBackend
          ? FakeAuthDataSource()
          : AuthRemoteDataSourceImpl(
              authService: sl<AuthService>(),
              firestore: sl<FirestoreService>(),
            ),
    )

    // Repository
    ..registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(sl<AuthRemoteDataSource>()),
    )

    // Use cases
    ..registerLazySingleton<SignIn>(() => SignIn(sl<AuthRepository>()))
    ..registerLazySingleton<Register>(() => Register(sl<AuthRepository>()))
    ..registerLazySingleton<SendPasswordReset>(
      () => SendPasswordReset(sl<AuthRepository>()),
    )
    ..registerLazySingleton<SignOut>(() => SignOut(sl<AuthRepository>()))

    // Presentation
    ..registerLazySingleton<AuthCubit>(
      () => AuthCubit(
        repository: sl<AuthRepository>(),
        signIn: sl<SignIn>(),
        register: sl<Register>(),
        sendPasswordReset: sl<SendPasswordReset>(),
        signOut: sl<SignOut>(),
      ),
    );
}
