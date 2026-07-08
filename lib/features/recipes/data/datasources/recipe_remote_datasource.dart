import 'package:dio/dio.dart';
import 'package:recipe/core/constants/api_constants.dart';
import 'package:recipe/core/error/exceptions.dart';
import 'package:recipe/features/recipes/data/models/recipe_model.dart';

abstract class RecipeRemoteDataSource {
  Future<List<RecipeModel>> getRecipes();

  Future<RecipeModel> getRecipeById(int id);
}

class RecipeRemoteDataSourceImpl implements RecipeRemoteDataSource {
  final Dio dio;

  RecipeRemoteDataSourceImpl(this.dio);

  @override
  Future<List<RecipeModel>> getRecipes() async {
    try {
      // limit=0 returns the full catalog (dummyjson has ~50 recipes) so
      // client-side search/filter/sort and offline caching are simple.
      final response = await dio.get(ApiConstants.recipes, queryParameters: {'limit': 0});
      final list = (response.data['recipes'] as List).cast<Map<String, dynamic>>();
      return list.map(RecipeModel.fromJson).toList();
    } on DioException catch (e) {
      throw e.error is Exception
          ? e.error as Exception
          : ServerException(message: e.message ?? 'Failed to fetch recipes');
    }
  }

  @override
  Future<RecipeModel> getRecipeById(int id) async {
    try {
      final response = await dio.get(ApiConstants.recipeById(id));
      return RecipeModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw e.error is Exception
          ? e.error as Exception
          : ServerException(message: e.message ?? 'Failed to fetch recipe');
    }
  }
}
