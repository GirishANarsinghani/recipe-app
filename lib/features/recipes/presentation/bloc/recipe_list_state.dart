part of 'recipe_list_bloc.dart';

const int recipePageSize = 10;

sealed class RecipeListState extends Equatable {
  const RecipeListState();

  @override
  List<Object?> get props => [];
}

class RecipeListLoading extends RecipeListState {
  const RecipeListLoading();
}

class RecipeListError extends RecipeListState {
  final String message;

  const RecipeListError(this.message);

  @override
  List<Object?> get props => [message];
}

class RecipeListLoaded extends RecipeListState {
  final List<Recipe> allRecipes;
  final String searchQuery;
  final String? cuisineFilter;
  final RecipeSortOption sortOption;

  /// True while the currently displayed data is cache-only (either offline
  /// or the background refresh hasn't completed yet).
  final bool isFromCache;

  /// True while a background refresh is in flight (used to show a subtle
  /// top progress indicator without blocking the already-visible list).
  final bool isRefreshing;

  /// How many items of the filtered/sorted list are currently rendered.
  /// Grows by [recipePageSize] as the user scrolls, powering infinite scroll
  /// over the already-fetched (and cached) full recipe catalog.
  final int visibleCount;

  const RecipeListLoaded({
    required this.allRecipes,
    this.searchQuery = '',
    this.cuisineFilter,
    this.sortOption = RecipeSortOption.none,
    required this.isFromCache,
    this.isRefreshing = false,
    this.visibleCount = recipePageSize,
  });

  List<String> get availableCuisines =>
      allRecipes.map((r) => r.cuisine).toSet().toList()..sort();

  List<Recipe> get filteredRecipes {
    var result = allRecipes.where((recipe) {
      final matchesQuery = searchQuery.isEmpty ||
          recipe.name.toLowerCase().contains(searchQuery.toLowerCase()) ||
          recipe.tags.any((t) => t.toLowerCase().contains(searchQuery.toLowerCase()));
      final matchesCuisine = cuisineFilter == null || recipe.cuisine == cuisineFilter;
      return matchesQuery && matchesCuisine;
    }).toList();

    switch (sortOption) {
      case RecipeSortOption.ratingHighToLow:
        result.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      case RecipeSortOption.nameAToZ:
        result.sort((a, b) => a.name.compareTo(b.name));
        break;
      case RecipeSortOption.timeLowToHigh:
        result.sort((a, b) => a.totalTimeMinutes.compareTo(b.totalTimeMinutes));
        break;
      case RecipeSortOption.none:
        break;
    }

    return result;
  }

  /// The page of [filteredRecipes] currently rendered on screen.
  List<Recipe> get displayedRecipes => filteredRecipes.take(visibleCount).toList();

  bool get hasMore => visibleCount < filteredRecipes.length;

  RecipeListLoaded copyWith({
    List<Recipe>? allRecipes,
    String? searchQuery,
    String? Function()? cuisineFilter,
    RecipeSortOption? sortOption,
    bool? isFromCache,
    bool? isRefreshing,
    int? visibleCount,
    bool resetPagination = false,
  }) {
    return RecipeListLoaded(
      allRecipes: allRecipes ?? this.allRecipes,
      searchQuery: searchQuery ?? this.searchQuery,
      cuisineFilter: cuisineFilter != null ? cuisineFilter() : this.cuisineFilter,
      sortOption: sortOption ?? this.sortOption,
      isFromCache: isFromCache ?? this.isFromCache,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      visibleCount: resetPagination ? recipePageSize : (visibleCount ?? this.visibleCount),
    );
  }

  @override
  List<Object?> get props => [
        allRecipes,
        searchQuery,
        cuisineFilter,
        sortOption,
        isFromCache,
        isRefreshing,
        visibleCount,
      ];
}
