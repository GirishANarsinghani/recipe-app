import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:recipe/core/storage/hive_service.dart';

/// App-scoped cubit holding the set of favorited recipe ids, backed by Hive.
/// Shared between the list and detail screens via a single get_it instance
/// so tapping the heart icon on either screen is reflected on both.
class FavoritesCubit extends Cubit<Set<int>> {
  final HiveService hiveService;

  FavoritesCubit(this.hiveService) : super(hiveService.getFavoriteIds());

  bool isFavorite(int recipeId) => state.contains(recipeId);

  Future<void> toggle(int recipeId) async {
    await hiveService.toggleFavorite(recipeId);
    emit(hiveService.getFavoriteIds());
  }
}
