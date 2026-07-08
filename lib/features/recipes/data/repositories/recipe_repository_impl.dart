import 'package:recipe/core/error/exceptions.dart';
import 'package:recipe/core/error/failures.dart';
import 'package:recipe/core/network/network_info.dart';
import 'package:recipe/core/utils/app_logger.dart';
import 'package:recipe/core/utils/result.dart';
import 'package:recipe/features/recipes/data/datasources/recipe_local_datasource.dart';
import 'package:recipe/features/recipes/data/datasources/recipe_remote_datasource.dart';
import 'package:recipe/features/recipes/domain/entities/recipe.dart';
import 'package:recipe/features/recipes/domain/repositories/recipe_repository.dart';

class RecipeRepositoryImpl implements RecipeRepository {
  final RecipeRemoteDataSource remoteDataSource;
  final RecipeLocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  RecipeRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  @override
  Future<List<Recipe>> getCachedRecipes() async {
    try {
      return await localDataSource.getCachedRecipes();
    } on CacheException {
      return [];
    }
  }

  @override
  Future<Result<List<Recipe>>> fetchRecipes() async {
    if (!await networkInfo.isConnected) {
      return const Result.failure(NetworkFailure());
    }

    try {
      final recipes = await remoteDataSource.getRecipes();
      await localDataSource.cacheRecipes(recipes);
      return Result.success(recipes);
    } on NetworkException catch (e) {
      return Result.failure(NetworkFailure(e.message));
    } on ServerException catch (e) {
      return Result.failure(ServerFailure(e.message));
    } catch (e) {
      AppLogger.e('Unexpected fetchRecipes error', e);
      return const Result.failure(ServerFailure());
    }
  }

  @override
  Future<Result<Recipe>> getRecipeById(int id) async {
    // Prefer cache so the detail screen opens instantly when offline or
    // navigating from an already-loaded list.
    final cached = await getCachedRecipes();
    final cachedMatch = cached.where((r) => r.id == id).toList();

    if (!await networkInfo.isConnected) {
      if (cachedMatch.isNotEmpty) return Result.success(cachedMatch.first);
      return const Result.failure(NetworkFailure());
    }

    try {
      final recipe = await remoteDataSource.getRecipeById(id);
      return Result.success(recipe);
    } on NetworkException catch (e) {
      if (cachedMatch.isNotEmpty) return Result.success(cachedMatch.first);
      return Result.failure(NetworkFailure(e.message));
    } on ServerException catch (e) {
      if (cachedMatch.isNotEmpty) return Result.success(cachedMatch.first);
      return Result.failure(ServerFailure(e.message));
    } catch (e) {
      AppLogger.e('Unexpected getRecipeById error', e);
      if (cachedMatch.isNotEmpty) return Result.success(cachedMatch.first);
      return const Result.failure(ServerFailure());
    }
  }
}
