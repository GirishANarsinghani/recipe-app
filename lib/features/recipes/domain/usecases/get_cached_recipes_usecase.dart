import 'package:recipe/features/recipes/domain/entities/recipe.dart';
import 'package:recipe/features/recipes/domain/repositories/recipe_repository.dart';

class GetCachedRecipesUseCase {
  final RecipeRepository repository;

  GetCachedRecipesUseCase(this.repository);

  Future<List<Recipe>> call() => repository.getCachedRecipes();
}
