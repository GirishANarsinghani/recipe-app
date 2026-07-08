part of 'recipe_list_bloc.dart';

sealed class RecipeListEvent extends Equatable {
  const RecipeListEvent();

  @override
  List<Object?> get props => [];
}

class RecipeListStarted extends RecipeListEvent {
  const RecipeListStarted();
}

class RecipeListRefreshed extends RecipeListEvent {
  const RecipeListRefreshed();
}

class RecipeSearchChanged extends RecipeListEvent {
  final String query;

  const RecipeSearchChanged(this.query);

  @override
  List<Object?> get props => [query];
}

class RecipeCuisineFilterChanged extends RecipeListEvent {
  final String? cuisine;

  const RecipeCuisineFilterChanged(this.cuisine);

  @override
  List<Object?> get props => [cuisine];
}

class RecipeSortChanged extends RecipeListEvent {
  final RecipeSortOption option;

  const RecipeSortChanged(this.option);

  @override
  List<Object?> get props => [option];
}

/// Dispatched when the grid is scrolled near the bottom, to reveal the next
/// page of the already-loaded (and cached) recipe list.
class RecipeLoadMoreRequested extends RecipeListEvent {
  const RecipeLoadMoreRequested();
}
