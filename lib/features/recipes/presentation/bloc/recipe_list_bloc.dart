import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:recipe/features/recipes/domain/entities/recipe.dart';
import 'package:recipe/features/recipes/domain/usecases/fetch_recipes_usecase.dart';
import 'package:recipe/features/recipes/domain/usecases/get_cached_recipes_usecase.dart';
import 'package:recipe/features/recipes/presentation/bloc/recipe_sort_option.dart';

part 'recipe_list_event.dart';
part 'recipe_list_state.dart';

class RecipeListBloc extends Bloc<RecipeListEvent, RecipeListState> {
  final GetCachedRecipesUseCase getCachedRecipesUseCase;
  final FetchRecipesUseCase fetchRecipesUseCase;

  RecipeListBloc({
    required this.getCachedRecipesUseCase,
    required this.fetchRecipesUseCase,
  }) : super(const RecipeListLoading()) {
    on<RecipeListStarted>(_onStarted);
    on<RecipeListRefreshed>(_onRefreshed);
    on<RecipeSearchChanged>(_onSearchChanged);
    on<RecipeCuisineFilterChanged>(_onCuisineFilterChanged);
    on<RecipeSortChanged>(_onSortChanged);
    on<RecipeLoadMoreRequested>(_onLoadMoreRequested);
  }

  Future<void> _onStarted(RecipeListStarted event, Emitter<RecipeListState> emit) async {
    emit(const RecipeListLoading());

    // Cache-first: paint instantly if we have anything locally.
    final cached = await getCachedRecipesUseCase();
    if (cached.isNotEmpty) {
      emit(RecipeListLoaded(allRecipes: cached, isFromCache: true, isRefreshing: true));
    }

    await _refreshFromNetwork(emit, hadCache: cached.isNotEmpty);
  }

  Future<void> _onRefreshed(RecipeListRefreshed event, Emitter<RecipeListState> emit) async {
    final current = state;
    if (current is RecipeListLoaded) {
      emit(current.copyWith(isRefreshing: true));
    }
    await _refreshFromNetwork(emit, hadCache: current is RecipeListLoaded);
  }

  Future<void> _refreshFromNetwork(Emitter<RecipeListState> emit, {required bool hadCache}) async {
    final result = await fetchRecipesUseCase();

    result.fold(
      (failure) {
        final current = state;
        if (current is RecipeListLoaded) {
          // Silent failure: keep showing cached data, just stop the spinner.
          emit(current.copyWith(isRefreshing: false));
        } else {
          emit(RecipeListError(failure.message));
        }
      },
      (recipes) {
        final current = state;
        emit(RecipeListLoaded(
          allRecipes: recipes,
          isFromCache: false,
          isRefreshing: false,
          searchQuery: current is RecipeListLoaded ? current.searchQuery : '',
          cuisineFilter: current is RecipeListLoaded ? current.cuisineFilter : null,
          sortOption: current is RecipeListLoaded ? current.sortOption : RecipeSortOption.none,
          visibleCount: current is RecipeListLoaded ? current.visibleCount : recipePageSize,
        ));
      },
    );
  }

  void _onSearchChanged(RecipeSearchChanged event, Emitter<RecipeListState> emit) {
    final current = state;
    if (current is RecipeListLoaded) {
      emit(current.copyWith(searchQuery: event.query, resetPagination: true));
    }
  }

  void _onCuisineFilterChanged(RecipeCuisineFilterChanged event, Emitter<RecipeListState> emit) {
    final current = state;
    if (current is RecipeListLoaded) {
      emit(current.copyWith(cuisineFilter: () => event.cuisine, resetPagination: true));
    }
  }

  void _onSortChanged(RecipeSortChanged event, Emitter<RecipeListState> emit) {
    final current = state;
    if (current is RecipeListLoaded) {
      emit(current.copyWith(sortOption: event.option, resetPagination: true));
    }
  }

  void _onLoadMoreRequested(RecipeLoadMoreRequested event, Emitter<RecipeListState> emit) {
    final current = state;
    if (current is RecipeListLoaded && current.hasMore) {
      emit(current.copyWith(visibleCount: current.visibleCount + recipePageSize));
    }
  }
}
