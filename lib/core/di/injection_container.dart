import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:local_auth/local_auth.dart';
import 'package:logger/logger.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sysworks_talleres/core/auth/biometric_service.dart';
import 'package:sysworks_talleres/core/config/app_config.dart';
import 'package:sysworks_talleres/core/network/api_client.dart';
import 'package:sysworks_talleres/core/network/interceptors/auth_interceptor.dart';
import 'package:sysworks_talleres/core/network/network_info.dart';
import 'package:sysworks_talleres/core/permissions/permission_checker.dart';
import 'package:sysworks_talleres/core/storage/local_cache_service.dart';
import 'package:sysworks_talleres/core/storage/database/sync_database.dart';
import 'package:sysworks_talleres/core/storage/secure_storage.dart';
import 'package:sysworks_talleres/core/sync/data/repositories/sync_queue_repository_impl.dart';
import 'package:sysworks_talleres/core/sync/domain/repositories/sync_queue_repository.dart';
import 'package:sysworks_talleres/core/sync/presentation/bloc/sync_bloc.dart';
import 'package:sysworks_talleres/core/sync/sync_manager.dart';
import 'package:sysworks_talleres/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:sysworks_talleres/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:sysworks_talleres/features/auth/data/datasources/auth_remote_datasource_mock.dart';
import 'package:sysworks_talleres/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:sysworks_talleres/features/auth/domain/repositories/auth_repository.dart';
import 'package:sysworks_talleres/features/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:sysworks_talleres/features/auth/domain/usecases/login_usecase.dart';
import 'package:sysworks_talleres/features/auth/domain/usecases/logout_usecase.dart';
import 'package:sysworks_talleres/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:sysworks_talleres/features/auth/presentation/bloc/auth_event.dart';
import 'package:sysworks_talleres/features/orders/data/datasources/orders_local_datasource.dart';
import 'package:sysworks_talleres/features/orders/data/datasources/orders_remote_datasource.dart';
import 'package:sysworks_talleres/features/orders/data/datasources/orders_remote_datasource_mock.dart';
import 'package:sysworks_talleres/features/orders/data/repositories/orders_repository_impl.dart';
import 'package:sysworks_talleres/features/orders/domain/repositories/orders_repository.dart';
import 'package:sysworks_talleres/features/orders/domain/usecases/get_orders_by_workshop_usecase.dart';
import 'package:sysworks_talleres/features/orders/presentation/bloc/orders_bloc.dart';
import 'package:sysworks_talleres/features/workshops/data/datasources/workshops_local_datasource.dart';
import 'package:sysworks_talleres/features/workshops/data/datasources/workshops_remote_datasource.dart';
import 'package:sysworks_talleres/features/workshops/data/datasources/workshops_remote_datasource_mock.dart';
import 'package:sysworks_talleres/features/workshops/data/repositories/workshops_repository_impl.dart';
import 'package:sysworks_talleres/features/workshops/domain/repositories/workshops_repository.dart';
import 'package:sysworks_talleres/features/workshops/domain/usecases/get_workshop_detail_usecase.dart';
import 'package:sysworks_talleres/features/workshops/domain/usecases/get_workshops_usecase.dart';
import 'package:sysworks_talleres/features/workshops/presentation/bloc/workshops_bloc.dart';
import 'package:sysworks_talleres/features/catalog/data/datasources/catalog_local_datasource.dart';
import 'package:sysworks_talleres/features/catalog/data/datasources/catalog_remote_datasource.dart';
import 'package:sysworks_talleres/features/catalog/data/datasources/catalog_remote_datasource_mock.dart';
import 'package:sysworks_talleres/features/catalog/data/repositories/catalog_repository_impl.dart';
import 'package:sysworks_talleres/features/catalog/domain/repositories/catalog_repository.dart';
import 'package:sysworks_talleres/features/catalog/domain/usecases/get_activities_usecase.dart';
import 'package:sysworks_talleres/features/catalog/domain/usecases/get_damage_types_usecase.dart';
import 'package:sysworks_talleres/features/catalog/domain/usecases/get_operators_usecase.dart';
import 'package:sysworks_talleres/features/damage_registration/presentation/bloc/damage_registration_bloc.dart';
import 'package:sysworks_talleres/features/dashboard/presentation/bloc/dashboard_bloc.dart';
import 'package:sysworks_talleres/features/operation_registration/presentation/bloc/operation_registration_bloc.dart';
import 'package:sysworks_talleres/core/services/evidence_service.dart';

/// Instancia global del service locator.
final sl = GetIt.instance;

Future<void> init() async {
  // ─── Externos ─────────────────────────────────────────────────────────────
  sl.registerLazySingleton<Logger>(
    () => Logger(
      printer: PrettyPrinter(
        methodCount: 2,
        errorMethodCount: 8,
        lineLength: 80,
        colors: true,
        printEmojis: true,
      ),
    ),
  );

  sl.registerLazySingleton<FlutterSecureStorage>(
    () => const FlutterSecureStorage(
      // encryptedSharedPreferences desactivado temporalmente — en Android 15
      // (MediaTek) la primera inicialización del Keystore puede colgar.
      // Sigue siendo seguro: usa el Android Keystore directamente.
      aOptions: AndroidOptions(
        encryptedSharedPreferences: false,
      ),
      iOptions: IOSOptions(
        accessibility: KeychainAccessibility.first_unlock_this_device,
      ),
    ),
  );

  sl.registerLazySingleton<InternetConnection>(() => InternetConnection());
  sl.registerLazySingleton<LocalAuthentication>(() => LocalAuthentication());

  // SharedPreferences requiere init async
  final prefs = await SharedPreferences.getInstance();
  sl.registerSingleton<SharedPreferences>(prefs);

  // ─── Core ─────────────────────────────────────────────────────────────────
  sl.registerLazySingleton<SecureStorageService>(
    () => SecureStorageService(sl<FlutterSecureStorage>()),
  );

  sl.registerLazySingleton<NetworkInfo>(
    () => NetworkInfoImpl(sl<InternetConnection>()),
  );

  sl.registerLazySingleton<BiometricService>(
    () => BiometricService(
      sl<LocalAuthentication>(),
      sl<SecureStorageService>(),
      sl<Logger>(),
    ),
  );

  sl.registerLazySingleton<LocalCacheService>(
    () => LocalCacheService(sl<SharedPreferences>()),
  );

  sl.registerLazySingleton<PermissionChecker>(() => PermissionChecker());

  // ─── Features ─────────────────────────────────────────────────────────────
  _registerAuthFeature();
  _registerWorkshopsFeature();
  _registerOrdersFeature();
  _registerSyncFeature();
  _registerCatalogFeature();

  // ─── ApiClient — DESPUÉS de Auth para pasar el callback ───────────────────
  _registerApiClient();
}

// ─── Auth Feature ─────────────────────────────────────────────────────────────

void _registerAuthFeature() {
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AppConfig.enableMockMode
        ? AuthRemoteDataSourceMock()
        : AuthRemoteDataSourceImpl(sl<ApiClient>()),
  );

  sl.registerLazySingleton<AuthLocalDataSource>(
    () => AuthLocalDataSourceImpl(sl<SecureStorageService>()),
  );

  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remote: sl<AuthRemoteDataSource>(),
      local: sl<AuthLocalDataSource>(),
      secureStorage: sl<SecureStorageService>(),
    ),
  );

  sl.registerLazySingleton(() => LoginUseCase(sl<AuthRepository>()));
  sl.registerLazySingleton(() => LogoutUseCase(sl<AuthRepository>()));
  sl.registerLazySingleton(() => GetCurrentUserUseCase(sl<AuthRepository>()));

  // Singleton para que el interceptor pueda enviarle eventos
  sl.registerLazySingleton<AuthBloc>(
    () => AuthBloc(
      loginUseCase: sl<LoginUseCase>(),
      logoutUseCase: sl<LogoutUseCase>(),
      getCurrentUserUseCase: sl<GetCurrentUserUseCase>(),
      authRepository: sl<AuthRepository>(),
      biometricService: sl<BiometricService>(),
    ),
  );
}

// ─── Workshops Feature ────────────────────────────────────────────────────────

void _registerWorkshopsFeature() {
  sl.registerLazySingleton<WorkshopsRemoteDataSource>(
    () => AppConfig.enableMockMode
        ? WorkshopsRemoteDataSourceMock()
        : WorkshopsRemoteDataSourceImpl(sl<ApiClient>()),
  );

  sl.registerLazySingleton<WorkshopsLocalDataSource>(
    () => WorkshopsLocalDataSourceImpl(sl<LocalCacheService>()),
  );

  sl.registerLazySingleton<WorkshopsRepository>(
    () => WorkshopsRepositoryImpl(
      remote: sl<WorkshopsRemoteDataSource>(),
      local: sl<WorkshopsLocalDataSource>(),
      networkInfo: sl<NetworkInfo>(),
      secureStorage: sl<SecureStorageService>(),
    ),
  );

  sl.registerLazySingleton(() => GetWorkshopsUseCase(sl<WorkshopsRepository>()));
  sl.registerLazySingleton(
      () => GetWorkshopDetailUseCase(sl<WorkshopsRepository>()));

  // Singleton: el estado de la lista de talleres se comparte entre
  // WorkshopsPage y WorkshopDetailPage
  sl.registerLazySingleton<WorkshopsBloc>(
    () => WorkshopsBloc(getWorkshops: sl<GetWorkshopsUseCase>()),
  );
}

// ─── Orders Feature ───────────────────────────────────────────────────────────

void _registerOrdersFeature() {
  sl.registerLazySingleton<OrdersRemoteDataSource>(
    () => AppConfig.enableMockMode
        ? OrdersRemoteDataSourceMock()
        : OrdersRemoteDataSourceImpl(sl<ApiClient>()),
  );

  sl.registerLazySingleton<OrdersLocalDataSource>(
    () => OrdersLocalDataSourceImpl(sl<LocalCacheService>()),
  );

  sl.registerLazySingleton<OrdersRepository>(
    () => OrdersRepositoryImpl(
      remote: sl<OrdersRemoteDataSource>(),
      local: sl<OrdersLocalDataSource>(),
      networkInfo: sl<NetworkInfo>(),
    ),
  );

  sl.registerLazySingleton(
      () => GetOrdersByWorkshopUseCase(sl<OrdersRepository>()));

  // Factory: cada WorkshopDetailPage necesita su propio bloc con estado limpio
  sl.registerFactory<OrdersBloc>(
    () => OrdersBloc(
      getOrdersByWorkshop: sl<GetOrdersByWorkshopUseCase>(),
      ordersRepo: sl<OrdersRepository>(),
    ),
  );
}

// ─── ApiClient ────────────────────────────────────────────────────────────────

void _registerApiClient() {
  sl.registerLazySingleton<AuthInterceptor>(
    () => AuthInterceptor(
      sl<SecureStorageService>(),
      sl<Logger>(),
      onSessionExpired: () {
        try {
          sl<AuthBloc>().add(const AuthSessionExpiredEvent());
        } catch (e) {
          sl<Logger>().e('[DI] No se pudo notificar sesión expirada: $e');
        }
      },
    ),
  );

  const isDebug = !bool.fromEnvironment('dart.vm.product');

  sl.registerLazySingleton<ApiClient>(
    () => ApiClient(
      secureStorage: sl<SecureStorageService>(),
      logger: sl<Logger>(),
      authInterceptor: sl<AuthInterceptor>(),
      enableLogging: isDebug,
    ),
  );
}

// ─── Sync Feature ─────────────────────────────────────────────────────────────

void _registerSyncFeature() {
  sl.registerLazySingleton<SyncDatabase>(() => SyncDatabase());

  sl.registerLazySingleton<SyncQueueRepository>(
    () => SyncQueueRepositoryImpl(
      db: sl<SyncDatabase>(),
      prefs: sl<SharedPreferences>(),
    ),
  );

  sl.registerLazySingleton<SyncManager>(
    () => SyncManager(
      repo: sl<SyncQueueRepository>(),
      apiClient: sl<ApiClient>(),
      networkInfo: sl<NetworkInfo>(),
      logger: sl<Logger>(),
    ),
  );

  // SyncBloc: singleton para que el estado persista en toda la app
  sl.registerLazySingleton<SyncBloc>(
    () => SyncBloc(syncManager: sl<SyncManager>()),
  );

  // DashboardBloc: singleton — estadísticas del dashboard
  sl.registerLazySingleton<DashboardBloc>(
    () => DashboardBloc(
      ordersRepo: sl<OrdersRepository>(),
      syncQueueRepo: sl<SyncQueueRepository>(),
    ),
  );
}

// ─── Catalog Feature ──────────────────────────────────────────────────────────

void _registerCatalogFeature() {
  sl.registerLazySingleton<CatalogRemoteDataSource>(
    () => AppConfig.enableMockMode
        ? CatalogRemoteDataSourceMock()
        : CatalogRemoteDataSourceImpl(sl<ApiClient>()),
  );

  sl.registerLazySingleton<CatalogLocalDataSource>(
    () => CatalogLocalDataSourceImpl(sl<LocalCacheService>()),
  );

  sl.registerLazySingleton<CatalogRepository>(
    () => CatalogRepositoryImpl(
      remote: sl<CatalogRemoteDataSource>(),
      local: sl<CatalogLocalDataSource>(),
      networkInfo: sl<NetworkInfo>(),
    ),
  );

  sl.registerLazySingleton(() => GetActivitiesUseCase(sl<CatalogRepository>()));
  sl.registerLazySingleton(() => GetOperatorsUseCase(sl<CatalogRepository>()));
  sl.registerLazySingleton(
      () => GetDamageTypesUseCase(sl<CatalogRepository>()));

  sl.registerLazySingleton<EvidenceService>(() => EvidenceService());

  // Factory: cada RegisterOperationPage tiene su propio bloc con estado limpio
  sl.registerFactory<OperationRegistrationBloc>(
    () => OperationRegistrationBloc(
      getActivities: sl<GetActivitiesUseCase>(),
      getOperators: sl<GetOperatorsUseCase>(),
      ordersRepo: sl<OrdersRepository>(),
      syncManager: sl<SyncManager>(),
    ),
  );

  // Factory: cada DamageRegistrationPage tiene su propio bloc con estado limpio
  sl.registerFactory<DamageRegistrationBloc>(
    () => DamageRegistrationBloc(
      getDamageTypes: sl<GetDamageTypesUseCase>(),
      evidenceService: sl<EvidenceService>(),
      syncManager: sl<SyncManager>(),
    ),
  );
}
