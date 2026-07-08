import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:recipe/features/recipes/domain/entities/recipe.dart';
import 'package:recipe/features/recipes/domain/usecases/get_recipe_by_id_usecase.dart';

part 'recipe_detail_state.dart';

class RecipeDetailCubit extends Cubit<RecipeDetailState> {
  final GetRecipeByIdUseCase getRecipeByIdUseCase;

  RecipeDetailCubit({required this.getRecipeByIdUseCase}) : super(const RecipeDetailLoading());

  Future<void> fetchRecipe(int id) async {
    emit(const RecipeDetailLoading());
    final result = await getRecipeByIdUseCase(id);
    result.fold(
      (failure) => emit(RecipeDetailError(failure.message)),
      (recipe) => emit(RecipeDetailLoaded(recipe)),
    );
  }
}
