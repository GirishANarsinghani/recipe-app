import 'package:recipe/core/utils/result.dart';
import 'package:recipe/features/recipes/domain/entities/recipe.dart';
import 'package:recipe/features/recipes/domain/repositories/recipe_repository.dart';

class GetRecipeByIdUseCase {
  final RecipeRepository repository;

  GetRecipeByIdUseCase(this.repository);

  Future<Result<Recipe>> call(int id) => repository.getRecipeById(id);
}
