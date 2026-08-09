import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/api_constants.dart';
import '../constants/dev_flags.dart';
import '../networking/dio_client.dart';
import '../networking/interceptors/auth_interceptor.dart';
import '../networking/network_info.dart';
import '../services/firebase_auth_service.dart';
import '../services/firebase_storage_service.dart';
import '../services/firestore_service.dart';
import '../services/storage_service.dart';
import '../services/token_provider.dart';
import 'modules/authentication_module.dart';
import 'modules/games_module.dart';
import 'modules/learning_module.dart';
import 'modules/profile_module.dart';
import 'modules/settings_module.dart';

/// The single service locator instance for the app.
final GetIt sl = GetIt.instance;

/// Wires every dependency, outermost layer first.
///
/// Registration order matters: externals → core → feature modules, because
/// each tier resolves the one before it.
Future<void> configureDependencies() async {
  await _registerExternal();
  _registerCore();
  _registerFeatures();
}

/// Third-party singletons that need `await` or come from platform channels.
Future<void> _registerExternal() async {
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  sl.registerSingleton<SharedPreferences>(prefs);

  sl.registerLazySingleton<InternetConnection>(InternetConnection.new);

  // Firebase handles are lazy, so registering them is harmless — but under the
  // fake backend `Firebase.initializeApp` was never called, and touching
  // `.instance` would throw. Leave them unregistered instead.
  if (!DevFlags.useFakeBackend) {
    sl
      ..registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance)
      ..registerLazySingleton<FirebaseFirestore>(
        () => FirebaseFirestore.instance,
      )
      ..registerLazySingleton<FirebaseStorage>(() => FirebaseStorage.instance);
  }
}

/// Shared infrastructure every feature can depend on.
void _registerCore() {
  sl
    ..registerLazySingleton<StorageService>(
      () => SharedPrefsStorageService(sl<SharedPreferences>()),
    )
    ..registerLazySingleton<NetworkInfo>(
      () => NetworkInfoImpl(sl<InternetConnection>()),
    )
    ..registerLazySingleton<DioClient>(
      () => DioClient(
        // No Firebase means no ID token to attach, so the interceptor is
        // omitted rather than handed a provider that would throw.
        authInterceptor: DevFlags.useFakeBackend
            ? null
            : AuthInterceptor(
                tokenProvider: sl<TokenProvider>(),
                // A bare Dio so a replayed 401 can't re-enter the interceptor
                // chain and loop. It must not resolve DioClient — that would
                // recurse.
                retryClient: Dio(BaseOptions(baseUrl: ApiConstants.baseUrl)),
              ),
      ),
    );

  // Firebase-backed services. Under the fake backend nothing resolves these,
  // and their Firebase dependencies are not registered, so skip them.
  if (!DevFlags.useFakeBackend) {
    sl
      ..registerLazySingleton<TokenProvider>(
        () => FirebaseTokenProvider(sl<FirebaseAuth>()),
      )
      ..registerLazySingleton<AuthService>(
        () => FirebaseAuthServiceImpl(sl<FirebaseAuth>()),
      )
      ..registerLazySingleton<FirestoreService>(
        () => FirestoreServiceImpl(sl<FirebaseFirestore>()),
      )
      ..registerLazySingleton<MediaStorageService>(
        () => FirebaseStorageServiceImpl(sl<FirebaseStorage>()),
      );
  }
}

/// Each feature owns its own registration file, so adding a module never
/// means editing this one beyond a single call.
void _registerFeatures() {
  registerAuthenticationModule(sl);
  registerLearningModule(sl);
  registerGamesModule(sl);
  registerProfileModule(sl);
  registerSettingsModule(sl);
}
