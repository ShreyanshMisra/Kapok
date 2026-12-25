import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:get_it/get_it.dart';

import 'core/constants/mapbox_constants.dart';
import 'core/services/analytics_service.dart';
import 'core/services/geocode_service.dart';
import 'core/services/geolocation_service.dart';
import 'core/services/hive_service.dart';
import 'core/services/network_checker.dart';
import 'core/services/onboarding_service.dart';
import 'core/services/place_search_service.dart';
import 'core/services/sync_service.dart';
import 'core/settings/language_cubit.dart';
import 'core/settings/theme_cubit.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/map_repository.dart';
import 'data/repositories/task_repository.dart';
import 'data/repositories/team_repository.dart';
import 'data/sources/firebase_source.dart';
import 'data/sources/hive_source.dart';
import 'data/sources/offline_map_source.dart';
import 'features/auth/bloc/auth_bloc.dart';
import 'features/map/bloc/map_bloc.dart';
import 'features/tasks/bloc/task_bloc.dart';
import 'features/teams/bloc/team_bloc.dart';

final GetIt sl = GetIt.instance;

/// Registers everything. Call after Firebase and the .env file are ready.
void initializeDependencies() {
  sl
    ..registerLazySingleton(HiveService.new)
    ..registerLazySingleton(
      NetworkChecker.new,
      dispose: (network) => network.dispose(),
    )
    ..registerLazySingleton(() => GeolocationService(hive: sl()))
    ..registerLazySingleton(() => GeocodeService(hive: sl()))
    ..registerLazySingleton(() => OnboardingService(hive: sl()))
    ..registerLazySingleton(() => AnalyticsService(hive: sl()))
    ..registerLazySingleton(
      () => PlaceSearchService(accessToken: MapboxConstants.accessToken),
    )
    ..registerLazySingleton(FirebaseSource.new)
    ..registerLazySingleton(() => HiveSource(hive: sl()))
    ..registerLazySingleton(
      () => SyncService(
        hive: sl(),
        firebaseSource: sl(),
        networkChecker: sl(),
        currentUserId: () => sl<FirebaseSource>().currentUser?.uid,
        reportError: kIsWeb
            ? null
            : (error, stack, reason) => FirebaseCrashlytics.instance
                  .recordError(error, stack, reason: reason),
      ),
      dispose: (sync) => sync.dispose(),
    )
    ..registerLazySingleton(
      () => MapRepository(
        hive: sl(),
        networkChecker: sl(),
        geolocationService: sl(),
        offlineMapSource: kIsWeb
            ? null
            : OfflineMapSource(
                accessToken: MapboxConstants.accessToken,
                styleUri: MapboxConstants.styleUri,
              ),
      ),
    )
    ..registerLazySingleton(
      () => AuthRepository(
        firebaseSource: sl(),
        hiveSource: sl(),
        networkChecker: sl(),
        syncService: sl(),
        clearLocalData: () async {
          await sl<HiveService>().clearUserData();
          await sl<MapRepository>().clear();
        },
      ),
    )
    ..registerLazySingleton(
      () => TaskRepository(
        firebaseSource: sl(),
        hiveSource: sl(),
        networkChecker: sl(),
        syncService: sl(),
      ),
    )
    ..registerLazySingleton(
      () => TeamRepository(
        firebaseSource: sl(),
        hiveSource: sl(),
        networkChecker: sl(),
        syncService: sl(),
      ),
    )
    ..registerFactory(() => ThemeCubit(hive: sl()))
    ..registerFactory(() => LanguageCubit(hive: sl()))
    ..registerFactory(() => AuthBloc(authRepository: sl()))
    ..registerFactory(() => TeamBloc(teamRepository: sl()))
    ..registerFactory(() => TaskBloc(taskRepository: sl()))
    ..registerFactory(
      () => MapBloc(mapRepository: sl(), geolocationService: sl()),
    );
}

/// Opens local storage and starts background services.
Future<void> initializeCoreServices() async {
  await sl<HiveService>().initialize();
  await sl<SyncService>().initialize();
  await sl<AnalyticsService>().initialize();
}
