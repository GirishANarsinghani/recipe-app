import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:recipe/core/network/dio_client.dart';
import 'package:recipe/core/network/network_info.dart';
import 'package:recipe/core/network/session_expired_notifier.dart';
import 'package:recipe/core/storage/hive_service.dart';
import 'package:recipe/core/storage/secure_storage_service.dart';
import 'package:recipe/core/theme/theme_cubit.dart';
import 'package:recipe/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:recipe/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:recipe/features/auth/domain/repositories/auth_repository.dart';
import 'package:recipe/features/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:recipe/features/auth/domain/usecases/login_usecase.dart';
import 'package:recipe/features/auth/domain/usecases/logout_usecase.dart';
import 'package:recipe/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:recipe/features/recipes/data/datasources/recipe_local_datasource.dart';
import 'package:recipe/features/recipes/data/datasources/recipe_remote_datasource.dart';
import 'package:recipe/features/recipes/data/repositories/recipe_repository_impl.dart';
import 'package:recipe/features/recipes/domain/repositories/recipe_repository.dart';
import 'package:recipe/features/recipes/domain/usecases/fetch_recipes_usecase.dart';
import 'package:recipe/features/recipes/domain/usecases/get_cached_recipes_usecase.dart';
import 'package:recipe/features/recipes/domain/usecases/get_recipe_by_id_usecase.dart';
import 'package:recipe/features/recipes/presentation/bloc/favorites_cubit.dart';
import 'package:recipe/features/recipes/presentation/bloc/recipe_detail_cubit.dart';
import 'package:recipe/features/recipes/presentation/bloc/recipe_list_bloc.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  // Core
  sl.registerLazySingleton(() => const FlutterSecureStorage());
  sl.registerLazySingleton(() => SecureStorageService(sl()));
  sl.registerLazySingleton(() => SessionExpiredNotifier());
  sl.registerLazySingleton(() => Connectivity());
  sl.registerLazySingleton<NetworkInfo>(() => NetworkInfoImpl(sl()));

  final hiveService = HiveService();
  await hiveService.init();
  sl.registerSingleton(hiveService);

  sl.registerLazySingleton(() => FavoritesCubit(sl()));
  sl.registerLazySingleton(() => ThemeCubit(sl()));

  sl.registerLazySingleton(() => DioClient(
        secureStorage: sl(),
        sessionExpiredNotifier: sl(),
      ));

  // Auth feature
  sl.registerLazySingleton<AuthRemoteDataSource>(() => AuthRemoteDataSourceImpl(sl<DioClient>().dio));
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(remoteDataSource: sl(), secureStorage: sl()),
  );
  sl.registerLazySingleton(() => LoginUseCase(sl()));
  sl.registerLazySingleton(() => GetCurrentUserUseCase(sl()));
  sl.registerLazySingleton(() => LogoutUseCase(sl()));
  sl.registerFactory(() => AuthBloc(
        loginUseCase: sl(),
        getCurrentUserUseCase: sl(),
        logoutUseCase: sl(),
        authRepository: sl(),
        sessionExpiredNotifier: sl(),
      ));

  // Recipes feature
  sl.registerLazySingleton<RecipeRemoteDataSource>(
      () => RecipeRemoteDataSourceImpl(sl<DioClient>().dio));
  sl.registerLazySingleton<RecipeLocalDataSource>(() => RecipeLocalDataSourceImpl(sl()));
  sl.registerLazySingleton<RecipeRepository>(
    () => RecipeRepositoryImpl(remoteDataSource: sl(), localDataSource: sl(), networkInfo: sl()),
  );
  sl.registerLazySingleton(() => GetCachedRecipesUseCase(sl()));
  sl.registerLazySingleton(() => FetchRecipesUseCase(sl()));
  sl.registerLazySingleton(() => GetRecipeByIdUseCase(sl()));
  sl.registerFactory(() => RecipeListBloc(getCachedRecipesUseCase: sl(), fetchRecipesUseCase: sl()));
  sl.registerFactory(() => RecipeDetailCubit(getRecipeByIdUseCase: sl()));
}
