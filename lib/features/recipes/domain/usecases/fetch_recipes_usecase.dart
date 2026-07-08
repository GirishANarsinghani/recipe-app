import 'package:recipe/core/utils/result.dart';
import 'package:recipe/features/recipes/domain/entities/recipe.dart';
import 'package:recipe/features/recipes/domain/repositories/recipe_repository.dart';

class FetchRecipesUseCase {
  final RecipeRepository repository;

  FetchRecipesUseCase(this.repository);

  Future<Result<List<Recipe>>> call() => repository.fetchRecipes();
}
