import 'package:recipe/core/utils/result.dart';
import 'package:recipe/features/recipes/domain/entities/recipe.dart';

abstract class RecipeRepository {
  /// Local-only, synchronous-ish read used for instant first paint.
  Future<List<Recipe>> getCachedRecipes();

  /// Hits the network, caches the result on success.
  Future<Result<List<Recipe>>> fetchRecipes();

  Future<Result<Recipe>> getRecipeById(int id);
}
